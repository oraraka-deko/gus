part of 'widget_config.dart';

class GridViewCountConfig extends WidgetConfig {
  const GridViewCountConfig({
    this.scrollDirection = 'vertical',
    this.reverse = false,
    this.controller,
    this.primary,
    this.physics,
    this.shrinkWrap = false,
    this.padding,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 0,
    this.crossAxisSpacing = 0,
    this.childAspectRatio = 1,
    this.mainAxisExtent,
    this.addAutomaticKeepAlives = true,
    this.addRepaintBoundaries = true,
    this.addSemanticIndexes = true,
    this.cacheExtent,
    this.scrollCacheExtentType,
    this.scrollCacheExtentValue,
    this.semanticChildCount,
    this.dragStartBehavior = 'start',
    this.keyboardDismissBehavior,
    this.restorationId,
    this.clipBehavior = 'hardEdge',
    this.hitTestBehavior = 'opaque',
  });

  final String scrollDirection;
  final bool reverse;
  final String? controller;
  final bool? primary;
  final String? physics;
  final bool shrinkWrap;
  final Map<String, double>? padding;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final double? mainAxisExtent;
  final bool addAutomaticKeepAlives;
  final bool addRepaintBoundaries;
  final bool addSemanticIndexes;
  final double? cacheExtent;
  final String? scrollCacheExtentType;
  final double? scrollCacheExtentValue;
  final int? semanticChildCount;
  final String dragStartBehavior;
  final String? keyboardDismissBehavior;
  final String? restorationId;
  final String clipBehavior;
  final String hitTestBehavior;

  @override
  WidgetKind get kind => WidgetKind.gridViewCount;

  factory GridViewCountConfig.fromJson(Map<String, dynamic> json) =>
      GridViewCountConfig(
        scrollDirection: json['scrollDirection'] as String? ?? 'vertical',
        reverse: json['reverse'] as bool? ?? false,
        controller: json['controller'] as String?,
        primary: json['primary'] as bool?,
        physics: json['physics'] as String?,
        shrinkWrap: json['shrinkWrap'] as bool? ?? false,
        padding: json['padding'] == null
            ? null
            : Map<String, double>.from(
                (json['padding'] as Map).map(
                  (key, value) =>
                      MapEntry(key as String, (value as num).toDouble()),
                ),
              ),
        crossAxisCount: json['crossAxisCount'] as int? ?? 2,
        mainAxisSpacing: (json['mainAxisSpacing'] as num?)?.toDouble() ?? 0,
        crossAxisSpacing: (json['crossAxisSpacing'] as num?)?.toDouble() ?? 0,
        childAspectRatio: (json['childAspectRatio'] as num?)?.toDouble() ?? 1,
        mainAxisExtent: (json['mainAxisExtent'] as num?)?.toDouble(),
        addAutomaticKeepAlives: json['addAutomaticKeepAlives'] as bool? ?? true,
        addRepaintBoundaries: json['addRepaintBoundaries'] as bool? ?? true,
        addSemanticIndexes: json['addSemanticIndexes'] as bool? ?? true,
        cacheExtent: (json['cacheExtent'] as num?)?.toDouble(),
        scrollCacheExtentType: json['scrollCacheExtentType'] as String?,
        scrollCacheExtentValue: (json['scrollCacheExtentValue'] as num?)
            ?.toDouble(),
        semanticChildCount: json['semanticChildCount'] as int?,
        dragStartBehavior: json['dragStartBehavior'] as String? ?? 'start',
        keyboardDismissBehavior: json['keyboardDismissBehavior'] as String?,
        restorationId: json['restorationId'] as String?,
        clipBehavior: json['clipBehavior'] as String? ?? 'hardEdge',
        hitTestBehavior: json['hitTestBehavior'] as String? ?? 'opaque',
      );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'scrollDirection': scrollDirection,
    'reverse': reverse,
    'controller': controller,
    'primary': primary,
    'physics': physics,
    'shrinkWrap': shrinkWrap,
    'padding': padding,
    'crossAxisCount': crossAxisCount,
    'mainAxisSpacing': mainAxisSpacing,
    'crossAxisSpacing': crossAxisSpacing,
    'childAspectRatio': childAspectRatio,
    'mainAxisExtent': mainAxisExtent,
    'addAutomaticKeepAlives': addAutomaticKeepAlives,
    'addRepaintBoundaries': addRepaintBoundaries,
    'addSemanticIndexes': addSemanticIndexes,
    'cacheExtent': cacheExtent,
    'scrollCacheExtentType': scrollCacheExtentType,
    'scrollCacheExtentValue': scrollCacheExtentValue,
    'semanticChildCount': semanticChildCount,
    'dragStartBehavior': dragStartBehavior,
    'keyboardDismissBehavior': keyboardDismissBehavior,
    'restorationId': restorationId,
    'clipBehavior': clipBehavior,
    'hitTestBehavior': hitTestBehavior,
  };
}
