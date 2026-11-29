import 'dart:convert';
import 'dart:math';

import 'widget_config.dart';

class WidgetModel {
  WidgetModel({
    String? id,
    required this.name,
    required this.config,
    this.parentWidgetId,
    List<String> childWidgetIds = const [],
    this.order = 0,
    this.isLocked = false,
    this.isVisible = true,
    this.isCouldMoveUp = false,
    this.isCouldMoveDown = false,
  }) : id = id ?? createModelId(),
       childWidgetIds = List.unmodifiable(childWidgetIds);

  final String id;
  final String name;
  final WidgetConfig config;
  final String? parentWidgetId;
  final List<String> childWidgetIds;
  final int order;
  final bool isLocked;
  final bool isVisible;
  final bool isCouldMoveUp;
  final bool isCouldMoveDown;

  WidgetKind get kind => config.kind;
  bool get supportsChildren =>
      kind == WidgetKind.row ||
      kind == WidgetKind.column ||
      kind == WidgetKind.listView ||
      kind == WidgetKind.sizedBox ||
      kind == WidgetKind.center ||
      kind == WidgetKind.container ||
      kind == WidgetKind.align ||
      kind == WidgetKind.gridViewCount ||
      kind == WidgetKind.scrollView;

  factory WidgetModel.create(
    WidgetKind kind, {
    String? id,
    String? name,
    WidgetConfig? config,
    String? parentWidgetId,
    List<String> childWidgetIds = const [],
    int order = 0,
  }) {
    final defaultConfig = switch (kind) {
      WidgetKind.row => const RowConfig(),
      WidgetKind.column => const ColumnConfig(),
      WidgetKind.image => const ImageConfig(),
      WidgetKind.textButton => const TextButtonConfig(),
      WidgetKind.text => const TextConfig(),
      WidgetKind.editableText => const EditableTextConfig(),
      WidgetKind.listView => const ListViewConfig(),
      WidgetKind.sizedBox => const SizedBoxConfig(),
      WidgetKind.center => const CenterConfig(),
      WidgetKind.container => const ContainerConfig(),
      WidgetKind.align => const AlignConfig(),
      WidgetKind.icon => const IconConfig(),
      WidgetKind.gridViewCount => const GridViewCountConfig(),
      WidgetKind.spacer => const SpacerConfig(),
      WidgetKind.scrollView => const ScrollViewConfig(),
    };
    return WidgetModel(
      id: id,
      name: name ?? _defaultName(kind),
      config: config ?? defaultConfig,
      parentWidgetId: parentWidgetId,
      childWidgetIds: childWidgetIds,
      order: order,
    );
  }

  factory WidgetModel.fromJson(Map<String, dynamic> json) {
    final configJson = json['config'];
    if (configJson is! Map<String, dynamic>) {
      throw const FormatException('Widget config must be an object');
    }
    return WidgetModel(
      id: json['id'] as String,
      name: json['name'] as String,
      config: WidgetConfig.fromJson(configJson),
      parentWidgetId: json['parentWidgetId'] as String?,
      childWidgetIds: (json['childWidgetIds'] as List<dynamic>? ?? const [])
          .cast<String>(),
      order: json['order'] as int? ?? 0,
      isLocked: json['isLocked'] as bool? ?? false,
      isVisible: json['isVisible'] as bool? ?? true,
      isCouldMoveUp: json['isCouldMoveUp'] as bool? ?? false,
      isCouldMoveDown: json['isCouldMoveDown'] as bool? ?? false,
    );
  }

  factory WidgetModel.fromCode(String code) {
    final json = _decodeWidgetMetadata(code);
    return WidgetModel.fromJson(json);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'config': config.toJson(),
    'parentWidgetId': parentWidgetId,
    'childWidgetIds': childWidgetIds,
    'order': order,
    'isLocked': isLocked,
    'isVisible': isVisible,
    'isCouldMoveUp': isCouldMoveUp,
    'isCouldMoveDown': isCouldMoveDown,
  };

  String toCode({
    required List<String> childCodes,
    Map<String, String> screenRoutes = const {},
  }) {
    final expression = config.toCode(
      children: childCodes,
      screenRoutes: screenRoutes,
    );
    final encoded = _encodeWidgetMetadata(toJson());
    return '$expression /*GUS_WIDGET:$encoded*/';
  }

  WidgetModel copyWith({
    String? id,
    String? name,
    WidgetConfig? config,
    Object? parentWidgetId = _unset,
    List<String>? childWidgetIds,
    int? order,
    bool? isLocked,
    bool? isVisible,
    bool? isCouldMoveUp,
    bool? isCouldMoveDown,
  }) {
    return WidgetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      config: config ?? this.config,
      parentWidgetId: identical(parentWidgetId, _unset)
          ? this.parentWidgetId
          : parentWidgetId as String?,
      childWidgetIds: childWidgetIds ?? this.childWidgetIds,
      order: order ?? this.order,
      isLocked: isLocked ?? this.isLocked,
      isVisible: isVisible ?? this.isVisible,
      isCouldMoveUp: isCouldMoveUp ?? this.isCouldMoveUp,
      isCouldMoveDown: isCouldMoveDown ?? this.isCouldMoveDown,
    );
  }

  static const _unset = Object();
}

typedef WidgetNode = WidgetModel;

class WidgetTree {
  WidgetTree({
    required List<WidgetNode> nodes,
    Map<String, dynamic> configs = const {},
  }) : nodes = List.unmodifiable(nodes),
       configs = Map.unmodifiable(configs) {
    _validate();
  }

  final List<WidgetNode> nodes;
  final Map<String, dynamic> configs;

  List<WidgetNode> get rootNodes => _childrenOf(null);

  WidgetNode? nodeById(String id) {
    for (final node in nodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  List<WidgetNode> childrenOf(String parentId) => _childrenOf(parentId);

  List<WidgetNode> _childrenOf(String? parentId) {
    final children = nodes
        .where((node) => node.parentWidgetId == parentId)
        .toList();
    children.sort((a, b) => a.order.compareTo(b.order));
    return children;
  }

  Map<String, dynamic> toJson() => {
    'nodes': nodes.map((node) => node.toJson()).toList(),
    'configs': configs,
  };

  factory WidgetTree.fromJson(Map<String, dynamic> json) {
    final rawNodes = json['nodes'];
    if (rawNodes is! List) {
      throw const FormatException('Widget tree nodes must be a list');
    }
    return WidgetTree(
      nodes: rawNodes
          .map(
            (node) =>
                WidgetModel.fromJson(Map<String, dynamic>.from(node as Map)),
          )
          .toList(),
      configs: Map<String, dynamic>.from(json['configs'] as Map? ?? const {}),
    );
  }

  void _validate() {
    final byId = <String, WidgetNode>{};
    for (final node in nodes) {
      if (byId.containsKey(node.id)) {
        throw FormatException('Duplicate widget ID: ${node.id}');
      }
      byId[node.id] = node;
    }
    for (final node in nodes) {
      if (node.parentWidgetId != null &&
          !byId.containsKey(node.parentWidgetId)) {
        throw FormatException(
          'Widget ${node.id} references a missing parent ${node.parentWidgetId}',
        );
      }
      if (node.order < 0) {
        throw FormatException('Widget ${node.id} has a negative order');
      }
      if (node.parentWidgetId != null &&
          !byId[node.parentWidgetId]!.childWidgetIds.contains(node.id)) {
        throw FormatException('Parent is missing child ${node.id}');
      }
      if (node.childWidgetIds.toSet().length != node.childWidgetIds.length) {
        throw FormatException('Widget ${node.id} has duplicate children');
      }
      if (node.childWidgetIds.isNotEmpty && !node.supportsChildren) {
        throw FormatException('${node.name} cannot contain child widgets');
      }
      for (final childId in node.childWidgetIds) {
        final child = byId[childId];
        if (child == null || child.parentWidgetId != node.id) {
          throw FormatException(
            'Invalid child reference $childId on ${node.id}',
          );
        }
      }
    }
    for (final node in nodes) {
      final visited = <String>{};
      WidgetNode? current = node;
      while (current?.parentWidgetId != null) {
        if (!visited.add(current!.id)) {
          throw FormatException('Cycle found in widget tree at ${node.id}');
        }
        current = byId[current.parentWidgetId];
      }
    }
  }

  static WidgetTree starter() {
    final column = WidgetModel.create(
      WidgetKind.column,
      name: 'Column',
      order: 0,
    );
    final image = WidgetModel.create(
      WidgetKind.image,
      name: 'Food Illustration',
      parentWidgetId: column.id,
      order: 0,
    );
    final text = WidgetModel.create(
      WidgetKind.text,
      name: 'Heading',
      config: const TextConfig(
        data: 'We Have Special Food',
        fontSize: 23,
        color: 'FFFFFFFF',
      ),
      parentWidgetId: column.id,
      order: 1,
    );
    final button = WidgetModel.create(
      WidgetKind.textButton,
      name: 'Next Button',
      parentWidgetId: column.id,
      order: 2,
    );
    final row = WidgetModel.create(
      WidgetKind.row,
      name: 'Button Row',
      parentWidgetId: column.id,
      childWidgetIds: [button.id],
      order: 2,
    );
    final root = column.copyWith(childWidgetIds: [image.id, text.id, row.id]);
    final nestedButton = button.copyWith(parentWidgetId: row.id, order: 0);
    return WidgetTree(
      nodes: [root, image, text, row, nestedButton],
      configs: const {'backgroundColor': 'FF3D59E8'},
    );
  }

  String toCode({
    required String rootWidgetId,
    Map<String, String> screenRoutes = const {},
  }) {
    final root = nodeById(rootWidgetId);
    if (root == null) {
      throw StateError('Unknown root widget $rootWidgetId');
    }
    final expression = _nodeCode(root, screenRoutes);
    return '$expression /*GUS_TREE:${_encodeWidgetMetadata(toJson())}*/';
  }

  factory WidgetTree.fromCode(String code) {
    final matches = RegExp(r'/\*GUS_TREE:([A-Za-z0-9_-]+)\*/')
        .allMatches(code)
        .toList();
    if (matches.isEmpty) {
      throw const FormatException('Missing widget tree metadata');
    }
    final encoded = matches.last.group(1)!;
    final padding = '=' * ((4 - encoded.length % 4) % 4);
    final json = jsonDecode(utf8.decode(base64Url.decode('$encoded$padding')));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Invalid widget tree metadata');
    }
    return WidgetTree.fromJson(json);
  }

  String _nodeCode(WidgetNode node, Map<String, String> screenRoutes) {
    final childCodes = childrenOf(node.id)
        .where((child) => child.isVisible)
        .map((child) => _nodeCode(child, screenRoutes))
        .toList();
    return node.toCode(childCodes: childCodes, screenRoutes: screenRoutes);
  }
}

String createModelId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

String _defaultName(WidgetKind kind) => switch (kind) {
  WidgetKind.row => 'Row',
  WidgetKind.column => 'Column',
  WidgetKind.image => 'Image',
  WidgetKind.textButton => 'Text Button',
  WidgetKind.text => 'Text',
  WidgetKind.editableText => 'Editable Text',
  WidgetKind.listView => 'ListView',
  WidgetKind.sizedBox => 'SizedBox',
  WidgetKind.center => 'Center',
  WidgetKind.container => 'Container',
  WidgetKind.align => 'Align',
  WidgetKind.icon => 'Icon',
  WidgetKind.gridViewCount => 'GridView.count',
  WidgetKind.spacer => 'Spacer',
  WidgetKind.scrollView => 'ScrollView',
};

String _encodeWidgetMetadata(Map<String, dynamic> json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

Map<String, dynamic> _decodeWidgetMetadata(String code) {
  final matches = RegExp(r'/\*GUS_WIDGET:([A-Za-z0-9_-]+)\*/')
      .allMatches(code)
      .toList();
  if (matches.isEmpty) throw const FormatException('Missing widget metadata');
  final encoded = matches.last.group(1)!;
  final padding = '=' * ((4 - encoded.length % 4) % 4);
  final decoded = jsonDecode(utf8.decode(base64Url.decode('$encoded$padding')));
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Invalid widget metadata');
  }
  return decoded;
}
