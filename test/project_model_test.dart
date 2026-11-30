import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gus/codegen/source_exporter.dart';
import 'package:gus/codegen/source_generator.dart';
import 'package:gus/models/project_models.dart';
import 'package:gus/models/widgets/widget_config.dart';
import 'package:gus/models/widgets/widget_model.dart';
import 'package:gus/state/project_state_manager.dart';
import 'package:gus/state/project_storage.dart';

void main() {
  group('project serialization', () {
    test(
      'widget configurations round-trip through JSON and generated code',
      () {
        final configs = <WidgetConfig>[
          const RowConfig(
            mainAxisAlignment: 'spaceBetween',
            crossAxisAlignment: 'baseline',
            mainAxisSize: 'min',
            textDirection: 'rtl',
            verticalDirection: 'down',
            textBaseline: 'ideographic',
            spacing: 8,
          ),
          const ColumnConfig(spacing: 20, padding: 4),
          const ImageConfig(source: 'assets/logo.png', fit: 'cover'),
          const TextButtonConfig(label: 'Continue'),
          const TextConfig(data: "It's ready", fontSize: 24),
          const EditableTextConfig(hintText: 'Name', maxLines: 2),
          const ListViewConfig(scrollDirection: 'horizontal', reverse: true),
        ];

        for (final config in configs) {
          expect(
            WidgetConfig.fromJson(config.toJson()).toJson(),
            config.toJson(),
          );
          expect(
            WidgetConfig.fromCode(config.toCode(children: const [])).toJson(),
            config.toJson(),
          );
        }
      },
    );

    test('image options round-trip and generate valid source variants', () {
      const networkImage = ImageConfig(
        source: 'https://example.com/image.png',
        scale: 2,
        semanticLabel: 'Sample image',
        excludeFromSemantics: true,
        color: '#FF112233',
        opacity: 0.6,
        colorBlendMode: 'multiply',
        alignment: 'topLeft',
        repeat: 'repeatX',
        centerSlice: [1, 2, 30, 40],
        matchTextDirection: true,
        gaplessPlayback: true,
        filterQuality: 'high',
        isAntiAlias: true,
        headers: {'Authorization': 'Bearer example'},
        cacheWidth: 240,
        cacheHeight: 180,
        useLogicalCacheSize: true,
        webHtmlElementStrategy: 'prefer',
        frameBuilder: 'fadeIn',
        loadingBuilder: 'progress',
        errorBuilder: 'icon',
      );
      final networkCode = networkImage.toCode(children: const []);

      expect(
        ImageConfig.fromJson(networkImage.toJson()).toJson(),
        networkImage.toJson(),
      );
      expect(ImageConfig.fromCode(networkCode).toJson(), networkImage.toJson());
      expect(networkCode, contains('Image.network'));
      expect(networkCode, contains('loadingBuilder:'));
      expect(networkCode, contains('headers: const'));

      const assetImage = ImageConfig(
        source: 'assets/sample.png',
        loadingBuilder: 'progress',
      );
      final assetCode = assetImage.toCode(children: const []);
      expect(assetCode, contains('Image.asset'));
      expect(assetCode, isNot(contains('loadingBuilder:')));
    });

    test('widget tree, screen, and project encode and decode', () {
      final app = AppModel.starter();
      final screen = app.initialScreen;
      final tree = screen.widgetTree;
      final root = tree.rootNodes.single;
      final emittedWidgetCode = root.toCode(
        childCodes: tree
            .childrenOf(root.id)
            .map((child) => child.name)
            .toList(),
      );

      expect(WidgetModel.fromCode(emittedWidgetCode).toJson(), root.toJson());
      expect(
        WidgetTree.fromCode(tree.toCode(rootWidgetId: root.id)).toJson(),
        tree.toJson(),
      );
      expect(ScreenModel.fromCode(screen.toCode()).toJson(), screen.toJson());
      expect(AppsModel.decode(appsToJson(app)).toJson()['apps'], isNotEmpty);
    });
  });

  group('project state operations', () {
    test(
      'reparents, reorders, and prevents moves through locked parents',
      () async {
        final storage = MemoryProjectStorage();
        final manager = ProjectStateManager(storage: storage);
        await manager.load();
        final tree = manager.selectedScreen.widgetTree;
        final column = tree.rootNodes.single;
        final row = tree.childrenOf(column.id).last;
        final text = tree.childrenOf(column.id)[1];

        manager.moveWidgetTo(text.id, row.id);
        expect(
          manager.selectedScreen.widgetTree.nodeById(text.id)!.parentWidgetId,
          row.id,
        );

        final newText = manager.addWidget(
          WidgetKind.text,
          parentWidgetId: column.id,
        );
        expect(newText.isCouldMoveUp, isTrue);
        manager.moveWidget(newText.id, -1);
        expect(
          manager.selectedScreen.widgetTree.childrenOf(column.id)[1].id,
          newText.id,
        );

        manager.updateWidget(column.id, isLocked: true);
        expect(() => manager.moveWidget(newText.id, 1), throwsStateError);
        manager.dispose();
      },
    );

    test(
      'autosaved project reload preserves widget edits and screen IDs',
      () async {
        final storage = MemoryProjectStorage();
        final manager = ProjectStateManager(storage: storage);
        await manager.load();
        final screenId = manager.selectedScreen.id;
        final root = manager.selectedScreen.widgetTree.rootNodes.single;
        final added = manager.addWidget(
          WidgetKind.textButton,
          parentWidgetId: root.id,
        );
        manager.renameScreen(screenId, 'Dashboard');
        await manager.save();
        manager.dispose();

        final restored = ProjectStateManager(storage: storage);
        await restored.load();
        expect(restored.selectedScreen.id, screenId);
        expect(restored.selectedScreen.name, 'Dashboard');
        expect(
          restored.selectedScreen.widgetTree.nodeById(added.id),
          isNotNull,
        );
        restored.dispose();
      },
    );

    test('duplicates and deletes widget subtrees with fresh IDs', () async {
      final manager = ProjectStateManager(storage: MemoryProjectStorage());
      await manager.load();
      final original = manager.selectedScreen.widgetTree
          .childrenOf(manager.selectedScreen.widgetTree.rootNodes.single.id)
          .last;

      manager.duplicateWidget(original.id);
      final duplicate = manager.selectedWidget!;
      expect(duplicate.id, isNot(original.id));
      expect(duplicate.parentWidgetId, original.parentWidgetId);
      expect(
        manager.selectedScreen.widgetTree.childrenOf(duplicate.id).length,
        manager.selectedScreen.widgetTree.childrenOf(original.id).length,
      );

      manager.removeWidget(duplicate.id);
      expect(manager.selectedScreen.widgetTree.nodeById(duplicate.id), isNull);
      manager.dispose();
    });

    test('manages app and screen identities through duplication', () async {
      final manager = ProjectStateManager(storage: MemoryProjectStorage());
      await manager.load();
      final originalAppId = manager.activeApp.id;
      final originalScreenId = manager.selectedScreen.id;

      manager.duplicateScreen(originalScreenId);
      final screenCopy = manager.selectedScreen;
      expect(screenCopy.id, isNot(originalScreenId));
      expect(
        screenCopy.widgetTree.nodes.map((node) => node.id).toSet().length,
        screenCopy.widgetTree.nodes.length,
      );

      manager.createApp(name: 'Travel App');
      expect(manager.activeApp.name, 'Travel App');
      manager.duplicateApp(manager.activeApp.id);
      expect(manager.activeApp.name, 'Travel App copy');
      manager.deleteApp(manager.activeApp.id);
      expect(manager.activeApp.name, 'Travel App');
      expect(
        manager.projects.apps.any((app) => app.id == originalAppId),
        isTrue,
      );
      manager.dispose();
    });

    test(
      'generator emits source for all screens and serializable project data',
      () {
        final original = AppModel.starter();
        final targetScreen = original.screens[1];
        final initialScreen = original.initialScreen;
        final initialTree = initialScreen.widgetTree;
        final button = initialTree.nodes.firstWhere(
          (node) => node.kind == WidgetKind.textButton,
        );
        final linkedTree = WidgetTree(
          nodes: [
            for (final node in initialTree.nodes)
              if (node.id == button.id)
                node.copyWith(
                  config: TextButtonConfig(
                    label: 'Go to second',
                    navigationScreenId: targetScreen.id,
                  ),
                )
              else
                node,
          ],
          configs: initialTree.configs,
        );
        final app = original.copyWith(
          screens: [
            for (final screen in original.screens)
              screen.id == initialScreen.id
                  ? screen.copyWith(widgetTree: linkedTree)
                  : screen,
          ],
        );
        final files = const SourceGenerator().generate(app);

        expect(files.keys, contains('lib/main.dart'));
        expect(files.keys, contains('lib/screens/1st_splash_screen.dart'));
        expect(files.keys, contains('.gus/project.json'));
        expect(files.keys, contains('pubspec.yaml'));
        expect(files['lib/main.dart'], contains('MaterialApp'));
        expect(files['lib/main.dart'], contains(targetScreen.routeName));
        expect(
          files['lib/screens/1st_splash_screen.dart'],
          contains('TextButton'),
        );
        expect(
          files['lib/screens/1st_splash_screen.dart'],
          contains('pushNamed'),
        );
      },
    );

    test(
      'folder exporter writes generated files beneath the chosen folder',
      () async {
        final temporaryDirectory = await Directory.systemTemp.createTemp(
          'gus-project-export-',
        );
        addTearDown(() => temporaryDirectory.delete(recursive: true));

        await writeSourceFiles(temporaryDirectory.path, const {
          'lib/main.dart': 'void main() {}',
        });

        expect(
          await File(
            '${temporaryDirectory.path}${Platform.pathSeparator}lib'
            '${Platform.pathSeparator}main.dart',
          ).readAsString(),
          'void main() {}',
        );
        await expectLater(
          writeSourceFiles(temporaryDirectory.path, const {
            '../escape.dart': 'x',
          }),
          throwsArgumentError,
        );
      },
    );
  });
}

String appsToJson(AppModel app) =>
    AppsModel(apps: [app], activeAppId: app.id).encode();
