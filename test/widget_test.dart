import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gus/main.dart';
import 'package:gus/models/widgets/widget_config.dart';
import 'package:gus/state/project_state_manager.dart';
import 'package:gus/state/project_storage.dart';
import 'package:gus/widgets/device_frame.dart';
import 'package:gus/widgets/phone_preview.dart';

void main() {
  testWidgets('RowWidget applies its configuration to the native Row', (
    WidgetTester tester,
  ) async {
    const config = RowConfig(
      mainAxisAlignment: 'spaceBetween',
      crossAxisAlignment: 'baseline',
      mainAxisSize: 'min',
      textDirection: 'rtl',
      verticalDirection: 'down',
      textBaseline: 'ideographic',
      spacing: 8,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RowWidget(
          config: config,
          children: const [Text('First'), Text('Second')],
        ),
      ),
    );

    final row = tester.widget<Row>(find.byType(Row));
    expect(row.mainAxisAlignment, MainAxisAlignment.spaceBetween);
    expect(row.crossAxisAlignment, CrossAxisAlignment.baseline);
    expect(row.mainAxisSize, MainAxisSize.min);
    expect(row.textDirection, TextDirection.rtl);
    expect(row.verticalDirection, VerticalDirection.down);
    expect(row.textBaseline, TextBaseline.ideographic);
    expect(row.spacing, 8);
    expect(row.children, hasLength(2));
  });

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

  testWidgets('run preview renders a Material app shell and working drawer', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('run-preview-app')), findsOneWidget);
    expect(find.byKey(const ValueKey('run-preview-scaffold')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('run-preview-scaffold')),
        matching: find.text(manager.selectedScreen.name),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        ValueKey(
          'widget-drop-${manager.selectedScreen.widgetTree.rootNodes.first.id}',
        ),
      ),
      findsNothing,
    );

    await tester.tap(find.byIcon(Icons.menu).last);
    await tester.pumpAndSettle();
    expect(find.text('Preview Home'), findsOneWidget);

    await tester.tap(find.text('Preview Home'));
    await tester.pumpAndSettle();
    expect(find.text('Preview Home'), findsNothing);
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

  testWidgets('image source actions and advanced options are available', (
    WidgetTester tester,
  ) async {
    _setDesktopSize(tester);
    final manager = await _createManager();
    await tester.pumpWidget(GusApp(manager: manager));

    await tester.tap(find.byTooltip('Widget tree'));
    await tester.pumpAndSettle();
    final image = manager.selectedScreen.widgetTree.nodes.firstWhere(
      (node) => node.kind == WidgetKind.image,
    );
    await tester.tap(find.text(image.name));
    await tester.pumpAndSettle();

    final chooseFile = find.byTooltip('Choose image file');
    final pasteSource = find.byTooltip('Paste image, file, or source path');
    await tester.ensureVisible(chooseFile);
    expect(chooseFile, findsOneWidget);
    expect(pasteSource, findsOneWidget);

    final advanced = find.byKey(ValueKey('${image.id}-image-advanced'));
    await tester.ensureVisible(advanced);
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    expect(find.text('Semantic Label'), findsOneWidget);
    expect(find.text('Web HTML Element Strategy'), findsOneWidget);
    expect(find.text('Error Builder'), findsOneWidget);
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
