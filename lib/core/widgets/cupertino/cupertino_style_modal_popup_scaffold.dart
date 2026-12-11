import 'package:cupertino_ui/cupertino_ui.dart';

class CupertinoStyleModalPopupScaffold extends StatefulWidget {
  final Widget? leading;
  final String? middleText;
  final Widget? trailing;
  final Widget child;

  const CupertinoStyleModalPopupScaffold({
    super.key,
    this.leading,
    this.middleText,
    this.trailing,
    required this.child,
  });

  @override
  State<CupertinoStyleModalPopupScaffold> createState() => _CupertinoStyleModalPopupScaffoldState();
}

class _CupertinoStyleModalPopupScaffoldState extends State<CupertinoStyleModalPopupScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dragOffset = AnimationController.unbounded(vsync: this);
  bool _closing = false;

  @override
  void dispose() {
    _dragOffset.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_closing) return;
    _dragOffset.value = (_dragOffset.value + details.primaryDelta!).clamp(0.0, double.infinity);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_closing) return;
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 700 || (velocity > -300 && _dragOffset.value > context.size!.height / 3)) {
      _closing = true;
      Navigator.of(context).pop();
    } else {
      _settle();
    }
  }

  void _settle() {
    if (_closing) return;
    _dragOffset.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    final grabber = Padding(
      padding: const EdgeInsets.only(top: 5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CupertinoColors.tertiaryLabel.resolveFrom(context),
          borderRadius: BorderRadius.circular(2.5),
        ),
        child: const SizedBox(height: 5, width: 36),
      ),
    );

    final navigationToolbar = SizedBox(
      height: 42,
      child: NavigationToolbar(
        leading: widget.leading,
        middle: widget.middleText != null
            ? DefaultTextStyle(
                style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
                textAlign: TextAlign.center,
                child: Text(widget.middleText!),
              )
            : null,
        trailing: widget.trailing,
      ),
    );

    return SafeArea(
      top: false,
      bottom: false,
      child: AnimatedBuilder(
        animation: _dragOffset,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _dragOffset.value),
          child: child,
        ),
        child: GestureDetector(
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: _onDragEnd,
          onVerticalDragCancel: _settle,
          child: Container(
            decoration: BoxDecoration(
              color: CupertinoTheme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            constraints: BoxConstraints(
              maxHeight: maxHeight,
              maxWidth: 640,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  grabber,
                  navigationToolbar,
                  Flexible(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
                        child: widget.child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
