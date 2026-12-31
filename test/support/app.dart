import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/types/app_style.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';

/// Makes `.tr()` return English instead of the key.
void loadEnglish() =>
    Localization.load(const Locale('en'), translations: Translations(CodegenLoader.mapLocales['en']!));

Future<void> pumpApp(WidgetTester tester, AppStyle style, Widget home, {List<BlocProvider> providers = const []}) {
  final app = switch (style) {
    AppStyle.material => MaterialApp(home: home),
    AppStyle.cupertino => CupertinoApp(home: home),
  };
  return tester.pumpWidget(providers.isEmpty ? app : MultiBlocProvider(providers: providers, child: app));
}
