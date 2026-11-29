part of 'widget_config.dart';

class EditableTextConfig extends WidgetConfig {
  const EditableTextConfig({
    this.hintText = 'Enter text',
    this.initialText = '',
    this.maxLines = 1,
    this.obscureText = false,
  });

  final String hintText;
  final String initialText;
  final int maxLines;
  final bool obscureText;

  @override
  WidgetKind get kind => WidgetKind.editableText;

  factory EditableTextConfig.fromJson(Map<String, dynamic> json) =>
      EditableTextConfig(
        hintText: json['hintText'] as String? ?? 'Enter text',
        initialText: json['initialText'] as String? ?? '',
        maxLines: json['maxLines'] as int? ?? 1,
        obscureText: json['obscureText'] as bool? ?? false,
      );

  factory EditableTextConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! EditableTextConfig) {
      throw const FormatException('Expected EditableText code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'hintText': hintText,
    'initialText': initialText,
    'maxLines': maxLines,
    'obscureText': obscureText,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'TextFormField(initialValue: ${jsonEncode(initialText)}, maxLines: $maxLines, '
    'obscureText: $obscureText, decoration: InputDecoration('
    'hintText: ${jsonEncode(hintText)}))',
  );
}
