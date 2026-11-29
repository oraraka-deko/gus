part of 'widget_config.dart';

class TextConfig extends WidgetConfig {
  const TextConfig({
    this.data = 'Text',
    this.fontSize = 18,
    this.color = 'FFFFFFFF',
    this.fontWeight = 'normal',
    this.textAlign = 'center',
  });

  final String data;
  final double fontSize;
  final String color;
  final String fontWeight;
  final String textAlign;

  @override
  WidgetKind get kind => WidgetKind.text;

  factory TextConfig.fromJson(Map<String, dynamic> json) => TextConfig(
    data: json['data'] as String? ?? 'Text',
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
    color: json['color'] as String? ?? 'FFFFFFFF',
    fontWeight: json['fontWeight'] as String? ?? 'normal',
    textAlign: json['textAlign'] as String? ?? 'center',
  );

  factory TextConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! TextConfig) {
      throw const FormatException('Expected Text code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'data': data,
    'fontSize': fontSize,
    'color': color,
    'fontWeight': fontWeight,
    'textAlign': textAlign,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'Text(${jsonEncode(data)}, textAlign: TextAlign.$textAlign, '
    'style: TextStyle(fontSize: $fontSize, color: Color(0x$color), '
    'fontWeight: FontWeight.$fontWeight))',
  );
}