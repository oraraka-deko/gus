import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/widget_model.dart';
import 'device_frame.dart';
import 'device_preset.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';
import 'phone_preview.dart';

class CanvasArea extends StatelessWidget {
  const CanvasArea({
    required this.zoom,
    required this.tree,
    required this.appName,
    required this.screenName,
    required this.isRunMode,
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
  final String appName;
  final String screenName;
  final bool isRunMode;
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
          const device = DevicePreset.iphone;
          final frameHeight = device.height + 30;
          final frameWidth = device.width + 36;
          final fitScale = math
              .min(
                maxHeight / frameHeight,
                (constraints.maxWidth - 48) / frameWidth,
              )
              .clamp(0.65, 1.0);
          final scale = fitScale * zoom;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: DeviceFrame(
                  device: device,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(device.width, device.height),
                      padding: EdgeInsets.only(
                        top: device.safeTop,
                        bottom: device.safeBottom,
                      ),
                      viewPadding: EdgeInsets.only(
                        top: device.safeTop,
                        bottom: device.safeBottom,
                      ),
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: PhonePreview(
                      tree: tree,
                      appName: appName,
                      screenName: screenName,
                      isRunMode: isRunMode,
                      selectedWidgetId: selectedWidgetId,
                      hoveredWidgetId: hoveredWidgetId,
                      onSelectWidget: onSelectWidget,
                      onHoverWidget: onHoverWidget,
                      onDropWidget: onDropWidget,
                    ),
                  ),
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
