
part of 'widget_config.dart';

class RowConfig extends WidgetConfig {
  const RowConfig({
    this.mainAxisAlignment = 'center',
    this.crossAxisAlignment = 'center',
    this.mainAxisSize = 'max',
    this.padding = 0,
  });
  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final String mainAxisSize;
  final double padding;

  @override
  WidgetKind get kind => WidgetKind.row;

  factory RowConfig.fromJson(Map<String, dynamic> json) => RowConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'center',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    padding: (json['padding'] as num?)?.toDouble() ?? 0,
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
    'padding': padding,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'Padding(padding: EdgeInsets.all($padding), child: Row('
    'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
    'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
    'mainAxisSize: MainAxisSize.$mainAxisSize, '
    'children: [${children.join(', ')}]))',
  );
}
