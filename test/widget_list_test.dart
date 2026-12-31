import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/widget_list.dart';

void main() {
  test('doc/WIDGET_LIST.md is up to date', () {
    expect(
      File(widgetListPath).readAsStringSync().replaceAll('\r\n', '\n'),
      buildWidgetList(),
      reason: 'Run: dart run tool/widget_list.dart',
    );
  });

  test('skills name only widgets that exist', () {
    final source = Directory('lib/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');
    final skills = Directory('skills').listSync().whereType<Directory>();
    expect(skills, isNotEmpty);
    for (final skill in skills) {
      final name = skill.uri.pathSegments.lastWhere((part) => part.isNotEmpty);
      final text = File('${skill.path}/SKILL.md').readAsStringSync();
      expect(text, startsWith('---\nname: $name\ndescription: '));
      for (final match in RegExp(
        r'\b(?:Frosted|App|Auth)[A-Z]\w+',
      ).allMatches(text)) {
        expect(
          RegExp('\\b(?:class|enum|typedef) ${match[0]}\\b').hasMatch(source),
          isTrue,
          reason: '$name mentions ${match[0]}',
        );
      }
    }
  });
}
