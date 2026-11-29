part of 'widget_config.dart';

class ContainerConfig extends WidgetConfig {
  const ContainerConfig({
    this.constraintsType = 'expand',
    this.constraintsHeightExpression =
        'Theme.of(context).textTheme.headlineMedium!.fontSize! * 1.1 + 200.0',
    this.minWidth,
    this.maxWidth,
    this.minHeight,
    this.maxHeight,
    this.padding = 8,
    this.color = 'FF1E88E5',
    this.alignment = 'center',
    this.transformRotationZ = 0.1,
    this.transformAlignment,
  });

  final String constraintsType;
  final String? constraintsHeightExpression;
  final double? minWidth;
  final double? maxWidth;
  final double? minHeight;
  final double? maxHeight;
  final double padding;
  final String color;
  final String alignment;
  final double transformRotationZ;
  final String? transformAlignment;

  @override
  WidgetKind get kind => WidgetKind.container;

  factory ContainerConfig.fromJson(
    Map<String, dynamic> json,
  ) => ContainerConfig(
    constraintsType: json['constraintsType'] as String? ?? 'expand',
    constraintsHeightExpression: json.containsKey('constraintsHeightExpression')
        ? json['constraintsHeightExpression'] as String?
        : 'Theme.of(context).textTheme.headlineMedium!.fontSize! * 1.1 + 200.0',
    minWidth: (json['minWidth'] as num?)?.toDouble(),
    maxWidth: (json['maxWidth'] as num?)?.toDouble(),
    minHeight: (json['minHeight'] as num?)?.toDouble(),
    maxHeight: (json['maxHeight'] as num?)?.toDouble(),
    padding: (json['padding'] as num?)?.toDouble() ?? 8,
    color: json['color'] as String? ?? 'FF1E88E5',
    alignment: json['alignment'] as String? ?? 'center',
    transformRotationZ: (json['transformRotationZ'] as num?)?.toDouble() ?? 0.1,
    transformAlignment: json['transformAlignment'] as String?,
  );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'constraintsType': constraintsType,
    'constraintsHeightExpression': constraintsHeightExpression,
    'minWidth': minWidth,
    'maxWidth': maxWidth,
    'minHeight': minHeight,
    'maxHeight': maxHeight,
    'padding': padding,
    'color': color,
    'alignment': alignment,
    'transformRotationZ': transformRotationZ,
    'transformAlignment': transformAlignment,
  };
}
