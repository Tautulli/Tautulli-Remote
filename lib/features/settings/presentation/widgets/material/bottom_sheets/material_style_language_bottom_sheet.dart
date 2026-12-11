import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/helpers/translation_helper.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../../translation/presentation/bloc/translation_bloc.dart';

class MaterialStyleLanguageBottomSheet extends StatelessWidget {
  final Locale initialValue;

  const MaterialStyleLanguageBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    final List<Locale> locales = TranslationHelper.supportedLocales()
      ..sort(
        (a, b) => TranslationHelper.localeToEnglishString(a).compareTo(
          TranslationHelper.localeToEnglishString(b),
        ),
      );

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.language_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<Locale>(
          groupValue: initialValue,
          onChanged: (locale) {
            context.read<TranslationBloc>().add(TranslationLocaleUpdated(locale!));
            context.setLocale(locale);
            Navigator.of(context).pop();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: locales.map((locale) {
              return MaterialStyleRadioListTile(
                value: locale,
                title: Text(TranslationHelper.localeToString(locale)),
                subtitle: locale.languageCode != 'en' ? Text(TranslationHelper.localeToEnglishString(locale)) : null,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
