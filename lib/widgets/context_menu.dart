import 'package:material_ui/material_ui.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';

/// Represents a parent/selectable widget in the tree (e.g., "Column (***zF54)")
class SelectableWidgetNode {
  final String id;
  final String label;

  const SelectableWidgetNode({required this.id, required this.label});
}

/// Callback signature that returns the target/selected widget ID
typedef WidgetActionCallback = void Function(String? widgetId);

class WidgetTreeContextMenu {
  /// Shows the context menu at [position] for the given [widgetId]
  /// and returns the selected/acted-upon widget ID if an item was clicked.
  static Future<String?> show({
    required BuildContext context,
    required Offset position,
    required String widgetId,
    String headerTitle = 'List Widget',
    List<SelectableWidgetNode> selectableWidgets = const [
      SelectableWidgetNode(id: 'col_zF54', label: 'Column (***zF54)'),
    ],
    WidgetActionCallback? onWrapWidget,
    WidgetActionCallback? onAddChildWidget,
    WidgetActionCallback? onMoveUp,
    WidgetActionCallback? onMoveDown,
    WidgetActionCallback? onSelectWidget,
    WidgetActionCallback? onDeleteWidget,
  }) async {
    final entries = <ContextMenuEntry<String>>[
      // Top Header ("List Widget")
      MenuHeader(text: headerTitle),
      const MenuDivider(),

      // Wrap & Add Child Section
      MenuItem<String>(
        label: Text('Wrap Widget (Ctrl+B)'),
        value: widgetId,
        onSelected: (id) => onWrapWidget?.call(id),
      ),
      MenuItem<String>(
        label: Text('Add Child Widget (Ctrl+A)'),
        value: widgetId,
        onSelected: (id) => onAddChildWidget?.call(id),
      ),
      const MenuDivider(),

      // Move Section (Using clean Unicode arrows instead of missing glyph boxes)
      MenuItem<String>(
        label: Text('Move Up (↑ Key)'),
        value: widgetId,
        onSelected: (id) => onMoveUp?.call(id),
      ),
      MenuItem<String>(
        label: Text('Move Down (↓ Key)'),
        value: widgetId,
        onSelected: (id) => onMoveDown?.call(id),
      ),
      const MenuDivider(),

      // Select Parent/Ancestor Widget Section
      const MenuHeader(text: 'Select Widget...'),
      ...selectableWidgets.map(
        (node) => MenuItem<String>(
          label: Text(node.label),
          value: node.id, // Returns this specific ancestor's widgetId
          onSelected: (selectedId) => onSelectWidget?.call(selectedId),
        ),
      ),
      const MenuDivider(),

      // Delete Section
      MenuItem<String>(
        label: Text('Delete Widget (Delete Key)'),
        value: widgetId,
        onSelected: (id) => onDeleteWidget?.call(id),
      ),
    ];

    // Dark theme matching your screenshot
    final menu = ContextMenu<String>(
      entries: entries,
      position: position,
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      borderRadius: BorderRadius.circular(4.0),
      boxDecoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(4.0),
        border: Border.all(color: const Color(0xFF3E3E3E), width: 1),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
    );

    // Displays the menu and returns the `value` (widgetId) of the clicked MenuItem
    return await showContextMenu<String>(context, contextMenu: menu);
  }
}
