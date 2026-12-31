import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// A variable outside a class starts in the first column.
final _variable = RegExp(r'^(?!const )\w.* (\w+Cache)(?: = (.+))?;$', multiLine: true);

void main() {
  test('resetBlocCaches gives every shared bloc variable its starting value', () {
    final reset = File('test/support/bloc_caches.dart').readAsLinesSync().map((line) => line.trim()).toList();
    final blocs = Directory(
      'lib/features',
    ).listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('_bloc.dart'));
    int found = 0;

    for (final bloc in blocs) {
      final prefix = '${bloc.uri.pathSegments.last.replaceFirst('_bloc.dart', '')}.';
      final lines = [
        for (final line in reset)
          if (line.startsWith(prefix)) line.replaceAll(prefix, ''),
      ];
      for (final match in _variable.allMatches(bloc.readAsStringSync())) {
        found++;
        final name = match[1]!;
        expect(
          lines,
          contains(name.startsWith('_') ? startsWith('clear') : '$name = ${match[2] ?? 'null'};'),
          reason: '$name in ${bloc.path}',
        );
      }
    }

    expect(found, greaterThan(40));
  });
}
