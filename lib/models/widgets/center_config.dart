part of 'widget_config.dart';

class CenterConfig extends WidgetConfig {
  const CenterConfig();

  @override
  WidgetKind get kind => WidgetKind.center;

  factory CenterConfig.fromJson(Map<String, dynamic> json) =>
      const CenterConfig();

  @override
  Map<String, dynamic> toJson() => {'kind': kind.name};
}
