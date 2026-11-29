part of 'widget_config.dart';
class ListViewConfig extends WidgetConfig {
  const ListViewConfig({
    this.scrollDirection = 'vertical',
    this.reverse = false,
    this.padding = 0,
    this.shrinkWrap = false,
  });

  final String scrollDirection;
  final bool reverse;
  final double padding;
  final bool shrinkWrap;

  @override
  WidgetKind get kind => WidgetKind.listView;

  factory ListViewConfig.fromJson(Map<String, dynamic> json) => ListViewConfig(
    scrollDirection: json['scrollDirection'] as String? ?? 'vertical',
    reverse: json['reverse'] as bool? ?? false,
    padding: (json['padding'] as num?)?.toDouble() ?? 0,
    shrinkWrap: json['shrinkWrap'] as bool? ?? false,
  );

  factory ListViewConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! ListViewConfig) {
      throw const FormatException('Expected ListView code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'scrollDirection': scrollDirection,
    'reverse': reverse,
    'padding': padding,
    'shrinkWrap': shrinkWrap,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'ListView(scrollDirection: Axis.$scrollDirection, reverse: $reverse, '
    'padding: EdgeInsets.all($padding), shrinkWrap: $shrinkWrap, '
    'children: [${children.join(', ')}])',
  );
}
