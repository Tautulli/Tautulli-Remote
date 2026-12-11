import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli_remote/core/widgets/base/locale_rebuilder.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

class _Label extends StatelessWidget {
  final String id;

  const _Label(this.id);

  @override
  Widget build(BuildContext context) => Text('$id ${LocaleKeys.close_title.tr()}');
}

void main() {
  testWidgets('a language change updates const text and dates on every page and keeps state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    final navigator = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('de')],
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const CodegenLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            navigatorKey: navigator,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [...context.localizationDelegates, ...GlobalMaterialLocalizations.delegates],
            builder: (_, child) => LocaleRebuilder(child: child!),
            home: const Scaffold(body: _Label('behind')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Column(children: [_Label('top'), TextField()])),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'typed');

    await tester.runAsync(() => tester.element(find.byType(TextField)).setLocale(const Locale('de')));
    await tester.pump();

    expect(find.text('top Schließen'), findsOneWidget);
    expect(find.text('behind Schließen', skipOffstage: false), findsOneWidget);
    expect(find.text('typed'), findsOneWidget);
    expect(DateFormat('yMMMMd').format(DateTime(2014, 10, 29)), '29. Oktober 2014');
  });
}
