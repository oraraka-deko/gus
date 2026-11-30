part of 'widget_config.dart';

class RowConfig extends WidgetConfig {
  const RowConfig({
    this.mainAxisAlignment = 'center',
    this.crossAxisAlignment = 'center',
    this.mainAxisSize = 'max',
    this.textDirection = 'ltr',
    this.verticalDirection = 'up',
    this.textBaseline = 'alphabetic',
    this.spacing = 0,
  });

  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final String mainAxisSize;
  final String verticalDirection;
  final String textDirection;
  final String textBaseline;
  final double spacing;

  RowConfig copyWith({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    String? mainAxisSize,
    String? verticalDirection,
    String? textDirection,
    String? textBaseline,
    double? spacing,
  }) => RowConfig(
    mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
    crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
    mainAxisSize: mainAxisSize ?? this.mainAxisSize,
    verticalDirection: verticalDirection ?? this.verticalDirection,
    textDirection: textDirection ?? this.textDirection,
    textBaseline: textBaseline ?? this.textBaseline,
    spacing: spacing ?? this.spacing,
  );

  @override
  WidgetKind get kind => WidgetKind.row;

  factory RowConfig.fromJson(Map<String, dynamic> json) => RowConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'center',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    spacing: (json['spacing'] as num?)?.toDouble() ?? 0,
    verticalDirection: json['verticalDirection'] as String? ?? 'up',
    textDirection: json['textDirection'] as String? ?? 'ltr',
    textBaseline: json['textBaseline'] as String? ?? 'alphabetic',
  );

  factory RowConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! RowConfig) throw const FormatException('Expected Row code');
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'mainAxisAlignment': mainAxisAlignment,
    'crossAxisAlignment': crossAxisAlignment,
    'mainAxisSize': mainAxisSize,
    'spacing': spacing,
    'textBaseline': textBaseline,
    'verticalDirection': verticalDirection,
    'textDirection': textDirection,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'Row('
    'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
    'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
    'mainAxisSize: MainAxisSize.$mainAxisSize, '
    'textDirection: TextDirection.$textDirection, '
    'verticalDirection: VerticalDirection.$verticalDirection, '
    'textBaseline: TextBaseline.$textBaseline, '
    'spacing: $spacing, '
    'children: [${children.join(', ')}])',
  );
}
