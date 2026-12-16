import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/demo/demo_panel_form.dart';
import '../../../../../core/demo/demo_settings.dart';
import '../../../../../core/widgets/material/material_style_heading.dart';
import '../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_text_form_field.dart';

/// Changes the settings of demo builds on the device. Only demo builds open it, so it isn't translated.
class MaterialStyleDemoPanelPage extends StatefulWidget {
  const MaterialStyleDemoPanelPage({super.key});

  @override
  State<MaterialStyleDemoPanelPage> createState() => _MaterialStyleDemoPanelPageState();
}

class _MaterialStyleDemoPanelPageState extends State<MaterialStyleDemoPanelPage>
    with DemoPanelForm<MaterialStyleDemoPanelPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text('Demo Panel'),
        actions: [TextButton(onPressed: save, child: const Text('Save'))],
      ),
      body: MaterialStylePageBody(
        child: ListView(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
          children: [
            const _Heading('Sanitizing'),
            for (final setting in DemoSettings.sanitizing) _field(setting),
            const _Heading('Simulated Streams'),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final MapEntry(:key, :value) in DemoPanelForm.modes.entries)
                  ButtonSegment(value: key, label: Text(value)),
              ],
              selected: {mode},
              onSelectionChanged: (selected) => setState(() => mode = selected.first),
            ),
            const Gap(16),
            for (final setting in DemoSettings.streams) _field(setting),
            const Gap(8),
            MaterialStyleListTileGroup(
              listTiles: [
                MaterialStyleListTile(
                  leading: FaIcon(FontAwesomeIcons.copy, color: Theme.of(context).colorScheme.onSurface),
                  title: 'Copy As Env File',
                  onTap: copy,
                ),
                MaterialStyleListTile(
                  leading: FaIcon(FontAwesomeIcons.arrowRotateLeft, color: Theme.of(context).colorScheme.error),
                  title: 'Reset To Env File',
                  onTap: reset,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(DemoSetting setting) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: MaterialStyleTextFormField(
        controller: fields[setting.key],
        labelText: setting.label,
        hintText: setting.hint,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: MaterialStyleHeading(text: text),
    );
  }
}
