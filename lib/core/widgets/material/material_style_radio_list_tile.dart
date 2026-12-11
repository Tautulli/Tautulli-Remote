import 'package:material_ui/material_ui.dart';

class MaterialStyleRadioListTile<T> extends StatelessWidget {
  final T value;
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;

  const MaterialStyleRadioListTile({
    super.key,
    required this.value,
    this.leading,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ElevationOverlay.applySurfaceTint(
        Theme.of(context).colorScheme.surface,
        Theme.of(context).colorScheme.surfaceTint,
        1,
      ),
      child: RadioListTile<T>(
        value: value,
        controlAffinity: ListTileControlAffinity.trailing,
        secondary: leading != null ? SizedBox(width: 40, child: Center(child: leading)) : null,
        title: title,
        subtitle: subtitle,
      ),
    );
  }
}
