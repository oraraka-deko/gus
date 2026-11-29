part of 'widget_config.dart';

class IconConfig extends WidgetConfig {
  const IconConfig({
    this.icon = 'home',
    this.size,
    this.fill,
    this.weight,
    this.grade,
    this.opticalSize,
    this.color,
    this.shadows = const [],
    this.semanticLabel,
    this.textDirection,
    this.applyTextScaling,
    this.blendMode,
    this.fontWeight,
  });

  final String? icon;
  final double? size;
  final double? fill;
  final double? weight;
  final double? grade;
  final double? opticalSize;
  final String? color;
  final List<Map<String, dynamic>> shadows;
  final String? semanticLabel;
  final String? textDirection;
  final bool? applyTextScaling;
  final String? blendMode;
  final String? fontWeight;

  @override
  WidgetKind get kind => WidgetKind.icon;

  factory IconConfig.fromJson(Map<String, dynamic> json) => IconConfig(
    icon: json.containsKey('icon')
        ? json['icon'] as String?
        : 'home',
    size: (json['size'] as num?)?.toDouble(),
    fill: (json['fill'] as num?)?.toDouble(),
    weight: (json['weight'] as num?)?.toDouble(),
    grade: (json['grade'] as num?)?.toDouble(),
    opticalSize: (json['opticalSize'] as num?)?.toDouble(),
    color: json['color'] as String?,
    shadows: [
      for (final shadow in json['shadows'] as List<dynamic>? ?? const [])
        Map<String, dynamic>.from(shadow as Map),
    ],
    semanticLabel: json['semanticLabel'] as String?,
    textDirection: json['textDirection'] as String?,
    applyTextScaling: json['applyTextScaling'] as bool?,
    blendMode: json['blendMode'] as String?,
    fontWeight: json['fontWeight'] as String?,
  );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'icon': icon,
    'size': size,
    'fill': fill,
    'weight': weight,
    'grade': grade,
    'opticalSize': opticalSize,
    'color': color,
    'shadows': shadows,
    'semanticLabel': semanticLabel,
    'textDirection': textDirection,
    'applyTextScaling': applyTextScaling,
    'blendMode': blendMode,
    'fontWeight': fontWeight,
  };
}
