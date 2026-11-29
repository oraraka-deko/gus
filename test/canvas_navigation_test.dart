import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gus/models/widgets/widget_model.dart';
import 'package:gus/widgets/canvas_area.dart';

void main() {
  testWidgets('middle and right mouse drags pan the canvas', (tester) async {
    final panDeltas = <Offset>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CanvasArea(
            zoom: 1,
            panOffset: Offset.zero,
            tree: WidgetTree(nodes: const []),
            appName: 'Test',
            screenName: 'Test screen',
            isRunMode: false,
            selectedWidgetId: null,
            hoveredWidgetId: null,
            onSelectWidget: (_) {},
            onHoverWidget: (_) {},
            onDropWidget: (_, _) {},
            onZoomOut: () {},
            onZoomIn: () {},
            onPanBy: panDeltas.add,
            onResetView: () {},
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(CanvasArea));
    for (final button in [kMiddleMouseButton, kSecondaryMouseButton]) {
      final gesture = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
        buttons: button,
      );
      await gesture.moveBy(const Offset(20, 15));
      await tester.pump();
      await gesture.up();
      await tester.pump();
    }

    expect(panDeltas, [const Offset(20, 15), const Offset(20, 15)]);
  });

  testWidgets('primary mouse drags do not pan the canvas', (tester) async {
    final panDeltas = <Offset>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CanvasArea(
            zoom: 1,
            panOffset: Offset.zero,
            tree: WidgetTree(nodes: const []),
            appName: 'Test',
            screenName: 'Test screen',
            isRunMode: false,
            selectedWidgetId: null,
            hoveredWidgetId: null,
            onSelectWidget: (_) {},
            onHoverWidget: (_) {},
            onDropWidget: (_, _) {},
            onZoomOut: () {},
            onZoomIn: () {},
            onPanBy: panDeltas.add,
            onResetView: () {},
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CanvasArea)),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await gesture.moveBy(const Offset(20, 15));
    await tester.pump();
    await gesture.up();

    expect(panDeltas, isEmpty);
  });
}
