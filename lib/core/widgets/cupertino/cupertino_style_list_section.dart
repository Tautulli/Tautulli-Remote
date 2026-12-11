import 'package:cupertino_ui/cupertino_ui.dart';

import '../../helpers/color_palette_helper.dart';

class CupertinoStyleListSection extends StatelessWidget {
  final String? headerText;
  final List<Widget>? children;
  final BoxDecoration? decoration;
  final bool hasLeading;
  final bool prominentHeader;
  final EdgeInsetsGeometry? margin;

  const CupertinoStyleListSection({
    super.key,
    this.headerText,
    this.children,
    this.decoration,
    this.hasLeading = true,
    this.prominentHeader = true,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoListSection.insetGrouped(
      margin: margin,
      decoration: decoration ?? BoxDecoration(color: TautulliColorPalette.smoke.withAlpha(22)),
      hasLeading: hasLeading,
      header: headerText != null
          ? Text(
              headerText!,
              style: prominentHeader
                  ? TextStyle(color: CupertinoTheme.of(context).primaryColor)
                  : TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.normal,
                      color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    ),
            )
          : null,
      backgroundColor: CupertinoColors.transparent,
      separatorColor: CupertinoColors.systemGrey,
      children: children,
    );
  }
}
