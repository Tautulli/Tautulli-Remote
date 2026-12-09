import 'dart:async';

import 'package:material_ui/material_ui.dart';

class MaterialStyleRefreshIndicator extends StatefulWidget {
  final Widget child;

  /// Whether the content is being fetched. A pull shows its indicator over [child] until this turns false. Any other
  /// fetch shows [loadingChild] instead of [child].
  final bool loading;

  /// Whether there is no content to keep during a pull. [loadingChild] is then shown for a pull too.
  final bool empty;

  /// Defaults to a centered progress indicator.
  final Widget? loadingChild;
  final Future<void> Function() onRefresh;

  const MaterialStyleRefreshIndicator({
    super.key,
    required this.child,
    this.loading = false,
    this.empty = false,
    this.loadingChild,
    required this.onRefresh,
  });

  @override
  State<MaterialStyleRefreshIndicator> createState() => _MaterialStyleRefreshIndicatorState();
}

class _MaterialStyleRefreshIndicatorState extends State<MaterialStyleRefreshIndicator> {
  Completer<void>? _refreshCompleter;

  Future<void> _onRefresh() async {
    if (widget.empty) return widget.onRefresh();

    final completer = _refreshCompleter = Completer<void>();
    await widget.onRefresh();
    // The frame after the event shows whether it started a fetch.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && !widget.loading) _endRefresh();
    return completer.future;
  }

  void _endRefresh() {
    _refreshCompleter?.complete();
    _refreshCompleter = null;
  }

  @override
  void didUpdateWidget(MaterialStyleRefreshIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading && !widget.loading) _endRefresh();
  }

  @override
  void dispose() {
    _endRefresh();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return RefreshIndicator(
      color: color,
      onRefresh: _onRefresh,
      child: widget.loading && _refreshCompleter == null
          ? widget.loadingChild ?? Center(child: CircularProgressIndicator(color: color))
          : widget.child,
    );
  }
}
