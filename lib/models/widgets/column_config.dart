part of 'widget_config.dart';
class ColumnConfig extends WidgetConfig {
  const ColumnConfig({
    this.mainAxisAlignment = 'spaceEvenly',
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
  ColumnConfig copyWith({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    String? mainAxisSize,
    String? verticalDirection,
    String? textDirection,
    String? textBaseline,
    double? spacing,
  }) => ColumnConfig(
    mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
    crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
    mainAxisSize: mainAxisSize ?? this.mainAxisSize,
    verticalDirection: verticalDirection ?? this.verticalDirection,
    textDirection: textDirection ?? this.textDirection,
    textBaseline: textBaseline ?? this.textBaseline,
    spacing: spacing ?? this.spacing,
  );

  @override
  WidgetKind get kind => WidgetKind.column;

  factory ColumnConfig.fromJson(Map<String, dynamic> json) => ColumnConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'spaceEvenly',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    spacing: (json['spacing'] as num?)?.toDouble() ?? 0,
    verticalDirection: json['verticalDirection'] as String? ?? 'up',
    textDirection: json['textDirection'] as String? ?? 'ltr',
    textBaseline: json['textBaseline'] as String? ?? 'alphabetic',
  );

  factory ColumnConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! ColumnConfig) {
      throw const FormatException('Expected Column code');
    }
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
  }) {
    final spacedChildren = <String>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0 && spacing > 0) {
        spacedChildren.add('SizedBox(height: $spacing)');
      }
      spacedChildren.add(children[index]);
    }
    return _taggedCode(
      'Column('
      'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
      'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
      'mainAxisSize: MainAxisSize.$mainAxisSize, '
          'textDirection: TextDirection.$textDirection, '
    'verticalDirection: VerticalDirection.$verticalDirection, '
    'textBaseline: TextBaseline.$textBaseline, '
    'spacing: $spacing, '
      'children: [${spacedChildren.join(', ')}]))',
    );
  }
}
