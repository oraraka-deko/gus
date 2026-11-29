import 'dart:convert';

import 'widgets/widget_model.dart';

class ScreenModel {
  ScreenModel({
    String? id,
    required this.name,
    required this.routeName,
    required this.widgetTree,
    this.order = 0,
    this.isInitial = false,
    Map<String, dynamic> configs = const {},
  }) : id = id ?? createModelId(),
       configs = Map.unmodifiable(configs);

  final String id;
  final String name;
  final String routeName;
  final WidgetTree widgetTree;
  final int order;
  final bool isInitial;
  final Map<String, dynamic> configs;

  factory ScreenModel.fromJson(Map<String, dynamic> json) {
    final tree = json['widgetTree'];
    if (tree is! Map<String, dynamic>) {
      throw const FormatException('Screen widgetTree must be an object');
    }
    return ScreenModel(
      id: json['id'] as String,
      name: json['name'] as String,
      routeName: json['routeName'] as String,
      widgetTree: WidgetTree.fromJson(tree),
      order: json['order'] as int? ?? 0,
      isInitial: json['isInitial'] as bool? ?? false,
      configs: Map<String, dynamic>.from(json['configs'] as Map? ?? const {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'routeName': routeName,
    'widgetTree': widgetTree.toJson(),
    'order': order,
    'isInitial': isInitial,
    'configs': configs,
  };

  ScreenModel copyWith({
    String? name,
    String? routeName,
    WidgetTree? widgetTree,
    int? order,
    bool? isInitial,
    Map<String, dynamic>? configs,
  }) {
    return ScreenModel(
      id: id,
      name: name ?? this.name,
      routeName: routeName ?? this.routeName,
      widgetTree: widgetTree ?? this.widgetTree,
      order: order ?? this.order,
      isInitial: isInitial ?? this.isInitial,
      configs: configs ?? this.configs,
    );
  }

  ScreenModel duplicate({String? name, int? order}) {
    final duplicateName = name ?? '${this.name} copy';
    final newWidgetIds = {
      for (final node in widgetTree.nodes) node.id: createModelId(),
    };
    final duplicatedNodes = widgetTree.nodes.map((node) {
      return node.copyWith(
        parentWidgetId: node.parentWidgetId == null
            ? null
            : newWidgetIds[node.parentWidgetId],
        childWidgetIds: node.childWidgetIds
            .map((id) => newWidgetIds[id]!)
            .toList(),
        order: node.order,
        isCouldMoveUp: node.isCouldMoveUp,
        isCouldMoveDown: node.isCouldMoveDown,
      );
    }).toList();
    return ScreenModel(
      name: duplicateName,
      routeName: '/${_slug(duplicateName)}',
      widgetTree: WidgetTree(
        nodes: [
          for (var index = 0; index < duplicatedNodes.length; index++)
            duplicatedNodes[index].copyWith(
              id: newWidgetIds[widgetTree.nodes[index].id],
            ),
        ],
        configs: widgetTree.configs,
      ),
      order: order ?? this.order + 1,
      isInitial: false,
      configs: configs,
    );
  }

  static String _slug(String value) => value
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '')
      .toLowerCase();

  String toCode({Map<String, String> screenRoutes = const {}}) {
    final root = widgetTree.rootNodes.firstOrNull;
    if (root == null) throw StateError('A screen must contain a root widget');
    final background =
        widgetTree.configs['backgroundColor'] as String? ?? 'FF3D59E8';
    final code =
        'Scaffold(backgroundColor: Color(0x$background), '
        'body: ${widgetTree.toCode(rootWidgetId: root.id, screenRoutes: screenRoutes)})';
    return '$code /*GUS_SCREEN:${_encodeMetadata(toJson())}*/';
  }

  factory ScreenModel.fromCode(String code) {
    final json = _decodeMetadata(code, 'GUS_SCREEN');
    return ScreenModel.fromJson(json);
  }
}

class AppModel {
  AppModel({
    String? id,
    required this.name,
    required this.packageName,
    required List<ScreenModel> screens,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Map<String, dynamic> configs = const {},
  }) : id = id ?? createModelId(),
       screens = List.unmodifiable(screens),
       createdAt = createdAt ?? DateTime.now().toUtc(),
       modifiedAt = modifiedAt ?? DateTime.now().toUtc(),
       configs = Map.unmodifiable(configs) {
    if (screens.isEmpty) throw ArgumentError('An app must have a screen');
    if (screens.map((screen) => screen.id).toSet().length != screens.length) {
      throw ArgumentError('Screen IDs must be unique within an app');
    }
    if (screens.map((screen) => screen.routeName).toSet().length !=
        screens.length) {
      throw ArgumentError('Screen routes must be unique within an app');
    }
    if (screens.where((screen) => screen.isInitial).length > 1) {
      throw ArgumentError('An app can only have one initial screen');
    }
  }

  final String id;
  final String name;
  final String packageName;
  final List<ScreenModel> screens;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final Map<String, dynamic> configs;

  ScreenModel get initialScreen =>
      screens.where((screen) => screen.isInitial).firstOrNull ?? screens.first;

  ScreenModel? screenById(String id) {
    for (final screen in screens) {
      if (screen.id == id) return screen;
    }
    return null;
  }

  factory AppModel.fromJson(Map<String, dynamic> json) {
    final rawScreens = json['screens'];
    if (rawScreens is! List) {
      throw const FormatException('App screens must be a list');
    }
    return AppModel(
      id: json['id'] as String,
      name: json['name'] as String,
      packageName: json['packageName'] as String,
      screens: rawScreens
          .map(
            (screen) =>
                ScreenModel.fromJson(Map<String, dynamic>.from(screen as Map)),
          )
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      modifiedAt: DateTime.parse(json['modifiedAt'] as String),
      configs: Map<String, dynamic>.from(json['configs'] as Map? ?? const {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'packageName': packageName,
    'screens': screens.map((screen) => screen.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'modifiedAt': modifiedAt.toIso8601String(),
    'configs': configs,
  };

  AppModel copyWith({
    String? name,
    String? packageName,
    List<ScreenModel>? screens,
    Map<String, dynamic>? configs,
    DateTime? modifiedAt,
  }) {
    return AppModel(
      id: id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      screens: screens ?? this.screens,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? DateTime.now().toUtc(),
      configs: configs ?? this.configs,
    );
  }

  AppModel duplicate({String? name}) {
    return AppModel(
      name: name ?? '${this.name} copy',
      packageName: '${packageName}_copy',
      screens: [
        for (var index = 0; index < screens.length; index++)
          screens[index].duplicate(order: index),
      ],
      configs: configs,
    );
  }

  static AppModel starter() {
    final first = ScreenModel(
      name: '1stSplash',
      routeName: '/1stSplash',
      widgetTree: WidgetTree.starter(),
      order: 0,
      isInitial: true,
    );
    final second = first.duplicate(name: '2ndSplash', order: 1);
    final third = first.duplicate(name: 'Welcome', order: 2);
    return AppModel(
      name: 'My App',
      packageName: 'my_app',
      screens: [first, second, third],
    );
  }
}

class AppsModel {
  AppsModel({required List<AppModel> apps, String? activeAppId})
    : apps = List.unmodifiable(apps),
      activeAppId = activeAppId ?? apps.firstOrNull?.id {
    if (apps.isEmpty) {
      throw ArgumentError('At least one app project is required');
    }
    if (!apps.any((app) => app.id == this.activeAppId)) {
      throw ArgumentError('The active app must exist in the app collection');
    }
  }

  final List<AppModel> apps;
  final String? activeAppId;

  AppModel get activeApp => apps.firstWhere((app) => app.id == activeAppId);

  factory AppsModel.fromJson(Map<String, dynamic> json) {
    final rawApps = json['apps'];
    if (rawApps is! List) {
      throw const FormatException('Apps collection must be a list');
    }
    return AppsModel(
      apps: rawApps
          .map(
            (app) => AppModel.fromJson(Map<String, dynamic>.from(app as Map)),
          )
          .toList(),
      activeAppId: json['activeAppId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'apps': apps.map((app) => app.toJson()).toList(),
    'activeAppId': activeAppId,
  };

  String encode() => jsonEncode(toJson());

  static AppsModel decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Project data must be a JSON object');
    }
    return AppsModel.fromJson(decoded);
  }

  static AppsModel starter() {
    final app = AppModel.starter();
    return AppsModel(apps: [app], activeAppId: app.id);
  }
}

String _encodeMetadata(Map<String, dynamic> json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

Map<String, dynamic> _decodeMetadata(String source, String tag) {
  final matches = RegExp('/\\*$tag:([A-Za-z0-9_-]+)\\*/')
      .allMatches(source)
      .toList();
  if (matches.isEmpty) {
    throw FormatException('Missing $tag metadata');
  }
  final encoded = matches.last.group(1)!;
  final padding = '=' * ((4 - encoded.length % 4) % 4);
  final decoded = jsonDecode(utf8.decode(base64Url.decode('$encoded$padding')));
  if (decoded is! Map<String, dynamic>) {
    throw FormatException('Invalid $tag metadata');
  }
  return decoded;
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) return null;
    return first;
  }
}
