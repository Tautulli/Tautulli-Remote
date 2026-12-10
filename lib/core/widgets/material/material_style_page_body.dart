import 'package:material_ui/material_ui.dart';

class MaterialStylePageBody extends StatelessWidget {
  final Widget child;
  final bool loading;
  final bool bottom;

  const MaterialStylePageBody({
    super.key,
    required this.child,
    this.loading = false,
    this.bottom = false,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: bottom,
      child: Stack(
        children: [
          child,
          if (loading)
            LinearProgressIndicator(
              color: Theme.of(context).colorScheme.onSurface,
              backgroundColor: Colors.transparent,
            ),
        ],
      ),
    );
  }
}
