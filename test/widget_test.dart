import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gus/main.dart';
import 'package:gus/models/widget_config.dart';
import 'package:gus/state/project_state_manager.dart';
import 'package:gus/state/project_storage.dart';
import 'package:gus/widgets/device_frame.dart';

void main() {
  testWidgets('renders the editor palette and model-backed preview', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    expect(find.text('Base Widget'), findsOneWidget);
    expect(find.text('Layout Widget'), findsOneWidget);
    expect(find.text('We Have Special Food'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.byType(DeviceFrame), findsOneWidget);
  });

  testWidgets('Row configuration changes the rendered model', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    await tester.tap(find.byTooltip('Widget tree'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Button Row'));
    await tester.pumpAndSettle();

    final row = manager.selectedWidget!;
    expect(find.text('Main Axis Alignment'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('${row.id}-main-axis')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('start').last);
    await tester.pumpAndSettle();

    final changed = manager.selectedScreen.widgetTree.nodeById(row.id)!;
    expect((changed.config as RowConfig).mainAxisAlignment, 'start');
  });

  testWidgets('dragging a palette widget adds it to the project tree', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));
    final root = manager.selectedScreen.widgetTree.rootNodes.single;
    final initialChildren = manager.selectedScreen.widgetTree
        .childrenOf(root.id)
        .length;
    final paletteItem = find.text('Text Button');
    final previewTarget = find.byKey(ValueKey('widget-drop-${root.id}'));
    final startPoint = tester.getCenter(paletteItem);
    final dropPoint = tester.getCenter(previewTarget);

    await tester.dragFrom(startPoint, dropPoint - startPoint);
    await tester.pumpAndSettle();

    expect(
      manager.selectedScreen.widgetTree.childrenOf(root.id),
      hasLength(initialChildren + 1),
    );
    expect(
      manager.selectedScreen.widgetTree.childrenOf(root.id).last.kind,
      WidgetKind.textButton,
    );
  });

  testWidgets('Column spacing is editable from its model inspector', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    await tester.tap(find.byTooltip('Widget tree'));
    await tester.pumpAndSettle();
    final column = manager.selectedScreen.widgetTree.rootNodes.first;
    await tester.tap(find.text(column.name).first);
    await tester.pumpAndSettle();
    final sliderKey = ValueKey('${column.id}-spacing');
    final spacingSlider = find.descendant(
      of: find.byKey(sliderKey),
      matching: find.byType(Slider),
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(spacingSlider);
    await tester.tapAt(tester.getCenter(spacingSlider) + const Offset(70, 0));
    await tester.pumpAndSettle();

    final changed = manager.selectedScreen.widgetTree.nodeById(column.id)!;
    expect((changed.config as ColumnConfig).spacing, greaterThan(12));
  });

  testWidgets('screen navigation creates and selects screens', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    await tester.tap(find.byTooltip('Screens'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Screen'));
    await tester.pumpAndSettle();

    expect(manager.selectedScreen.name, 'Screen 4');
  });
}

Future<ProjectStateManager> _createManager() async {
  final manager = ProjectStateManager(storage: MemoryProjectStorage());
  await manager.load();
  return manager;
}

void _setDesktopSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
