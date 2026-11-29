part of 'widget_config.dart';

class ScrollViewConfig extends WidgetConfig {
  const ScrollViewConfig({
    this.scrollDirection = 'vertical',
    this.reverse = false,
    this.controller,
    this.primary,
    this.physics,
    this.scrollBehavior,
    this.shrinkWrap = false,
    this.center,
    this.anchor = 0,
    this.cacheExtent,
    this.scrollCacheExtentType,
    this.scrollCacheExtentValue,
    this.semanticChildCount,
    this.paintOrder = 'firstIsTop',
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
  final String? scrollBehavior;
  final bool shrinkWrap;
  final String? center;
  final double anchor;
  final double? cacheExtent;
  final String? scrollCacheExtentType;
  final double? scrollCacheExtentValue;
  final int? semanticChildCount;
  final String paintOrder;
  final String dragStartBehavior;
  final String? keyboardDismissBehavior;
  final String? restorationId;
  final String clipBehavior;
  final String hitTestBehavior;

  @override
  WidgetKind get kind => WidgetKind.scrollView;

  factory ScrollViewConfig.fromJson(Map<String, dynamic> json) =>
      ScrollViewConfig(
        scrollDirection: json['scrollDirection'] as String? ?? 'vertical',
        reverse: json['reverse'] as bool? ?? false,
        controller: json['controller'] as String?,
        primary: json['primary'] as bool?,
        physics: json['physics'] as String?,
        scrollBehavior: json['scrollBehavior'] as String?,
        shrinkWrap: json['shrinkWrap'] as bool? ?? false,
        center: json['center'] as String?,
        anchor: (json['anchor'] as num?)?.toDouble() ?? 0,
        cacheExtent: (json['cacheExtent'] as num?)?.toDouble(),
        scrollCacheExtentType: json['scrollCacheExtentType'] as String?,
        scrollCacheExtentValue: (json['scrollCacheExtentValue'] as num?)
            ?.toDouble(),
        semanticChildCount: json['semanticChildCount'] as int?,
        paintOrder: json['paintOrder'] as String? ?? 'firstIsTop',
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
    'scrollBehavior': scrollBehavior,
    'shrinkWrap': shrinkWrap,
    'center': center,
    'anchor': anchor,
    'cacheExtent': cacheExtent,
    'scrollCacheExtentType': scrollCacheExtentType,
    'scrollCacheExtentValue': scrollCacheExtentValue,
    'semanticChildCount': semanticChildCount,
    'paintOrder': paintOrder,
    'dragStartBehavior': dragStartBehavior,
    'keyboardDismissBehavior': keyboardDismissBehavior,
    'restorationId': restorationId,
    'clipBehavior': clipBehavior,
    'hitTestBehavior': hitTestBehavior,
  };
}
