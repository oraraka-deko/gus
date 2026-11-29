import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../codegen/source_exporter.dart';
import '../codegen/source_generator.dart';
import '../models/widgets/widget_config.dart';
import '../models/widgets/widget_model.dart';
import '../services/clipboard.dart';
import '../state/project_state_manager.dart';
import 'canvas_area.dart';
import 'editor_drag_data.dart';
import 'editor_top_bar.dart';
import 'inspector_panel.dart';
import 'screen_list_panel.dart';
import 'tool_rail.dart';
import 'widget_palette.dart';
import 'widget_tree_panel.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({required this.manager, super.key});

  final ProjectStateManager manager;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _searchController = TextEditingController();
  EditorView _selectedView = EditorView.widgets;
  String? _hoveredWidgetId;
  bool _previewMode = false;
  double _zoom = 1;
  Offset _canvasPanOffset = Offset.zero;

  ProjectStateManager get manager => widget.manager;

  @override
  void dispose() {
    _searchController.dispose();
    manager.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _run(void Function() operation) {
    try {
      operation();
    } on Object catch (error) {
      _showMessage(error.toString());
    }
  }

  void _addWidget(WidgetKind kind) {
    _run(() {
      manager.addWidget(kind);
      setState(() {});
    });
  }

  void _dropWidget(EditorDragData data, String targetId) {
    _run(() {
      switch (data) {
        case NewWidgetDragData(:final kind):
          manager.addWidget(kind, parentWidgetId: targetId);
        case ExistingWidgetDragData(:final widgetId):
          manager.moveWidgetTo(widgetId, targetId);
      }
      setState(() {});
    });
  }

  void _changeZoom(double amount) {
    setState(() {
      _zoom = (_zoom + amount).clamp(0.5, 5).toDouble();
    });
  }

  void _panCanvas(Offset delta) {
    setState(() => _canvasPanOffset += delta);
  }

  void _resetCanvasView() {
    setState(() {
      _zoom = 1;
      _canvasPanOffset = Offset.zero;
    });
  }

  Future<void> _save() async {
    try {
      await manager.save();
      _showMessage('Project saved');
    } on Object catch (error) {
      _showMessage('Unable to save project: $error');
    }
  }

  Future<void> _renameScreen(String id) async {
    final screen = manager.activeApp.screenById(id);
    if (screen == null) return;
    final controller = TextEditingController(text: screen.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename screen'),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    _run(() => manager.renameScreen(id, name));
  }

  Future<void> _createAppDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New app project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Project name'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    _run(() => manager.createApp(name: name));
  }

  Future<void> _showProjects() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('App projects'),
        content: SizedBox(
          width: 420,
          height: 320,
          child: AnimatedBuilder(
            animation: manager,
            builder: (context, _) => ListView(
              children: [
                for (final app in manager.projects.apps)
                  ListTile(
                    title: Text(app.name),
                    subtitle: Text('${app.screens.length} screens'),
                    selected: app.id == manager.activeApp.id,
                    onTap: () {
                      manager.selectApp(app.id);
                      Navigator.of(dialogContext).pop();
                    },
                    trailing: Wrap(
                      children: [
                        IconButton(
                          tooltip: 'Duplicate project',
                          onPressed: () =>
                              _run(() => manager.duplicateApp(app.id)),
                          icon: const Icon(Icons.content_copy),
                        ),
                        IconButton(
                          tooltip: 'Delete project',
                          onPressed: manager.projects.apps.length <= 1
                              ? null
                              : () => _run(() => manager.deleteApp(app.id)),
                          icon: const Icon(
                            Icons.delete,
                            color: Color(0xFFE54B45),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _createAppDialog();
            },
            icon: const Icon(Icons.add),
            label: const Text('New app'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportSource() async {
    final controller = TextEditingController();
    final folderPath = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Flutter source'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Output folder path',
            hintText: r'C:\projects\my_app',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Export'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (folderPath == null || folderPath.trim().isEmpty) return;
    try {
      final files = const SourceGenerator().generate(manager.activeApp);
      await writeSourceFiles(folderPath.trim(), files);
      _showMessage('Exported ${files.length} files to $folderPath');
    } on Object catch (error) {
      _showMessage('Unable to export source: $error');
    }
  }

  Future<String?> _pickImageFile() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null) return null;
      if (file.path != null) return file.path;
      final bytes = await file.readAsBytes();
      final extension = file.extension?.toLowerCase();
      final mimeType = switch (extension) {
        'png' => 'image/png',
        'jpg' || 'jpeg' => 'image/jpeg',
        'gif' => 'image/gif',
        'webp' => 'image/webp',
        'bmp' => 'image/bmp',
        'svg' => 'image/svg+xml',
        _ => 'application/octet-stream',
      };
      return 'data:$mimeType;base64,${base64Encode(bytes)}';
    } on Object catch (error) {
      _showMessage('Unable to select image: $error');
      return null;
    }
  }

  Future<String?> _pasteImageSource() async {
    try {
      final source = await clipboardReadAndWriteFiles(null);
      if (source == null || source.trim().isEmpty) {
        _showMessage('Clipboard does not contain an image or source path');
        return null;
      }
      return source.trim();
    } on Object catch (error) {
      _showMessage('Unable to paste image source: $error');
      return null;
    }
  }

  void _updateWidget(WidgetModel widget, WidgetConfig config) {
    _run(() => manager.updateWidget(widget.id, config: config));
  }

  void _updateWidgetStatus(WidgetModel widget) {
    _run(
      () => manager.updateWidget(
        widget.id,
        name: widget.name.trim().isEmpty ? 'Widget' : widget.name.trim(),
        isLocked: widget.isLocked,
        isVisible: widget.isVisible,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: manager,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final showRail = constraints.maxWidth >= 760;
          final showLeftPanel = constraints.maxWidth >= 1040;
          final showInspector = constraints.maxWidth >= 1400;
          final compactTopBar = constraints.maxWidth < 1200;
          final screen = manager.selectedScreen;
          final selectedWidget = manager.selectedWidget;
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  EditorTopBar(
                    compact: compactTopBar,
                    onNew: () => _run(manager.createScreen),
                    onProjects: _showProjects,
                    onSave: _save,
                    onExport: _exportSource,
                    onPreview: () =>
                        setState(() => _previewMode = !_previewMode),
                    previewMode: _previewMode,
                  ),
                  if (manager.persistenceError != null)
                    MaterialBanner(
                      content: Text(
                        'Project save failed: ${manager.persistenceError}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: _save,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: Row(
                      children: [
                        if (showRail)
                          ToolRail(
                            selectedView: _selectedView,
                            onSelected: (view) =>
                                setState(() => _selectedView = view),
                          ),
                        if (showLeftPanel)
                          SizedBox(width: 360, child: _buildLeftPanel()),
                        Expanded(
                          child: CanvasArea(
                            zoom: _zoom,
                            panOffset: _canvasPanOffset,
                            tree: screen.widgetTree,
                            appName: manager.activeApp.name,
                            screenName: screen.name,
                            isRunMode: _previewMode,
                            selectedWidgetId: manager.selectedWidgetId,
                            hoveredWidgetId: _hoveredWidgetId,
                            onSelectWidget: manager.selectWidget,
                            onHoverWidget: (id) =>
                                setState(() => _hoveredWidgetId = id),
                            onDropWidget: _dropWidget,
                            onZoomOut: () => _changeZoom(-0.1),
                            onZoomIn: () => _changeZoom(0.1),
                            onPanBy: _panCanvas,
                            onResetView: _resetCanvasView,
                          ),
                        ),
                        if (showInspector)
                          SizedBox(
                            width: 380,
                            child: InspectorPanel(
                              screens: manager.screens,
                              screen: screen,
                              selectedWidget: selectedWidget,
                              onScreenChanged: manager.selectScreen,
                              onUpdateWidget: _updateWidget,
                              onPickImageFile: _pickImageFile,
                              onPasteImageSource: _pasteImageSource,
                              onWidgetStatusChanged: _updateWidgetStatus,
                              onMoveUp: () => _run(
                                () =>
                                    manager.moveWidget(selectedWidget!.id, -1),
                              ),
                              onMoveDown: () => _run(
                                () => manager.moveWidget(selectedWidget!.id, 1),
                              ),
                              onDuplicate: () => _run(
                                () =>
                                    manager.duplicateWidget(selectedWidget!.id),
                              ),
                              onDelete: () => _run(
                                () => manager.removeWidget(selectedWidget!.id),
                              ),
                              onAction: _showMessage,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeftPanel() {
    return switch (_selectedView) {
      EditorView.widgets => WidgetPalette(
        controller: _searchController,
        onAdd: _addWidget,
      ),
      EditorView.tree => WidgetTreePanel(
        tree: manager.selectedScreen.widgetTree,
        selectedWidgetId: manager.selectedWidgetId,
        hoveredWidgetId: _hoveredWidgetId,
        onSelect: manager.selectWidget,
        onHover: (id) => setState(() => _hoveredWidgetId = id),
        onDrop: _dropWidget,
      ),
      EditorView.screens => ScreenListPanel(
        screens: manager.screens,
        selectedScreenId: manager.selectedScreen.id,
        onSelect: manager.selectScreen,
        onCreate: () => _run(manager.createScreen),
        onRename: _renameScreen,
        onDuplicate: (id) => _run(() => manager.duplicateScreen(id)),
        onDelete: (id) => _run(() => manager.deleteScreen(id)),
        onPreviewAll: () => _showMessage('Previewing all screens'),
      ),
    };
  }
}
