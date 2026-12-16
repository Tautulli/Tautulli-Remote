import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../../core/demo/demo_panel_form.dart';
import '../../../../../core/demo/demo_settings.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section_heading.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';

/// Changes the settings of demo builds on the device. Only demo builds open it, so it isn't translated.
class CupertinoStyleDemoPanelPage extends StatefulWidget {
  final String? previousPageTitle;

  const CupertinoStyleDemoPanelPage({super.key, this.previousPageTitle});

  @override
  State<CupertinoStyleDemoPanelPage> createState() => _CupertinoStyleDemoPanelPageState();
}

class _CupertinoStyleDemoPanelPageState extends State<CupertinoStyleDemoPanelPage>
    with DemoPanelForm<CupertinoStyleDemoPanelPage> {
  @override
  Widget build(BuildContext context) {
    return CupertinoStylePageScaffold(
      previousPageTitle: widget.previousPageTitle,
      middle: const Text('Demo Panel'),
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: save,
        child: const Text('Save', style: TextStyle(color: ThemeHelper.cupertinoNavigationBarItemColor)),
      ),
      child: ListView(
        padding: EdgeInsets.only(left: 8, right: 8, bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          const CupertinoStyleListSectionHeading('Sanitizing'),
          CupertinoStyleListSection(
            margin: EdgeInsets.zero,
            hasLeading: false,
            children: [for (final setting in DemoSettings.sanitizing) _field(setting)],
          ),
          const CupertinoStyleListSectionHeading('Simulated Streams'),
          CupertinoStyleListSection(
            margin: EdgeInsets.zero,
            hasLeading: false,
            children: [
              CupertinoListTile(
                title: const Text('Mode'),
                trailing: CupertinoSlidingSegmentedControl<String>(
                  groupValue: mode,
                  children: {for (final MapEntry(:key, :value) in DemoPanelForm.modes.entries) key: Text(value)},
                  onValueChanged: (value) => setState(() => mode = value ?? ''),
                ),
              ),
              for (final setting in DemoSettings.streams) _field(setting),
            ],
          ),
          const SizedBox(height: 24),
          CupertinoStyleListSection(
            margin: EdgeInsets.zero,
            children: [
              CupertinoStyleNotchedCupertinoListTile(
                leading: const Icon(CupertinoIcons.doc_on_clipboard, color: ThemeHelper.cupertinoListTileIconColor),
                titleText: 'Copy As Env File',
                onTap: copy,
              ),
              CupertinoStyleNotchedCupertinoListTile(
                leading: const Icon(CupertinoIcons.arrow_counterclockwise, color: CupertinoColors.systemRed),
                titleText: 'Reset To Env File',
                isDestructive: true,
                onTap: reset,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(DemoSetting setting) {
    return CupertinoTextFormFieldRow(
      controller: fields[setting.key],
      prefix: SizedBox(width: 72, child: Text(setting.label)),
      placeholder: setting.hint,
      autocorrect: false,
      enableSuggestions: false,
      maxLines: null,
      keyboardType: setting.key == 'DEMO_STREAM_SEED' ? TextInputType.number : TextInputType.text,
    );
  }
}
