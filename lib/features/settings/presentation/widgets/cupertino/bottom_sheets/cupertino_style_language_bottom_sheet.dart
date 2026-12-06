import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/helpers/translation_helper.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../../translation/presentation/bloc/translation_bloc.dart';

class CupertinoStyleLanguageBottomSheet extends StatelessWidget {
  final Locale initialValue;

  const CupertinoStyleLanguageBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    List<Locale> locales = TranslationHelper.supportedLocales();
    locales.sort(
      (a, b) => TranslationHelper.localeToEnglishString(a).compareTo(
        TranslationHelper.localeToEnglishString(b),
      ),
    );

    return CupertinoStyleModalPopupScaffold(
      middleText: LocaleKeys.language_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      child: CupertinoStyleListSection(
        hasLeading: false,
        children: locales
            .map(
              (locale) => CupertinoStyleNotchedCupertinoListTile(
                onTap: () {
                  context.read<TranslationBloc>().add(
                    TranslationLocaleUpdated(locale),
                  );
                  context.setLocale(locale);
                  Navigator.of(context).pop();
                },
                titleText: TranslationHelper.localeToString(locale),
                subtitleText: locale.languageCode != 'en' ? TranslationHelper.localeToEnglishString(locale) : null,
                trailing: initialValue == locale ? const Icon(CupertinoIcons.checkmark_alt) : null,
              ),
            )
            .toList(),
      ),
    );
  }
}
