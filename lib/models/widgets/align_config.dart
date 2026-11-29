part of 'widget_config.dart';

class AlignConfig extends WidgetConfig {
  const AlignConfig({
    this.alignmentType = 'alignment',
    this.alignmentX = 0.2,
    this.alignmentY = 0.6,
    this.namedAlignment = 'topRight',
    this.widthFactor,
    this.heightFactor,
  });

  final String alignmentType;
  final double alignmentX;
  final double alignmentY;
  final String namedAlignment;
  final double? widthFactor;
  final double? heightFactor;

  @override
  WidgetKind get kind => WidgetKind.align;

  factory AlignConfig.fromJson(Map<String, dynamic> json) => AlignConfig(
    alignmentType: json['alignmentType'] as String? ?? 'alignment',
    alignmentX: (json['alignmentX'] as num?)?.toDouble() ?? 0.2,
    alignmentY: (json['alignmentY'] as num?)?.toDouble() ?? 0.6,
    namedAlignment: json['namedAlignment'] as String? ?? 'topRight',
    widthFactor: (json['widthFactor'] as num?)?.toDouble(),
    heightFactor: (json['heightFactor'] as num?)?.toDouble(),
  );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'alignmentType': alignmentType,
    'alignmentX': alignmentX,
    'alignmentY': alignmentY,
    'namedAlignment': namedAlignment,
    'widthFactor': widthFactor,
    'heightFactor': heightFactor,
  };
}
