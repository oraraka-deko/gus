part of 'widget_config.dart';

class SizedBoxConfig extends WidgetConfig {
  const SizedBoxConfig({this.width = 200, this.height = 300});

  final double? width;
  final double? height;

  @override
  WidgetKind get kind => WidgetKind.sizedBox;

  factory SizedBoxConfig.fromJson(Map<String, dynamic> json) => SizedBoxConfig(
    width: json.containsKey('width')
        ? (json['width'] as num?)?.toDouble()
        : 200,
    height: json.containsKey('height')
        ? (json['height'] as num?)?.toDouble()
        : 300,
  );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'width': width,
    'height': height,
  };
}
