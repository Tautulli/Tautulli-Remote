import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../../../translations/locale_keys.g.dart';
import '../../../helpers/theme_helper.dart';
import '../cupertino_style_modal_popup_scaffold.dart';
import '../cupertino_style_list_section.dart';
import '../cupertino_style_notched_cupertino_list_tile.dart';
import '../buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../buttons/cupertino_style_bottom_sheet_save_button.dart';

class CupertinoStyleTimeRangeBottomSheet extends StatefulWidget {
  final int initialValue;
  final String? hint;

  const CupertinoStyleTimeRangeBottomSheet({
    super.key,
    required this.initialValue,
    this.hint,
  });

  @override
  State<CupertinoStyleTimeRangeBottomSheet> createState() => _CupertinoStyleTimeRangeBottomSheetState();
}

class _CupertinoStyleTimeRangeBottomSheetState extends State<CupertinoStyleTimeRangeBottomSheet> {
  // Null while the custom value is blank or below 2.
  int? _value;
  final _focusNode = FocusNode();
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _value = widget.initialValue;

    if (![7, 14, 30].contains(widget.initialValue)) {
      _textController.text = widget.initialValue.toString();
    } else {
      _textController.text = '90';
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleModalPopupScaffold(
      middleText: LocaleKeys.time_range_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      trailing: CupertinoStyleBottomSheetSaveButton(
        onPressed: _value == null ? null : () => Navigator.of(context).pop(_value),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoStyleListSection(
            hasLeading: false,
            children: [
              CupertinoStyleNotchedCupertinoListTile(
                onTap: () {
                  setState(() {
                    _value = 7;
                  });
                },
                titleText: '7 ${LocaleKeys.days_title.tr()}',
                trailing: _value == 7 ? const Icon(CupertinoIcons.checkmark_alt) : null,
              ),
              CupertinoStyleNotchedCupertinoListTile(
                onTap: () {
                  setState(() {
                    _value = 14;
                  });
                },
                titleText: '14 ${LocaleKeys.days_title.tr()}',
                trailing: _value == 14 ? const Icon(CupertinoIcons.checkmark_alt) : null,
              ),
              CupertinoStyleNotchedCupertinoListTile(
                onTap: () {
                  setState(() {
                    _value = 30;
                  });
                },
                titleText: '30 ${LocaleKeys.days_title.tr()}',
                trailing: _value == 30 ? const Icon(CupertinoIcons.checkmark_alt) : null,
              ),
              CupertinoStyleNotchedCupertinoListTile(
                onTap: () => _selectCustom(),
                titleText: LocaleKeys.custom_title.tr(),
                trailing: GestureDetector(
                  onTap: () {
                    _focusNode.requestFocus();
                    _selectCustom();
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: CupertinoTextField(
                          focusNode: _focusNode,
                          controller: _textController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            FilteringTextInputFormatter.deny(RegExp(r'^0')),
                          ],
                          textAlign: TextAlign.end,
                          padding: EdgeInsetsGeometry.zero,
                          decoration: null,
                          onTap: () => _selectCustom(),
                          onChanged: (value) {
                            //TODO: Save custom value
                            _selectCustom();
                          },
                        ),
                      ),
                      Row(
                        children: [
                          const Text(LocaleKeys.days_title).tr(),
                          const Gap(4),
                          Opacity(
                            opacity: ![7, 14, 30].contains(_value) ? 1 : 0,
                            child: const Icon(CupertinoIcons.checkmark_alt),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (widget.hint != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                widget.hint!,
                style: const TextStyle(
                  color: ThemeHelper.cupertinoBottomSheetHeadingColor,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _selectCustom() {
    final int? parsed = int.tryParse(_textController.text);
    setState(() {
      _value = parsed != null && parsed > 1 ? parsed : null;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
