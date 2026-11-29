import 'package:material_ui/material_ui.dart';

import '../models/widgets/widget_model.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';

class WidgetTreePanel extends StatefulWidget {
  const WidgetTreePanel({
    required this.tree,
    required this.selectedWidgetId,
    required this.hoveredWidgetId,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    super.key,
  });

  final WidgetTree tree;
  final String? selectedWidgetId;
  final String? hoveredWidgetId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String?> onHover;
  final void Function(EditorDragData data, String parentId) onDrop;

  @override
  State<WidgetTreePanel> createState() => _WidgetTreePanelState();
}

class _WidgetTreePanelState extends State<WidgetTreePanel> {
  final Set<String> _collapsed = {};

  @override
  Widget build(BuildContext context) => Container(
    color: EditorColors.panel,
    child: ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [for (final root in widget.tree.rootNodes) _buildNode(root, 0)],
    ),
  );

  Widget _buildNode(WidgetModel model, int depth) {
    final children = widget.tree.childrenOf(model.id);
    final expandable = model.supportsChildren && children.isNotEmpty;
    final expanded = !_collapsed.contains(model.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TreeNodeRow(
          model: model,
          depth: depth,
          expandable: expandable,
          expanded: expanded,
          selected: widget.selectedWidgetId == model.id,
          hovered: widget.hoveredWidgetId == model.id,
          onTap: () => widget.onSelect(model.id),
          onHover: (value) => widget.onHover(value ? model.id : null),
          onExpand: () => setState(() {
            if (!_collapsed.add(model.id)) _collapsed.remove(model.id);
          }),
          onDrop: (data) => widget.onDrop(data, model.id),
        ),
        if (expandable && expanded)
          for (final child in children) _buildNode(child, depth + 1),
      ],
    );
  }
}

class _TreeNodeRow extends StatelessWidget {
  const _TreeNodeRow({
    required this.model,
    required this.depth,
    required this.expandable,
    required this.expanded,
    required this.selected,
    required this.hovered,
    required this.onTap,
    required this.onHover,
    required this.onExpand,
    required this.onDrop,
  });

  final WidgetModel model;
  final int depth;
  final bool expandable;
  final bool expanded;
  final bool selected;
  final bool hovered;
  final VoidCallback onTap;
  final ValueChanged<bool> onHover;
  final VoidCallback onExpand;
  final ValueChanged<EditorDragData> onDrop;

  @override
  Widget build(BuildContext context) {
    return Draggable<EditorDragData>(
      data: ExistingWidgetDragData(model.id),
      feedback: Material(
        color: EditorColors.panelRaised,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(model.name),
        ),
      ),
      child: DragTarget<EditorDragData>(
        onWillAcceptWithDetails: (details) => model.supportsChildren,
        onAcceptWithDetails: (details) => onDrop(details.data),
        builder: (context, candidates, rejected) {
          final highlighted = selected || hovered || candidates.isNotEmpty;
          return MouseRegion(
            onEnter: (_) => onHover(true),
            onExit: (_) => onHover(false),
            child: Container(
              color: highlighted
                  ? EditorColors.panelRaised
                  : Colors.transparent,
              child: Row(
                children: [
                  SizedBox(width: 14 + depth * 26),
                  if (expandable)
                    IconButton(
                      onPressed: onExpand,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        expanded ? Icons.arrow_drop_down : Icons.arrow_right,
                        color: const Color(0xFF8FB7FF),
                      ),
                    )
                  else
                    const SizedBox(width: 40),
                  Expanded(
                    child: InkWell(
                      onTap: onTap,
                      child: SizedBox(
                        height: 46,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            model.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF8FB7FF),
                              fontSize: 16,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (model.isLocked)
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.lock, size: 15, color: Colors.white54),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
