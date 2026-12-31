import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/features/settings/data/models/custom_header_model.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/cupertino/bottom_sheets/cupertino_style_custom_http_header_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/cupertino/bottom_sheets/cupertino_style_edit_custom_http_header_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/cupertino/bottom_sheets/cupertino_style_server_connection_address_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/cupertino/cupertino_style_server_registration_step_two.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/material/bottom_sheets/material_style_custom_http_header_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/material/bottom_sheets/material_style_edit_custom_http_header_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/material/bottom_sheets/material_style_server_connection_address_bottom_sheet.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/material/material_style_server_registration_step_two.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

const _server = ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: 'Test',
  plexIdentifier: 'plex',
  tautulliId: 'tautulli',
  primaryConnectionAddress: 'http://test',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'test',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

// Leaves only a custom header to add.
const _headers = [CustomHeaderModel(key: 'Authorization', value: 'Basic YTpi')];

Widget _material(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Widget _cupertino(Widget child) => CupertinoApp(
  home: CupertinoPageScaffold(child: SingleChildScrollView(child: child)),
);

void main() {
  setUpAll(() => Localization.load(const Locale('en'), translations: Translations(CodegenLoader.mapLocales['en']!)));

  final addHeader = {
    'Material': _material(
      const MaterialStyleCustomHttpHeaderBottomSheet(forRegistration: true, currentHeaders: _headers),
    ),
    'Cupertino': _cupertino(
      const CupertinoStyleCustomHttpHeaderBottomSheet(forRegistration: true, currentHeaders: _headers),
    ),
  };
  final editHeader = {
    'Material': _material(
      const MaterialStyleEditCustomHttpHeaderBottomSheet(forRegistration: true, existingKey: 'key', existingValue: 'a'),
    ),
    'Cupertino': _cupertino(
      const CupertinoStyleEditCustomHttpHeaderBottomSheet(
        forRegistration: true,
        existingKey: 'key',
        existingValue: 'a',
      ),
    ),
  };
  final address = {
    'Material': _material(const MaterialStyleServerConnectionAddressBottomSheet(primary: true, server: _server)),
    'Cupertino': _cupertino(
      const CupertinoStyleServerConnectionAddressBottomSheet(primary: true, server: _server, title: 'title'),
    ),
  };
  final registration = {
    'Material': _material(
      MaterialStyleServerRegistrationStepTwo(
        primaryController: TextEditingController(),
        secondaryController: TextEditingController(),
        tokenController: TextEditingController(),
      ),
    ),
    'Cupertino': _cupertino(
      CupertinoStyleServerRegistrationStepTwo(
        primaryController: TextEditingController(),
        secondaryController: TextEditingController(),
        tokenController: TextEditingController(),
      ),
    ),
  };

  for (final style in ['Material', 'Cupertino']) {
    for (final (name, forms, fields) in [
      ('add header', addHeader, 2),
      ('edit header', editHeader, 2),
      ('address', address, 1),
      ('registration', registration, 3),
    ]) {
      testWidgets('$style: the keyboard does not change what is typed in the $name form', (tester) async {
        await tester.pumpWidget(forms[style]!);

        final texts = tester.widgetList<EditableText>(find.byType(EditableText));
        expect(texts, hasLength(fields));
        for (final text in texts) {
          expect(text.autocorrect, isFalse);
          expect(text.smartDashesType, SmartDashesType.disabled);
          expect(text.smartQuotesType, SmartQuotesType.disabled);
        }
      });
    }

    for (final (name, value, fields) in [
      ('a password with colons', 'Basic ${base64Encode(utf8.encode('user:abc:12:3'))}', ['user', 'abc:12:3']),
      ('a login that is not encoded', 'Basic user:pass', ['Authorization', 'Basic user:pass']),
      ('an encoded value without a colon', 'Basic dXNlcg==', ['Authorization', 'Basic dXNlcg==']),
      ('an encoded value that is not text', 'Basic /w==', ['Authorization', 'Basic /w==']),
      ('another kind of login', 'Bearer abc', ['Authorization', 'Bearer abc']),
    ]) {
      testWidgets('$style: the edit form shows $name whole', (tester) async {
        await tester.pumpWidget(
          style == 'Material'
              ? _material(
                  MaterialStyleEditCustomHttpHeaderBottomSheet(
                    forRegistration: true,
                    existingKey: 'Authorization',
                    existingValue: value,
                  ),
                )
              : _cupertino(
                  CupertinoStyleEditCustomHttpHeaderBottomSheet(
                    forRegistration: true,
                    existingKey: 'Authorization',
                    existingValue: value,
                  ),
                ),
        );

        final texts = tester.widgetList<EditableText>(find.byType(EditableText)).map((text) => text.controller.text);
        expect(texts, fields);
      });
    }

    for (final (name, forms) in [('add', addHeader), ('edit', editHeader)]) {
      testWidgets('$style: the $name header form says which characters a value can have', (tester) async {
        await tester.pumpWidget(forms[style]!);
        await tester.enterText(find.byType(EditableText).first, 'X-Name');
        await tester.enterText(find.byType(EditableText).last, 'it’s');
        await tester.tap(find.text(LocaleKeys.save_title.tr()));
        await tester.pump();

        expect(find.text(LocaleKeys.custom_http_header_value_validation.tr()), findsOneWidget);
      });
    }
  }
}
