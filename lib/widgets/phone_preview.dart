import 'dart:convert';

import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:gus/state/global.dart';
import 'package:material_ui/material_ui.dart';

import '../models/widgets/widget_config.dart';
import '../models/widgets/widget_model.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';
import 'local_image_provider.dart';
import 'context_menu.dart';

part 'widgets/shared.dart';
part 'widgets/image_widget.dart';
part 'widgets/row_widget.dart';
part 'widgets/column_widget.dart';
class PhonePreview extends StatelessWidget {
  const PhonePreview({
    required this.tree,
    required this.appName,
    required this.screenName,
    required this.isRunMode,
    required this.selectedWidgetId,
    required this.hoveredWidgetId,
    required this.onSelectWidget,
    required this.onHoverWidget,
    required this.onDropWidget,
    super.key,
  });

  final WidgetTree tree;
  final String appName;
  final String screenName;
  final bool isRunMode;
  final String? selectedWidgetId;
  final String? hoveredWidgetId;
  final ValueChanged<String> onSelectWidget;
  final ValueChanged<String?> onHoverWidget;
  final void Function(EditorDragData data, String parentId) onDropWidget;

  @override
  Widget build(BuildContext context) {
    final background = _parseColor(
      tree.configs['backgroundColor'] as String? ?? 'FF3D59E8',
    );
    final roots = tree.rootNodes.where((node) => node.isVisible).toList();
    final content = roots.isEmpty
        ? Center(
            child: Text(
              isRunMode
                  ? 'This screen has no widgets yet'
                  : 'Drop a widget here',
            ),
          )
        : _buildNode(context,roots.first, interactive: !isRunMode);
    return MaterialApp(
      key: const ValueKey('run-preview-app'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: EditorColors.accent),
        useMaterial3: true,
      ),
      home: Scaffold(
        key: const ValueKey('run-preview-scaffold'),
        appBar: AppBar(title: Text(screenName)),
        drawer: _PreviewDrawer(appName: appName),
        body: SizedBox.expand(
          child: ColoredBox(color: background, child: content),
        ),
      ),
    );
  }

  Widget _buildNode(BuildContext context,WidgetModel model, {required bool interactive}) {
    final children = tree
        .childrenOf(model.id)
        .where((child) => child.isVisible)
        .map((child) => _buildNode(context,child, interactive: interactive))
        .toList();
    final config = model.config;
    late final Widget content;
    switch (config) {
      case RowConfig():
       final sortedChildren = <Widget>[];
        for (var index = 0; index < children.length; index++) {
          sortedChildren.add(children[index]);
        }
        content = !isRealTimeAPP?ContextMenuRegion(contextMenu: WidgetTreeContextMenu().showCMR(context: context, widgetId: model.id), child: RowWidget(config: config, children: sortedChildren),): RowWidget(config: config, children: sortedChildren);
      case ColumnConfig():
        final sortedChildren = <Widget>[];
        for (var index = 0; index < children.length; index++) {
          sortedChildren.add(children[index]);
        }
        content = !isRealTimeAPP?ContextMenuRegion(contextMenu: WidgetTreeContextMenu().showCMR(context: context, widgetId: model.id), child:ColumnWidget(config:config,children:sortedChildren)):ColumnWidget(config:config,children:sortedChildren);
      case ImageConfig():
        content = !isRealTimeAPP?ContextMenuRegion(contextMenu: WidgetTreeContextMenu().showCMR(context: context, widgetId: model.id), child: ImageWidget(config:config)):ImageWidget(config:config);
      case TextConfig():
        content = Text(
          config.data,
          textAlign: _textAlign(config.textAlign),
          style: TextStyle(
            color: _parseColor(config.color),
            fontSize: config.fontSize,
            fontWeight: _fontWeight(config.fontWeight),
          ),
        );
      case TextButtonConfig():
        content = FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: EditorColors.accent,
            shape: const StadiumBorder(),
            elevation: 0,
          ),
          child: Text(config.label),
        );
      case EditableTextConfig():
        content = TextFormField(
          key: ValueKey('${model.id}-${config.initialText}'),
          initialValue: config.initialText,
          maxLines: config.maxLines,
          obscureText: config.obscureText,
          decoration: InputDecoration(hintText: config.hintText),
        );
      case ListViewConfig():
        content = ListView(
          scrollDirection: config.scrollDirection == 'horizontal'
              ? Axis.horizontal
              : Axis.vertical,
          reverse: config.reverse,
          padding: EdgeInsets.all(config.padding),
          shrinkWrap: config.shrinkWrap,
          children: children,
        );
    }
    if (!interactive) return content;
    return _WidgetDropTarget(
      model: model,
      isSelected: selectedWidgetId == model.id,
      isHovered: hoveredWidgetId == model.id,
      onSelect: () => onSelectWidget(model.id),
      onHover: onHoverWidget,
      onDrop: (data) => onDropWidget(data, model.id),
      child: content,
    );
  }

 

}

class _PreviewDrawer extends StatelessWidget {
  const _PreviewDrawer({required this.appName});

  final String appName;

  @override
  Widget build(BuildContext context) {
    void closeDrawer() => Navigator.of(context).pop();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(appName),
              accountEmail: const Text('App preview'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.widgets_outlined),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Preview Home'),
              selected: true,
              onTap: closeDrawer,
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: closeDrawer,
            ),
          ],
        ),
      ),
    );
  }
}

class _WidgetDropTarget extends StatelessWidget {
  const _WidgetDropTarget({
    required this.model,
    required this.isSelected,
    required this.isHovered,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    required this.child,
  });

  final WidgetModel model;
  final bool isSelected;
  final bool isHovered;
  final VoidCallback onSelect;
  final ValueChanged<String?> onHover;
  final ValueChanged<EditorDragData> onDrop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DragTarget<EditorDragData>(
      key: ValueKey('widget-drop-${model.id}'),
      hitTestBehavior: HitTestBehavior.translucent,
      onWillAcceptWithDetails: (details) => model.supportsChildren,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, rejected) {
        final highlighted = isSelected || isHovered || candidates.isNotEmpty;
        return MouseRegion(
          onEnter: (_) => onHover(model.id),
          onExit: (_) => onHover(null),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onSelect,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              decoration: BoxDecoration(
                border: highlighted
                    ? Border.all(color: EditorColors.selection, width: 1.5)
                    : null,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

