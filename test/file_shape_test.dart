import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// One public top-level declaration per file in lib/src, the file named after it in snake case (GoldenMatrix ->
// golden_matrix.dart). Private helpers, such as a widget's State, stay in the file of the one type that uses them.
final _declaration = RegExp(
  r'^(?:@\w+\s+)*(?:(?:abstract|base|final|interface|sealed|mixin)\s+)*(?:class|enum|mixin|extension type|extension|typedef)\s+([A-Za-z]\w*)',
  multiLine: true,
);

String _snake(String name) => name.replaceAllMapped(RegExp('(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}').toLowerCase();

void main() {
  test('lib/src holds one public type per file, named like the file', () {
    final problems = <String>[];
    final files = Directory('lib/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final names = _declaration
          .allMatches(file.readAsStringSync())
          .map((m) => m[1]!)
          .where((name) => !name.startsWith('_'))
          .toList();
      final fileName = file.uri.pathSegments.last.replaceAll('.dart', '');
      if (names.length > 1) {
        problems.add('${file.path} declares ${names.length} types: ${names.join(', ')}');
      } else if (names.length == 1 && fileName != _snake(names.single)) {
        problems.add('${file.path} declares ${names.single}; name the file ${_snake(names.single)}.dart');
      }
    }
    expect(problems, isEmpty);
  });
}
