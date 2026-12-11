import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../translations/locale_keys.g.dart';
import '../material_style_bottom_sheet_scaffold.dart';
import '../material_style_radio_list_tile.dart';

class MaterialStyleTimeRangeBottomSheet extends StatefulWidget {
  final int initialValue;
  final String? hint;

  const MaterialStyleTimeRangeBottomSheet({
    super.key,
    required this.initialValue,
    this.hint,
  });

  @override
  State<MaterialStyleTimeRangeBottomSheet> createState() => _MaterialStyleTimeRangeBottomSheetState();
}

class _MaterialStyleTimeRangeBottomSheetState extends State<MaterialStyleTimeRangeBottomSheet> {
  // Null while the custom value is blank or below 2.
  int? _value;
  final _focusNode = FocusNode();
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _textController.text = ![7, 14, 30].contains(widget.initialValue) ? widget.initialValue.toString() : '90';
  }

  void _selectCustom() {
    final int? parsed = int.tryParse(_textController.text);
    setState(() {
      _value = parsed != null && parsed > 1 ? parsed : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.time_range_title.tr(),
      leading: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(LocaleKeys.cancel_title).tr(),
      ),
      trailing: TextButton(
        onPressed: _value == null ? null : () => Navigator.of(context).pop(_value),
        child: const Text(LocaleKeys.save_title).tr(),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: RadioGroup<int>(
              groupValue: [7, 14, 30].contains(_value) ? _value : -1,
              onChanged: (value) {
                if (value == -1) {
                  _focusNode.requestFocus();
                  _selectCustom();
                } else {
                  setState(() => _value = value);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MaterialStyleRadioListTile(
                    value: 7,
                    title: Text('7 ${LocaleKeys.days_title.tr()}'),
                  ),
                  MaterialStyleRadioListTile(
                    value: 14,
                    title: Text('14 ${LocaleKeys.days_title.tr()}'),
                  ),
                  MaterialStyleRadioListTile(
                    value: 30,
                    title: Text('30 ${LocaleKeys.days_title.tr()}'),
                  ),
                  Material(
                    color: ElevationOverlay.applySurfaceTint(
                      Theme.of(context).colorScheme.surface,
                      Theme.of(context).colorScheme.surfaceTint,
                      1,
                    ),
                    child: ListTile(
                      title: const Text(LocaleKeys.custom_title).tr(),
                      trailing: GestureDetector(
                        onTap: () {
                          _focusNode.requestFocus();
                          _selectCustom();
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 50,
                              child: TextField(
                                focusNode: _focusNode,
                                controller: _textController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  FilteringTextInputFormatter.deny(RegExp(r'^0')),
                                ],
                                textAlign: TextAlign.end,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                ),
                                onTap: () => _selectCustom(),
                                onChanged: (_) => _selectCustom(),
                              ),
                            ),
                            Text(
                              ' ${LocaleKeys.days_title.tr()}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const Radio<int>(
                              value: -1,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ],
                        ),
                      ),
                      onTap: () {
                        _focusNode.requestFocus();
                        _selectCustom();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                widget.hint!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
