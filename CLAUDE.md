# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Tautulli Remote is a Flutter mobile app (iOS & Android) that serves as a companion for [Tautulli](https://tautulli.com/), a Plex monitoring tool.

## Commands

```bash
# Run the app
flutter run

# Build
flutter build apk          # Android
flutter build ipa          # iOS

# Analyze / lint
flutter analyze

# Test
flutter test

# Code generation (run after changing JSON models or adding features)
dart run build_runner build --delete-conflicting-outputs

# Localization codegen — BOTH commands must be run together
dart run easy_localization:generate -S assets/translations -O lib/translations
dart run easy_localization:generate -S assets/translations -s en.json -O lib/translations -f keys -o locale_keys.g.dart
# The second command requires -s en.json; omitting it leaves many keys out of locale_keys.g.dart.

# Shorebird code push (production updates without app store review)
shorebird release android
shorebird release ios
```

## Architecture

The app follows **Clean Architecture** with **BLoC** state management, organized into 19 feature modules under `lib/features/`. The `image_url` feature is a shared service (no presentation layer) that constructs Tautulli `pms_image_proxy` URLs consumed by all other features for artwork. Features have up to three layers; UI-only features such as `donate` and `wizard` have only `presentation/`:

```
feature_name/
├── data/
│   ├── datasources/     # API + local storage implementations
│   ├── models/          # JSON-serializable models (json_serializable codegen)
│   └── repositories/    # Repository implementations
├── domain/
│   ├── entities/        # Core domain models (no serialization; only a few features)
│   ├── repositories/    # Abstract repository interfaces
│   └── usecases/        # Single-responsibility business logic; return Either<Failure, T>
└── presentation/
    ├── bloc/            # BLoC events/states/blocs
    ├── pages/           # Full-screen widgets
    │   ├── material/
    │   └── cupertino/
    └── widgets/         # Reusable UI components
        ├── base/        # Shared by both styles
        ├── material/
        └── cupertino/
```

**Dependency injection** is handled by GetIt in `lib/dependency_injection.dart`. Datasources, repositories, usecases, and core services are registered as lazy singletons. BLoCs are registered as factories (`registerFactory` / `registerFactoryParam`), and none is a singleton: `SettingsBloc` is created once by the `BlocProvider` in `lib/main.dart`, and every other bloc is created by the page that provides it (each Activity page creates its own `ActivityBloc`). When adding a new feature, register all its components in this file.

**Functional programming:** Usecases return `Either<Failure, T>` from the `dartz` package. Failures are defined in `lib/core/error/` and mapped to user-facing messages in `lib/core/helpers/failure_helper.dart`.

**`adapter.buildImageUrl()` makes no HTTP call.** It returns `Future<ApiResult<Uri>>` only because it reads the server's connection details from SQLite; the `pms_image_proxy` `Uri` itself is built locally. Sequential `await` calls on it per item are fine — there is no network round-trip.

## Dual UI (Material & Cupertino)

The app supports both Material (Android) and Cupertino (iOS) styles, controlled by the `AppStyle` setting. Key implications:

- `lib/app_framework.dart` selects between `_MaterialFramework` and `_CupertinoFramework`
- Feature pages and widgets that differ between styles live in `material/` and `cupertino/` subfolders; widgets shared by both live in `base/`
- Routes are defined in both `materialRoutes` and `cupertinoRoutes` maps in `app_framework.dart`
- **Imports:** Material and Cupertino widgets come from `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`, never `package:flutter/material.dart` or `package:flutter/cupertino.dart`. The SDK versions are deprecated and their types (`ThemeData`, `ColorScheme`, `Material`, ...) are distinct, so a widget that imports them sees only the colors and text styles the bridges pass on. Code shared by both styles (`base/` widgets, helpers, data and domain layers, BLoCs) imports `package:flutter/widgets.dart`, or `dart:ui` if it only needs types like `Color`, and takes style-dependent colors as parameters instead of calling `Theme.of`
- **Compatibility bridges:** Some dependencies still use the SDK libraries (`app_version_update`, `easy_localization`, `fl_chart`, `mobile_scanner`, `rate_my_app`). `app_framework.dart` wraps the Material app in `MaterialUiCompatibilityBridge` and the Cupertino app in `CupertinoUiCompatibilityBridge`, which pass the app's colors and text styles to them. The Cupertino app needs no Material bridge: the SDK's `Theme.of` derives a Material theme from the Cupertino one. The bridges pass no component themes and no `Material` ancestor. Keep them outside the `SettingsSuccess` gate. They also delay the Navigator by a few frames at launch, so launch code that navigates must `await navigatorReady()` (`lib/core/helpers/navigator_helper.dart`) first. Remove them when no dependency imports the SDK libraries
- **Icons:** Material widgets use `font_awesome_flutter` (`FaIcon`/`FaIconData`); Cupertino widgets use `CupertinoIcons`. `lib/core/helpers/icon_helper.dart` maps domain types (e.g. `MediaType`, playback state strings) to `FaIconData` for the Material side

When fixing a bug in a `material_style_` file, always check the corresponding `cupertino_style_` file for the same bug (and vice versa). Both UI stacks are maintained in parallel and bugs are frequently duplicated.

## State Management (BLoC)

- All state management uses `flutter_bloc`
- BLoC statuses use the `BlocStatus` type from `lib/core/types/bloc_status.dart`
- BLoCs are provided at the page level via `BlocProvider` and accessed with `context.read<>()` / `context.watch<>()`
- `Equatable` is used on all events and states for equality comparisons

**`Equatable.props` must include every field.** If a field is omitted, `BlocBuilder` will not rebuild when that field changes — the failure is silent and hard to diagnose. This applies to models, states, and events alike.

**`SettingsSuccess` framework guarantee.** Both `_MaterialFramework` and `_CupertinoFramework` gate all child content behind `if (state is SettingsSuccess)` in their `builder:` callbacks. `tautulli_remote.dart` also `await`s `stream.firstWhere((s) => s is SettingsSuccess)` before dispatching any follow-on events. No page, handler, or `initState` can be reached before `SettingsSuccess` is established, with one exception below. The `state as SettingsSuccess` pattern throughout the UI is intentionally safe — it is not a missing type guard.

The exception is the settings error screen (`MaterialStyleSettingsNotLoaded` / `CupertinoStyleSettingsNotLoaded`), which opens the Logs and Data Dump pages in its own `SettingsErrorNavigator` while settings have not loaded. Those pages, and the shared widgets they use (`CupertinoStylePageScaffold`, `Text.sensitive()`), must not cast the state or use `navigatorKey`.

## Key Conventions

- **Line length:** 120 characters (configured in `analysis_options.yaml`)
- **Trailing commas:** Preserved (formatter respects existing commas)
- **Const:** Prefer const constructors and declarations everywhere
- **Branches:** All PRs target `develop`, not `main`
- **Localization:** All user-facing strings must use `easy_localization` — no hardcoded English strings, except text that is the same in every language (see Translation Keys). Translation files are in `assets/translations/`; the codegen loader is at `lib/translations/codegen_loader.g.dart`
- **Docs:** User docs live in `website/docs/`. When a change alters what a user sees or does (screen, setting, default, label, notification, requirement, or a bug the docs give a workaround for), update the matching page in the same change and run `node website/generate-docs.mjs`. When adding a version to the in-app changelog, check every entry against the docs and list the screenshots that no longer match.
- **Git commits:** Never stage or commit files unless the user explicitly asks. Do not run `git add` or `git commit` automatically at the end of a task.

**`PrimaryScrollController` ownership:** When a widget uses `PrimaryScrollController.of(context)` rather than creating its own controller, do not call `.dispose()` on it — the ancestor owns it. Assign the reference in `didChangeDependencies()`, not `build()`, and only call `.removeListener()` in dispose.

## Tests

Test folders match `lib/`: the tests for `lib/features/history/` are in `test/features/history/`. Code shared by tests is in `test/support/`; use it before writing another copy of a fake.

- **Pass and fail:** each behavior has a case that works and a case that fails or sits on the edge.
- **Seen red once:** break the line a new test protects, see that test fail, then restore the line.
- **No red or skipped tests on `develop`:** a bug's test lands with its fix. Never write a test that expects behavior known to be wrong.
- **Both styles:** widget tests loop over `AppStyle.values`.
- **Fakes check what they are asked:** they record arguments and events, and the test checks them. Extend `Fake`, so that a call the test does not expect fails it. A fake that only one test needs stays in that test.
- **No real waiting:** use `fakeAsync` or `pumpEventQueue()`, not a delay. A test must not depend on the computer's time zone, language, or folders, or on the order the tests run in.
- **Fake only the edges** (HTTP, database, plugins) and use the real code between them.
- **Shared bloc caches:** many blocs keep their data in variables outside the class, which carry over from one test to the next. Call `resetBlocCaches()` in `setUp`, and add any new variable to it.
- **Local servers:** a file that uses `test/support/server.dart` can contain only `test()`. `testWidgets` and `TestWidgetsFlutterBinding` block real requests for the whole file.

## Translation Keys

Keys in `assets/translations/en.json` take the form `<area>_<what>_<role>` in snake_case. `<area>` is the feature or screen (`donate_`, `wizard_`, `server_registration_`); strings shared across screens omit it (`cancel_title`, `save_title`).

- **Role suffixes:** `_title` (headings, section headers, list tile titles, tab names, and button labels — not `_button`), `_subtitle` (list tile subtitles; may stand alone when the tile title is a literal, e.g. `tautulli_theme_subtitle`), `_dialog_title` / `_dialog_content`, `_heading_card_title` / `_heading_card_content`, `_content` (other body text in cards, banners, and info popups), `_snackbar_message`, `_toast_message`, `_empty_message`, `_failed_message`, `_hint`, `_validation`, `_menu_item`, and `_format` (a string that wraps a value, e.g. `time_left_format`). There is no `_footer`.
- **Plain keys:** a short standalone string that fits no role gets a key that spells out its text, with no area prefix: `no_data`, `never`, `no_app_store_fees`.
- **Descriptive keys:** prose that fits no role gets an area prefix and a name for what it is, with no role suffix: `about_legalese`, `wizard_closing_support`.
- **Multi-part prose:** number the parts with digits: `_text_1`, `_text_2`. Older keys such as `server_registration_bullet_one` use words; do not copy them.
- **Errors:** `error_message_<case>` and `error_suggestion_<case>` pairs, mapped in `lib/core/helpers/failure_helper.dart`.

`_title` values capitalize every word, including short words (`Buy Me A Burger`, `Go To Album`); the exception is a `_dialog_title` or `_heading_card_title` that is a full sentence (`Are you sure you want to exit?`). All other roles use sentence case. `{}` is a positional placeholder filled with `.tr(args: [...])`. `%...%` marks a tappable span that the widget splits out of the string. Text that is the same in every language, such as brand names (`'Tautulli'`, `'Ko-fi'`), is a literal in code, not a key.

Add new keys only to `en.json`, at their alphabetical position near related keys; other languages are translated through Weblate and fall back to English until then. Then run both localization codegen commands under Commands.

## SSL Certificate Pinning

`lib/main.dart` overrides `HttpClient` with a custom `MyHttpOverrides` that allows self-signed certificates by comparing the PEM hash against a user-configured allowlist. This is how users with self-hosted Tautulli instances using custom certs connect without errors.

## Notifications & App Lifecycle

`lib/tautulli_remote.dart` handles app-level initialization: Firebase Messaging and push-relay registration, FLog structured logging, the app store update check (`app_version_update` on iOS, `in_app_update` on Android), and device re-registration. Notification taps arrive from the native message handlers (`PushMessagingService` on Android, the notification service extension on iOS) and their actions (e.g., "watched") are routed to specific pages from here.

Shorebird patches are not downloaded automatically (`auto_update: false` in `shorebird.yaml`). The Data Dump page checks for and installs them on demand, and `SettingsBloc` reads the current patch number.

## Persistence (Two-Tier Storage)

- **SQLite** (`lib/core/database/`) — stores server configurations (connection addresses, tokens, custom headers). Managed by `DBProvider` singleton using `sqflite`.
- **SharedPreferences** (`lib/core/local_storage/`) — stores all other app settings (theme, app style, active server, etc.).

When adding server-level fields, update the SQLite schema and `ServerModel`. When adding global app settings, use `LocalStorage`/SharedPreferences.

## Multi-Server & Connection Failover

Each server has a primary and optional secondary connection address. `lib/core/api/tautulli_connection_adapter.dart` transparently fails over to the secondary address when the primary fails and updates `primaryActive` on the server record. All API calls go through `TautulliConnectionAdapter` via `adapter.call(tautulliId: tautulliId, action: (client) => client.execute('command_name', params: {...}))`, which resolves the correct server, handles failover, and returns `ApiResult<T>`. Datasources unpack this into `Tuple2<T, bool>` for the repository layer.

The app deliberately uses the `tautulli` package's raw executor (`client.execute`) and parses responses into its own Equatable models — the package's typed service methods (`client.<service>.<method>`) and models are unused because they lack value equality, which BLoC state comparison requires. This means most breaking changes in the package's typed API don't affect the app; the relevant surface is `execute`, `ImageService.buildImageUrl`, `TautulliConnection`, and the exception classes. Since tautulli 3.1.0, `TautulliClient.close()` does not close an injected http client, so the adapter tracks its `IOClient` and closes it itself in `finally`.

## Shared Core Widgets

`lib/core/widgets/` contains shared UI primitives used across features:
- `base/` — platform-agnostic widgets (e.g., `ImageGradientBackground`, `MediaTypeIcon`, and the `.sensitive()` extensions in `sensitive_text.dart`)
- `material/` and `cupertino/` — platform-specific variants of shared components

Prefer these over reimplementing similar functionality inside a feature.

## API Response Parsing

**`Cast` utility** (`lib/core/utilities/cast.dart`) — all coercions from raw API strings/ints to domain types (enums, booleans, etc.) go through static methods here (e.g., `Cast.castStringToMediaType`, `Cast.castToBool`). Use `Cast` methods in `@JsonKey` annotations and model constructors rather than writing ad-hoc parsing logic.

**Datasource return convention** — datasources that call Tautulli return `Tuple2<T, bool>` from `dartz`, where the `bool` indicates whether the **primary** connection was active for that response. Repository implementations use this to update `primaryActive` on the server record.

**`Tuple2` success flags** — when a datasource returns `Tuple2<bool, bool>`, `value1` is the operation success flag and `value2` is `primaryActive`. Reaching the `Right` branch only means the HTTP call succeeded, not that Tautulli's operation itself succeeded. Always check `value1` before emitting a success state from a BLoC.

## Custom Package Forks

Two dependencies are Git forks maintained in the `TheMeanCanEHdian` GitHub account:
- `f_logs` — structured logging (branch: `tautulli-remote`)
- `flutter_inner_drawer` — inner navigation drawer

If these packages need changes, fork or modify them in their respective repos; don't vendor the source directly.

## Code Generation

Several files are auto-generated and should not be manually edited:
- `lib/translations/codegen_loader.g.dart` — localization loader (generated by `easy_localization:generate`)
- `lib/translations/locale_keys.g.dart` — localization key constants (generated by `easy_localization:generate`)
- `*.g.dart` files alongside models — JSON serialization via `json_serializable`

## Recurring Pitfalls

These are non-obvious issues that have caused real bugs in this codebase. Check for them when writing or reviewing code in the affected areas.

**`copyWith` null is a no-op.** All `copyWith` methods use `value ?? this.field`. Passing `null` as a named argument preserves the existing field value — it does not clear it. If you need to clear a nullable field, the current `copyWith` signatures cannot express it; you must construct a new object directly or add a sentinel wrapper.

**`Either.fold` closure variable shadowing.** If an outer variable is named `failure` and the fold closure parameter is also named `failure`, any assignment inside the closure (`failure = someValue`) is a self-assignment — the outer variable is never updated and `state.failure` will always be null on error. Rename the outer variable (e.g. `emittedFailure`) to avoid this. This exact pattern caused C-8 (`UserStatisticsBloc`) and H-14 (`LibraryStatisticsBloc`).

**Dart type promotion does not apply to globals or class fields.** Null-checking a file-level variable or instance field does not promote its type inside the `if` block. Copy it to a local variable first: `final id = globalIdCache; if (id == null) return; // id is non-null here`.

**`throw SomeException` throws the `Type`, not an instance.** Always use `throw SomeException()`. Throwing a `Type` object is caught by generic `catch (e)` but not by typed catch clauses, so the error is silently mishandled.

**Renaming a manifest-declared Android component breaks the previous version's running processes.** `minifyEnabled true` means R8 keeps an Android component class only because the merged manifest names it — there is no blanket `-keep` for Activity or Service subclasses. So version N's dex does not contain a component name that version N+1's manifest introduces. When a package is replaced in place and the old process survives, Android resolves the launch against the **new** manifest but loads the class through the old process's `LoadedApk` class loader, which is built once over the original APK and never rebuilt (`updateApplicationInfo` can only append paths). The result is `ClassNotFoundException` for a class that exists perfectly well in the installed build. This really happened: `d0195a60` renamed the launcher from `io.flutter.embedding.android.FlutterActivity` to `.MainActivity`, and a 3.5.2 process that outlived the update to 3.6.x crashed on launch (Crashlytics `ca8f7f21`). The rule is not "never rename" — it has happened twice — but **ship one release carrying both names**: an `<activity-alias>`, or retain the outgoing class as a thin subclass, or add an explicit `-keep` for it, and drop the alias only in the release after. This applies to **every** manifest-declared component, not just the launcher; the same commit introduced `.PushMessagingService`, which is the identical trap for a straddling process that receives a push.

**Language changes rebuild the whole tree.** `LocaleRebuilder` (`lib/core/widgets/base/locale_rebuilder.dart`) sits in both app builders and rebuilds every widget below it when the language changes, so `.tr()` text updates in place and widgets need no `context.locale;` line. It cannot refresh translated text computed once and kept, such as a string set in `initState` or stored in bloc state; that stays in the old language until it is computed again. Blocs therefore store the `Failure`, and widgets build its text with `FailureHelper`.
