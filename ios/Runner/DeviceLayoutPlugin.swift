import Flutter
import UIKit

/// Streams the layout facts Flutter's iOS engine does not report to Dart: the
/// iPhone Duo's fold, and which side the system's vertical bar occupies.
///
/// Each event is a map:
/// - `folds`: active division regions (the fold of a partially open Duo) as
///   `[x, y, width, height]` in the Flutter view's points, which are Flutter's
///   logical pixels.
/// - `verticalBar`: `"left"` or `"right"` (physical side) when the system uses
///   a vertical bar along that edge (`UITraitCollection.verticalBarEdge`),
///   absent otherwise.
///
/// Nothing is sent before iOS 27.1, so Dart treats a missing event as
/// "no fold, no vertical bar".
final class DeviceLayoutPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private static let channelName = "com.tautulli.tautulliRemote/device_layout"

  private weak var registrar: FlutterPluginRegistrar?
  private var sink: FlutterEventSink?
  private var observer: UIView?
  private var hingeInteraction: UIInteraction?
  private var lastEvent: NSDictionary?

  static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = DeviceLayoutPlugin()
    plugin.registrar = registrar
    let channel = FlutterEventChannel(name: channelName, binaryMessenger: registrar.messenger())
    channel.setStreamHandler(plugin)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    lastEvent = nil
    attach(attempt: 0)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    if let hingeInteraction { observer?.superview?.removeInteraction(hingeInteraction) }
    hingeInteraction = nil
    observer?.removeFromSuperview()
    observer = nil
    return nil
  }

  /// The implicit engine can start listening before it has a view controller,
  /// so keep trying with a growing delay (up to 2 seconds) for as long as
  /// there is a listener. Once the view exists the observer attaches at once;
  /// it reports again when the view later joins a window.
  private func attach(attempt: Int) {
    guard #available(iOS 27.1, *) else { return }
    guard sink != nil, observer == nil else { return }

    guard let view = registrar?.viewController?.view else {
      let delay = min(0.1 * Double(1 << min(attempt, 5)), 2.0)
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
        self?.attach(attempt: attempt + 1)
      }
      return
    }

    let observer = LayoutObserverView(frame: view.bounds) { [weak self] in self?.send() }
    view.addSubview(observer)
    let interaction = UIHingeInteraction { [weak self] _, _ in
      // The division region follows the hinge and may settle a layout pass later.
      self?.send()
      DispatchQueue.main.async { self?.send() }
    }
    view.addInteraction(interaction)
    self.observer = observer
    self.hingeInteraction = interaction
    send()
  }

  private func send() {
    guard #available(iOS 27.1, *) else { return }
    guard let sink, let view = registrar?.viewController?.view else { return }

    let folds: [[Double]] = view.reservedRegions(kind: .division)
      .filter { $0.isActive }
      .map { Self.encode($0.frame) }

    var event: [String: Any] = ["folds": folds]
    if view.traitCollection.verticalBarEdge != .unspecified {
      let insets = view.safeAreaInsets
      event["verticalBar"] = insets.left > insets.right ? "left" : "right"
    }

    let dictionary = event as NSDictionary
    if let lastEvent, lastEvent.isEqual(dictionary) { return }
    lastEvent = dictionary
    sink(event)
  }

  private static func encode(_ rect: CGRect) -> [Double] {
    [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { Double($0) }
  }
}

/// An invisible view that fills the Flutter view and calls back whenever the
/// layout changes, since UIKit has no reserved region change notification.
private final class LayoutObserverView: UIView {
  private let onChange: () -> Void

  init(frame: CGRect, onChange: @escaping () -> Void) {
    self.onChange = onChange
    super.init(frame: frame)
    autoresizingMask = [.flexibleWidth, .flexibleHeight]
    isUserInteractionEnabled = false
    isAccessibilityElement = false
    backgroundColor = .clear
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  override func layoutSubviews() {
    super.layoutSubviews()
    onChange()
  }

  override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    onChange()
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    if window != nil { onChange() }
  }

  override func safeAreaInsetsDidChange() {
    super.safeAreaInsetsDidChange()
    onChange()
  }
}
