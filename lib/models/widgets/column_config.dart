part of 'widget_config.dart';
class ColumnConfig extends WidgetConfig {
  const ColumnConfig({
    this.mainAxisAlignment = 'spaceEvenly',
    this.crossAxisAlignment = 'center',
    this.mainAxisSize = 'max',
    this.padding = 16,
    this.spacing = 12,
  });

  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final String mainAxisSize;
  final double padding;
  final double spacing;

  @override
  WidgetKind get kind => WidgetKind.column;

  factory ColumnConfig.fromJson(Map<String, dynamic> json) => ColumnConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'spaceEvenly',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    padding: (json['padding'] as num?)?.toDouble() ?? 16,
    spacing: (json['spacing'] as num?)?.toDouble() ?? 12,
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
    'padding': padding,
    'spacing': spacing,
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
      'Padding(padding: EdgeInsets.all($padding), child: Column('
      'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
      'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
      'mainAxisSize: MainAxisSize.$mainAxisSize, '
      'children: [${spacedChildren.join(', ')}]))',
    );
  }
}
