part of 'widget_config.dart';

class SpacerConfig extends WidgetConfig {
  const SpacerConfig({this.flex = 1});

  final int flex;

  @override
  WidgetKind get kind => WidgetKind.spacer;

  factory SpacerConfig.fromJson(Map<String, dynamic> json) =>
      SpacerConfig(flex: json['flex'] as int? ?? 1);

  @override
  Map<String, dynamic> toJson() => {'kind': kind.name, 'flex': flex};
}
