import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../models/widgets/widget_model.dart';
import 'device_frame.dart';
import 'device_preset.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';
import 'phone_preview.dart';

class CanvasArea extends StatefulWidget {
  const CanvasArea({
    required this.zoom,
    required this.panOffset,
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
    required this.onPanBy,
    required this.onResetView,
    super.key,
  });

  final double zoom;
  final Offset panOffset;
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
  final ValueChanged<Offset> onPanBy;
  final VoidCallback onResetView;

  @override
  State<CanvasArea> createState() => _CanvasAreaState();
}

class _CanvasAreaState extends State<CanvasArea> {
  int? _panPointer;

  void _handlePointerDown(PointerDownEvent event) {
    const panButtons = kMiddleMouseButton | kSecondaryMouseButton;
    if (event.kind != PointerDeviceKind.mouse ||
        (event.buttons & panButtons) == 0) {
      return;
    }
    setState(() => _panPointer = event.pointer);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_panPointer == event.pointer) {
      widget.onPanBy(event.delta);
    }
  }

  void _handlePointerUp(PointerEvent event) {
    if (_panPointer == event.pointer) {
      setState(() => _panPointer = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerUp,
      child: Container(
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
            final scale = fitScale * widget.zoom;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: widget.panOffset,
                  child: Transform.scale(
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
                          tree: widget.tree,
                          appName: widget.appName,
                          screenName: widget.screenName,
                          isRunMode: widget.isRunMode,
                          selectedWidgetId: widget.selectedWidgetId,
                          hoveredWidgetId: widget.hoveredWidgetId,
                          onSelectWidget: widget.onSelectWidget,
                          onHoverWidget: widget.onHoverWidget,
                          onDropWidget: widget.onDropWidget,
                        ),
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
                        onPressed: widget.onZoomOut,
                        icon: const Icon(
                          Icons.zoom_out,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Zoom in',
                        onPressed: widget.onZoomIn,
                        icon: const Icon(
                          Icons.zoom_in,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${(widget.zoom * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Reset view (100%)',
                        onPressed: widget.onResetView,
                        icon: const Icon(
                          Icons.center_focus_strong_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  left: 24,
                  bottom: 24,
                  child: IgnorePointer(
                    child: Text(
                      'Pan: middle or right mouse button + drag',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
