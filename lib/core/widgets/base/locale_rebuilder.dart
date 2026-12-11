import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds every widget below it when the app language changes, so `.tr()` text updates in place, and makes
/// [DateFormat] use the app language rather than the device's.
class LocaleRebuilder extends StatefulWidget {
  final Widget child;

  const LocaleRebuilder({
    super.key,
    required this.child,
  });

  @override
  State<LocaleRebuilder> createState() => _LocaleRebuilderState();
}

class _LocaleRebuilderState extends State<LocaleRebuilder> {
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale;
    Intl.defaultLocale = Intl.verifiedLocale(locale.toString(), DateFormat.localeExists, onFailure: (_) => 'en');
    if (_locale != null && locale != _locale) {
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    }
    _locale = locale;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
