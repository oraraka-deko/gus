import 'dart:convert';

part 'row_config.dart';
part 'column_config.dart';
part 'image_config.dart';
part 'textButton_config.dart';
part 'text_config.dart';
part 'editableText_config.dart';
part 'listview_config.dart';
enum WidgetKind { row, column, image, textButton, text, editableText, listView }

abstract class WidgetConfig {
  const WidgetConfig();

  WidgetKind get kind;
  Map<String, dynamic> toJson();
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  });

  static WidgetConfig fromJson(Map<String, dynamic> json) {
    final kind = WidgetKind.values.byName(json['kind'] as String);
    return switch (kind) {
      WidgetKind.row => RowConfig.fromJson(json),
      WidgetKind.column => ColumnConfig.fromJson(json),
      WidgetKind.image => ImageConfig.fromJson(json),
      WidgetKind.textButton => TextButtonConfig.fromJson(json),
      WidgetKind.text => TextConfig.fromJson(json),
      WidgetKind.editableText => EditableTextConfig.fromJson(json),
      WidgetKind.listView => ListViewConfig.fromJson(json),
    };
  }

  static WidgetConfig fromCode(String code) {
    final json = _decodeTaggedJson(code, 'GUS_CONFIG');
    return fromJson(json);
  }

  String _taggedCode(String expression) =>
      '$expression /*GUS_CONFIG:${_encodeTaggedJson(toJson())}*/';
}








Map<String, dynamic> _decodeTaggedJson(String source, String tag) {
  final match = RegExp('/\\*$tag:([A-Za-z0-9_-]+)\\*/')
      .allMatches(source)
      .lastOrNull;
  if (match == null) throw FormatException('Missing $tag metadata');
  final encoded = match.group(1)!;
  final padding = '=' * ((4 - encoded.length % 4) % 4);
  final decoded = utf8.decode(base64Url.decode('$encoded$padding'));
  final json = jsonDecode(decoded);
  if (json is! Map<String, dynamic>) {
    throw FormatException('Invalid $tag metadata');
  }
  return json;
}

String _encodeTaggedJson(Map<String, dynamic> json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

extension<T> on Iterable<T> {
  T? get lastOrNull {
    if (isEmpty) return null;
    return last;
  }
}
