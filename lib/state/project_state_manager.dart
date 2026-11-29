import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/project_models.dart';
import '../models/widgets/widget_config.dart';
import '../models/widgets/widget_model.dart';
import 'project_storage.dart';

class ProjectStateManager extends ChangeNotifier {
  ProjectStateManager({required this._storage});

  final ProjectStorage _storage;
  AppsModel? _projects;
  String? _selectedScreenId;
  String? _selectedWidgetId;
  String? _persistenceError;
  Timer? _saveTimer;

  AppsModel get projects {
    final value = _projects;
    if (value == null) {
      throw StateError('ProjectStateManager.load was not called');
    }
    return value;
  }

  AppModel get activeApp => projects.activeApp;
  List<ScreenModel> get screens {
    final values = activeApp.screens.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return List.unmodifiable(values);
  }

  String? get selectedScreenId => _selectedScreenId;
  String? get selectedWidgetId => _selectedWidgetId;
  String? get persistenceError => _persistenceError;
  Map<String, dynamic> get allScreenConfigurations => {
    for (final screen in screens)
      screen.id: {'screen': screen.configs, 'tree': screen.widgetTree.toJson()},
  };

  ScreenModel get selectedScreen {
    final id = _selectedScreenId;
    return id == null
        ? activeApp.initialScreen
        : activeApp.screenById(id) ?? activeApp.initialScreen;
  }

  WidgetModel? get selectedWidget => _selectedWidgetId == null
      ? null
      : selectedScreen.widgetTree.nodeById(_selectedWidgetId!);

  Future<void> load() async {
    final storedProjects = await _storage.read();
    final loaded = storedProjects ?? AppsModel.starter();
    _projects = AppsModel(
      apps: [
        for (final app in loaded.apps)
          app.copyWith(
            screens: [
              for (final screen in app.screens)
                screen.copyWith(
                  widgetTree: WidgetTree(
                    nodes: _withMoveStatus(screen.widgetTree.nodes),
                    configs: screen.widgetTree.configs,
                  ),
                ),
            ],
          ),
      ],
      activeAppId: loaded.activeAppId,
    );
    _selectedScreenId = activeApp.initialScreen.id;
    _selectedWidgetId =
        activeApp.initialScreen.widgetTree.rootNodes.firstOrNull?.id;
    if (storedProjects == null) await _storage.write(projects);
    notifyListeners();
  }

  Future<void> save() async {
    await _storage.write(projects);
    _persistenceError = null;
    notifyListeners();
  }

  void selectScreen(String id) {
    final screen = activeApp.screenById(id);
    if (screen == null) throw ArgumentError.value(id, 'id', 'Unknown screen');
    _selectedScreenId = id;
    _selectedWidgetId = screen.widgetTree.rootNodes.firstOrNull?.id;
    notifyListeners();
  }

  void selectWidget(String? id) {
    if (id != null && selectedScreen.widgetTree.nodeById(id) == null) {
      throw ArgumentError.value(id, 'id', 'Unknown widget');
    }
    _selectedWidgetId = id;
    notifyListeners();
  }

  WidgetModel addWidget(
    WidgetKind kind, {
    String? parentWidgetId,
    int? index,
    String? name,
  }) {
    final tree = selectedScreen.widgetTree;
    final targetId = parentWidgetId ?? _defaultParent(tree);
    final parent = tree.nodeById(targetId);
    if (parent == null || !parent.supportsChildren) {
      throw StateError('Widgets can only be added to Row, Column, or ListView');
    }
    if (_isEffectivelyLocked(tree, parent.id)) {
      throw StateError('Cannot add a child inside a locked widget');
    }
    final siblings = tree.childrenOf(targetId).toList();
    final insertionIndex = (index ?? siblings.length).clamp(0, siblings.length);
    final created = WidgetModel.create(kind, name: name);
    siblings.insert(insertionIndex, created);
    final orderedSiblings = [
      for (var order = 0; order < siblings.length; order++)
        siblings[order].copyWith(parentWidgetId: targetId, order: order),
    ];
    final updatedParent = parent.copyWith(
      childWidgetIds: orderedSiblings.map((node) => node.id).toList(),
    );
    final existingIds = orderedSiblings.map((node) => node.id).toSet();
    final nodes = [
      for (final node in tree.nodes)
        if (node.id == parent.id)
          updatedParent
        else if (!existingIds.contains(node.id))
          node,
      ...orderedSiblings,
    ];
    _updateTree(tree, _withMoveStatus(nodes));
    _selectedWidgetId = created.id;
    _changed();
    return selectedScreen.widgetTree.nodeById(created.id)!;
  }

  void updateWidget(
    String id, {
    String? name,
    WidgetConfig? config,
    bool? isVisible,
    bool? isLocked,
  }) {
    final tree = selectedScreen.widgetTree;
    final node = tree.nodeById(id);
    if (node == null) throw ArgumentError.value(id, 'id', 'Unknown widget');
    final cleanName = name?.trim();
    if (cleanName != null && cleanName.isEmpty) {
      throw ArgumentError('Widget name cannot be empty');
    }
    _updateTree(
      tree,
      _withMoveStatus([
        for (final current in tree.nodes)
          if (current.id == id)
            current.copyWith(
              name: cleanName,
              config: config,
              isVisible: isVisible,
              isLocked: isLocked,
            )
          else
            current,
      ]),
    );
    _changed();
  }

  void saveScreenConfiguration(String screenId, String key, dynamic value) {
    final screen = activeApp.screenById(screenId);
    if (screen == null) throw ArgumentError.value(screenId, 'screenId');
    _updateScreen(screen.copyWith(configs: {...screen.configs, key: value}));
    _changed();
  }

  void saveTreeConfiguration(String screenId, String key, dynamic value) {
    final screen = activeApp.screenById(screenId);
    if (screen == null) throw ArgumentError.value(screenId, 'screenId');
    _updateScreen(
      screen.copyWith(
        widgetTree: WidgetTree(
          nodes: screen.widgetTree.nodes,
          configs: {...screen.widgetTree.configs, key: value},
        ),
      ),
    );
    _changed();
  }

  void moveWidget(String id, int direction) {
    if (direction != -1 && direction != 1) {
      throw ArgumentError.value(direction, 'direction', 'Use -1 or 1');
    }
    final tree = selectedScreen.widgetTree;
    final node = tree.nodeById(id);
    if (node == null) throw ArgumentError.value(id, 'id', 'Unknown widget');
    if (_isEffectivelyLocked(tree, id)) {
      throw StateError('This widget is locked and cannot be moved');
    }
    final siblings = tree.childrenOf(node.parentWidgetId ?? '');
    final roots = node.parentWidgetId == null ? tree.rootNodes : siblings;
    final currentIndex = roots.indexWhere((item) => item.id == id);
    final targetIndex = currentIndex + direction;
    if (targetIndex < 0 || targetIndex >= roots.length) return;
    final reordered = roots.toList();
    final item = reordered.removeAt(currentIndex);
    reordered.insert(targetIndex, item);
    final orderById = {
      for (var index = 0; index < reordered.length; index++)
        reordered[index].id: index,
    };
    final nodes = tree.nodes.map((current) {
      final order = orderById[current.id];
      return order == null ? current : current.copyWith(order: order);
    }).toList();
    _updateTree(tree, _withMoveStatus(nodes));
    _changed();
  }

  void moveWidgetTo(String id, String newParentId, {int? index}) {
    final tree = selectedScreen.widgetTree;
    final node = tree.nodeById(id);
    final newParent = tree.nodeById(newParentId);
    if (node == null || newParent == null) {
      throw ArgumentError('Moving widget or destination does not exist');
    }
    if (node.parentWidgetId == null) {
      throw StateError('The screen root widget cannot be reparented');
    }
    if (!newParent.supportsChildren) {
      throw StateError('${newParent.name} cannot contain child widgets');
    }
    if (node.id == newParent.id || _isDescendant(tree, newParent.id, node.id)) {
      throw StateError(
        'A widget cannot be moved into itself or its descendants',
      );
    }
    if (_isEffectivelyLocked(tree, node.id) ||
        _isEffectivelyLocked(tree, newParent.id)) {
      throw StateError('Locked widgets cannot be reparented');
    }
    if (node.parentWidgetId == newParentId) {
      final siblings = tree.childrenOf(newParentId).toList();
      final oldIndex = siblings.indexWhere((item) => item.id == id);
      final target = (index ?? siblings.length - 1).clamp(
        0,
        siblings.length - 1,
      );
      if (oldIndex == target) return;
      final item = siblings.removeAt(oldIndex);
      siblings.insert(target, item);
      _setSiblingOrder(tree, newParent, siblings);
      return;
    }

    final oldParent = node.parentWidgetId == null
        ? null
        : tree.nodeById(node.parentWidgetId!);
    if (oldParent != null && _isEffectivelyLocked(tree, oldParent.id)) {
      throw StateError('Cannot remove a child from a locked widget');
    }
    final oldSiblings = tree.childrenOf(oldParent!.id).toList();
    oldSiblings.removeWhere((item) => item.id == id);
    final newSiblings = tree.childrenOf(newParentId).toList();
    final target = (index ?? newSiblings.length).clamp(0, newSiblings.length);
    newSiblings.insert(target, node.copyWith(parentWidgetId: newParentId));

    final orderedOldSiblings = [
      for (var order = 0; order < oldSiblings.length; order++)
        oldSiblings[order].copyWith(order: order),
    ];
    final orderedNewSiblings = [
      for (var order = 0; order < newSiblings.length; order++)
        newSiblings[order].copyWith(parentWidgetId: newParentId, order: order),
    ];
    final changedNodes = <String, WidgetModel>{};
    changedNodes[oldParent.id] = oldParent.copyWith(
      childWidgetIds: orderedOldSiblings.map((child) => child.id).toList(),
    );
    changedNodes[newParent.id] = newParent.copyWith(
      childWidgetIds: orderedNewSiblings.map((child) => child.id).toList(),
    );
    final updated = {for (final current in tree.nodes) current.id: current};
    for (final sibling in [...orderedOldSiblings, ...orderedNewSiblings]) {
      updated[sibling.id] = sibling;
    }
    updated.addAll(changedNodes);
    _updateTree(tree, _withMoveStatus(updated.values.toList()));
    _changed();
  }

  void duplicateWidget(String id) {
    final tree = selectedScreen.widgetTree;
    final original = tree.nodeById(id);
    if (original == null) throw ArgumentError.value(id, 'id', 'Unknown widget');
    if (original.parentWidgetId == null) {
      throw StateError('The screen root widget cannot be duplicated');
    }
    if (_isEffectivelyLocked(tree, id)) {
      throw StateError('A locked widget cannot be duplicated');
    }
    final subtree = _subtree(tree, id);
    final replacements = {for (final node in subtree) node.id: createModelId()};
    final copies = subtree.map((node) {
      return node.copyWith(
        id: replacements[node.id],
        name: node.id == id ? '${node.name} copy' : node.name,
        parentWidgetId: node.id == id
            ? node.parentWidgetId
            : replacements[node.parentWidgetId]!,
        childWidgetIds: node.childWidgetIds
            .map((childId) => replacements[childId]!)
            .toList(),
        isLocked: false,
      );
    }).toList();
    final parent = tree.nodeById(original.parentWidgetId!)!;
    final siblings = tree.childrenOf(parent.id).toList();
    final originalIndex = siblings.indexWhere((node) => node.id == id);
    siblings.insert(originalIndex + 1, copies.first);
    final orderedSiblings = [
      for (var order = 0; order < siblings.length; order++)
        siblings[order].copyWith(order: order),
    ];
    final changedNodes = {
      for (final node in tree.nodes) node.id: node,
      for (final node in copies) node.id: node,
    };
    changedNodes[parent.id] = parent.copyWith(
      childWidgetIds: orderedSiblings.map((item) => item.id).toList(),
    );
    for (final sibling in orderedSiblings) {
      changedNodes[sibling.id] = sibling;
    }
    _updateTree(tree, _withMoveStatus(changedNodes.values.toList()));
    _selectedWidgetId = copies.first.id;
    _changed();
  }

  void removeWidget(String id) {
    final tree = selectedScreen.widgetTree;
    final node = tree.nodeById(id);
    if (node == null) throw ArgumentError.value(id, 'id', 'Unknown widget');
    if (node.parentWidgetId == null) {
      throw StateError('The screen root widget cannot be removed');
    }
    if (_isEffectivelyLocked(tree, id)) {
      throw StateError('A locked widget cannot be removed');
    }
    final subtree = _subtree(tree, id);
    if (subtree.any((item) => item.isLocked)) {
      throw StateError(
        'A widget containing locked descendants cannot be removed',
      );
    }
    final removeIds = subtree.map((item) => item.id).toSet();
    final parent = tree.nodeById(node.parentWidgetId!);
    final siblings = tree.childrenOf(parent!.id)
      ..removeWhere((item) => removeIds.contains(item.id));
    final orderedSiblings = [
      for (var order = 0; order < siblings.length; order++)
        siblings[order].copyWith(order: order),
    ];
    final updated = <String, WidgetModel>{
      for (final item in tree.nodes)
        if (!removeIds.contains(item.id)) item.id: item,
    };
    updated[parent.id] = parent.copyWith(
      childWidgetIds: orderedSiblings.map((child) => child.id).toList(),
    );
    for (final child in orderedSiblings) {
      updated[child.id] = child;
    }
    _updateTree(tree, _withMoveStatus(updated.values.toList()));
    _selectedWidgetId = parent.id;
    _changed();
  }

  void createScreen({String? name}) {
    final uniqueName = _uniqueScreenName(
      name ?? 'Screen ${screens.length + 1}',
    );
    final screen = ScreenModel(
      name: uniqueName,
      routeName: '/${_routeSlug(uniqueName)}',
      widgetTree: _initializedStarterTree(),
      order: screens.length,
    );
    _updateApp(activeApp.copyWith(screens: [...screens, screen]));
    _selectedScreenId = screen.id;
    _selectedWidgetId = screen.widgetTree.rootNodes.first.id;
    _changed();
  }

  void renameScreen(String id, String name) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Screen name cannot be empty');
    final screen = activeApp.screenById(id);
    if (screen == null) throw ArgumentError.value(id, 'id', 'Unknown screen');
    if (screens.any(
      (item) =>
          item.id != id && item.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      throw ArgumentError('A screen with that name already exists');
    }
    final updated = screen.copyWith(
      name: cleanName,
      routeName: '/${_routeSlug(cleanName)}',
    );
    _updateApp(
      activeApp.copyWith(
        screens: [for (final item in screens) item.id == id ? updated : item],
      ),
    );
    _changed();
  }

  void duplicateScreen(String id) {
    final screen = activeApp.screenById(id);
    if (screen == null) throw ArgumentError.value(id, 'id', 'Unknown screen');
    final copy = screen.duplicate(
      name: _uniqueScreenName('${screen.name} copy'),
      order: screens.length,
    );
    _updateApp(activeApp.copyWith(screens: [...screens, copy]));
    _selectedScreenId = copy.id;
    _selectedWidgetId = copy.widgetTree.rootNodes.first.id;
    _changed();
  }

  void deleteScreen(String id) {
    if (screens.length <= 1) throw StateError('An app must have one screen');
    final remaining = screens.where((screen) => screen.id != id).toList();
    if (remaining.length == screens.length) {
      throw ArgumentError.value(id, 'id', 'Unknown screen');
    }
    final nextInitial = remaining.any((screen) => screen.isInitial)
        ? remaining.firstWhere((screen) => screen.isInitial).id
        : remaining.first.id;
    _updateApp(
      activeApp.copyWith(
        screens: [
          for (var index = 0; index < remaining.length; index++)
            remaining[index].copyWith(
              order: index,
              isInitial: remaining[index].id == nextInitial,
            ),
        ],
      ),
    );
    if (_selectedScreenId == id) {
      _selectedScreenId = remaining.first.id;
      _selectedWidgetId = remaining.first.widgetTree.rootNodes.firstOrNull?.id;
    }
    _changed();
  }

  void createApp({required String name, String? packageName}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('App name cannot be empty');
    if (projects.apps.any(
      (app) => app.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      throw ArgumentError('An app project with that name already exists');
    }
    final initial = AppModel.starter();
    final starter = initial.copyWith(
      name: cleanName,
      packageName: packageName ?? _packageSlug(cleanName),
      screens: [
        for (final screen in initial.screens)
          screen.copyWith(widgetTree: _initializedStarterTree()),
      ],
    );
    _projects = AppsModel(
      apps: [...projects.apps, starter],
      activeAppId: starter.id,
    );
    _selectedScreenId = starter.initialScreen.id;
    _selectedWidgetId = starter.initialScreen.widgetTree.rootNodes.first.id;
    _changed();
  }

  void selectApp(String id) {
    if (!projects.apps.any((app) => app.id == id)) {
      throw ArgumentError.value(id, 'id', 'Unknown app project');
    }
    _projects = AppsModel(apps: projects.apps, activeAppId: id);
    _selectedScreenId = activeApp.initialScreen.id;
    _selectedWidgetId =
        activeApp.initialScreen.widgetTree.rootNodes.firstOrNull?.id;
    _changed();
  }

  void duplicateApp(String id) {
    final source = projects.apps.where((app) => app.id == id).firstOrNull;
    if (source == null) {
      throw ArgumentError.value(id, 'id', 'Unknown app project');
    }
    final copy = source.duplicate(name: '${source.name} copy');
    _projects = AppsModel(apps: [...projects.apps, copy], activeAppId: copy.id);
    _selectedScreenId = copy.initialScreen.id;
    _selectedWidgetId = copy.initialScreen.widgetTree.rootNodes.first.id;
    _changed();
  }

  void deleteApp(String id) {
    if (projects.apps.length <= 1) {
      throw StateError('At least one app project must remain');
    }
    final deletedIndex = projects.apps.indexWhere((app) => app.id == id);
    final apps = projects.apps.where((app) => app.id != id).toList();
    if (apps.length == projects.apps.length) {
      throw ArgumentError.value(id, 'id', 'Unknown app project');
    }
    final selectedId = id == projects.activeAppId
        ? apps[(deletedIndex - 1).clamp(0, apps.length - 1).toInt()].id
        : projects.activeAppId;
    _projects = AppsModel(apps: apps, activeAppId: selectedId);
    _selectedScreenId = activeApp.initialScreen.id;
    _selectedWidgetId =
        activeApp.initialScreen.widgetTree.rootNodes.firstOrNull?.id;
    _changed();
  }

  void _setSiblingOrder(
    WidgetTree tree,
    WidgetModel parent,
    List<WidgetModel> children,
  ) {
    final orderById = {
      for (var index = 0; index < children.length; index++)
        children[index].id: index,
    };
    final updatedParent = parent.copyWith(
      childWidgetIds: children.map((item) => item.id).toList(),
    );
    final nodes = tree.nodes.map((node) {
      if (node.id == parent.id) return updatedParent;
      final order = orderById[node.id];
      return order == null ? node : node.copyWith(order: order);
    }).toList();
    _updateTree(tree, _withMoveStatus(nodes));
    _changed();
  }

  List<WidgetModel> _withMoveStatus(List<WidgetModel> nodes) {
    final tree = WidgetTree(nodes: nodes);
    return [for (final node in tree.nodes) _withStatus(node, tree)];
  }

  WidgetTree _initializedStarterTree() {
    final tree = WidgetTree.starter();
    return WidgetTree(
      nodes: _withMoveStatus(tree.nodes),
      configs: tree.configs,
    );
  }

  WidgetModel _withStatus(WidgetModel node, WidgetTree tree) {
    final siblings = node.parentWidgetId == null
        ? tree.rootNodes
        : tree.childrenOf(node.parentWidgetId!);
    final index = siblings.indexWhere((item) => item.id == node.id);
    final movable = !_isEffectivelyLocked(tree, node.id);
    return node.copyWith(
      isCouldMoveUp: movable && index > 0,
      isCouldMoveDown: movable && index >= 0 && index < siblings.length - 1,
    );
  }

  bool _isEffectivelyLocked(WidgetTree tree, String id) {
    WidgetModel? current = tree.nodeById(id);
    while (current != null) {
      if (current.isLocked) return true;
      final parentId = current.parentWidgetId;
      current = parentId == null ? null : tree.nodeById(parentId);
    }
    return false;
  }

  bool _isDescendant(WidgetTree tree, String candidateId, String ancestorId) {
    WidgetModel? current = tree.nodeById(candidateId);
    while (current?.parentWidgetId != null) {
      if (current!.parentWidgetId == ancestorId) return true;
      current = tree.nodeById(current.parentWidgetId!);
    }
    return false;
  }

  List<WidgetModel> _subtree(WidgetTree tree, String rootId) {
    final result = <WidgetModel>[];
    void visit(WidgetModel node) {
      result.add(node);
      for (final child in tree.childrenOf(node.id)) {
        visit(child);
      }
    }

    final root = tree.nodeById(rootId);
    if (root == null) throw ArgumentError.value(rootId, 'rootId');
    visit(root);
    return result;
  }

  String _defaultParent(WidgetTree tree) {
    final selected = _selectedWidgetId == null
        ? null
        : tree.nodeById(_selectedWidgetId!);
    if (selected?.supportsChildren == true) return selected!.id;
    if (selected?.parentWidgetId != null) return selected!.parentWidgetId!;
    final root = tree.rootNodes.firstOrNull;
    if (root?.supportsChildren == true) return root!.id;
    throw StateError('No widget in this screen can contain children');
  }

  String _uniqueScreenName(String base) {
    final names = screens.map((screen) => screen.name).toSet();
    if (!names.contains(base)) return base;
    var suffix = 2;
    while (names.contains('$base $suffix')) {
      suffix++;
    }
    return '$base $suffix';
  }

  void _updateTree(WidgetTree oldTree, List<WidgetModel> nodes) {
    final updated = selectedScreen.copyWith(
      widgetTree: WidgetTree(nodes: nodes, configs: oldTree.configs),
    );
    _updateScreen(updated);
  }

  void _updateScreen(ScreenModel screen) {
    _updateApp(
      activeApp.copyWith(
        screens: [
          for (final item in screens) item.id == screen.id ? screen : item,
        ],
      ),
    );
  }

  void _updateApp(AppModel app) {
    _projects = AppsModel(
      apps: [for (final item in projects.apps) item.id == app.id ? app : item],
      activeAppId: projects.activeAppId,
    );
  }

  void _changed() {
    _persistenceError = null;
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), () {
      save().then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          _persistenceError = error.toString();
          notifyListeners();
        },
      );
    });
  }

  static String _routeSlug(String value) => value
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '')
      .toLowerCase();

  static String _packageSlug(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) return null;
    return first;
  }
}
