import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gus/models/widgets/widget_config.dart';
import 'package:gus/models/widgets/widget_model.dart';
import 'package:gus/widgets/widget_palette.dart';

void main() {
  test('new widget configs round-trip through JSON', () {
    final configs = <WidgetConfig>[
      const SizedBoxConfig(width: 200, height: 300),
      const SizedBoxConfig(width: null, height: null),
      const CenterConfig(),
      const ContainerConfig(),
      const ContainerConfig(constraintsHeightExpression: null),
      const AlignConfig(),
      const IconConfig(
        icon: 'home',
        shadows: [
          {'blurRadius': 2.0, 'offsetX': 1.0, 'offsetY': 1.0},
        ],
      ),
      const IconConfig(icon: null, fontWeight: 'w700'),
      const GridViewCountConfig(
        crossAxisCount: 3,
        padding: {'top': 8, 'bottom': 8},
      ),
      const SpacerConfig(flex: 2),
      const ScrollViewConfig(anchor: 0.25),
    ];

    for (final config in configs) {
      expect(WidgetConfig.fromJson(config.toJson()).toJson(), config.toJson());
    }
  });

  test('new widget kinds create matching models', () {
    final kinds = [
      WidgetKind.sizedBox,
      WidgetKind.center,
      WidgetKind.container,
      WidgetKind.align,
      WidgetKind.icon,
      WidgetKind.gridViewCount,
      WidgetKind.spacer,
      WidgetKind.scrollView,
    ];

    for (final kind in kinds) {
      expect(WidgetModel.create(kind).kind, kind);
    }
  });

  testWidgets('palette lists each new widget kind', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 500,
            height: 900,
            child: WidgetPalette(controller: controller, onAdd: (_) {}),
          ),
        ),
      ),
    );

    for (final label in [
      'SizedBox',
      'Center',
      'Container',
      'Align',
      'Icon',
      'GridView.count',
      'Spacer',
      'ScrollView',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
