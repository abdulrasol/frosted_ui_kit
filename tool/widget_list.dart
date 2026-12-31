import 'dart:io';

/// Path of the generated document.
const widgetListPath = 'doc/WIDGET_LIST.md';

/// Classes listed under their corrected alias instead of the declared name.
const _aliases = {'FrostedNavigationButtomBar': 'FrostedNavigationBottomBar'};

final _widget = RegExp(
  r'^class ([A-Z]\w*)\s+extends (?:Stateless|Stateful|Inherited)\w*',
  multiLine: true,
);

/// Builds the widget list from the source files the package exports.
///
/// Run from the package root: `dart run tool/widget_list.dart`.
String buildWidgetList() {
  final exports = RegExp(r"export '(src/(?:shared|utils)/[^']+)'")
      .allMatches(File('lib/frosted_ui_kit.dart').readAsStringSync())
      .map((match) => 'lib/${match[1]}');
  final rows = <String>[];
  for (final path in exports) {
    final source = File(path).readAsStringSync().replaceAll('\r\n', '\n');
    for (final match in _widget.allMatches(source)) {
      final name = match[1]!;
      final next = source.indexOf(RegExp('^}', multiLine: true), match.end);
      final body = source.substring(match.end, next);
      rows.add(
        '| `${_aliases[name] ?? name}` | ${_summary(source.substring(0, match.start))} | '
        '${_required(name, body)} | `${path.split('/').last}` |',
      );
    }
  }
  rows.sort();
  return '''
# Widget List

Generated from the source by `dart run tool/widget_list.dart`. Do not edit by hand.
For examples and every parameter, see the [catalog](FROSTED_UI_KIT.md).

| Widget | Use it for | Required | File |
| --- | --- | --- | --- |
${rows.join('\n')}
''';
}

/// First sentence of the documentation directly above a declaration.
String _summary(String before) {
  final lines = <String>[];
  for (final line in before.trimRight().split('\n').reversed) {
    if (line.startsWith('@')) continue;
    if (!line.startsWith('///')) break;
    lines.insert(0, line.substring(3).trim());
  }
  final paragraph = lines.takeWhile((line) => line.isNotEmpty).join(' ');
  final end = paragraph.indexOf(RegExp(r'\.(\s|$)'));
  return (end < 0 ? paragraph : paragraph.substring(0, end + 1))
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]'), (match) => '`${match[1]}`')
      .replaceAll('|', r'\|');
}

/// Required parameters of the unnamed constructor, or of the first named one.
String _required(String name, String body) {
  final start = body.indexOf(RegExp('\\b$name(\\.\\w+)?\\(\\{'));
  if (start < 0) return '';
  final end = body.indexOf('})', start);
  return RegExp(r'required (?:this\.|super\.|[\w<>?,() ]+ )(\w+)')
      .allMatches(body.substring(start, end))
      .map((match) => '`${match[1]}`')
      .join(', ');
}

void main() {
  File(widgetListPath).writeAsStringSync(buildWidgetList());
  stdout.writeln('Wrote $widgetListPath');
}
