import 'package:material_ui/material_ui.dart';

import '../models/widget_model.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';
import 'phone_preview.dart';

class CanvasArea extends StatelessWidget {
  const CanvasArea({
    required this.zoom,
    required this.tree,
    required this.selectedWidgetId,
    required this.hoveredWidgetId,
    required this.onSelectWidget,
    required this.onHoverWidget,
    required this.onDropWidget,
    required this.onZoomOut,
    required this.onZoomIn,
    super.key,
  });

  final double zoom;
  final WidgetTree tree;
  final String? selectedWidgetId;
  final String? hoveredWidgetId;
  final ValueChanged<String> onSelectWidget;
  final ValueChanged<String?> onHoverWidget;
  final void Function(EditorDragData data, String parentId) onDropWidget;
  final VoidCallback onZoomOut;
  final VoidCallback onZoomIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF303133),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxHeight = constraints.maxHeight - 42;
          final scale = (maxHeight / 638).clamp(0.65, 1.0) * zoom;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: PhonePreview(
                  tree: tree,
                  selectedWidgetId: selectedWidgetId,
                  hoveredWidgetId: hoveredWidgetId,
                  onSelectWidget: onSelectWidget,
                  onHoverWidget: onHoverWidget,
                  onDropWidget: onDropWidget,
                ),
              ),
              Positioned(
                right: 24,
                bottom: 18,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Keyboard shortcuts',
                      onPressed: () {},
                      icon: const Icon(Icons.keyboard, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: EditorColors.panel,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Zoom out',
                      onPressed: onZoomOut,
                      icon: const Icon(
                        Icons.zoom_out,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Zoom in',
                      onPressed: onZoomIn,
                      icon: const Icon(
                        Icons.zoom_in,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
