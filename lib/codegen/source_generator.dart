import 'dart:convert';

import '../models/project_models.dart';
import '../models/widgets/widget_config.dart';

class SourceGenerator {
  const SourceGenerator();

  Map<String, String> generate(AppModel app) {
    final files = <String, String>{};
    final screenClasses = <String, String>{};
    final orderedScreens = app.screens.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final routes = {
      for (final screen in orderedScreens) screen.id: screen.routeName,
    };

    for (final screen in orderedScreens) {
      final className = '${_identifier(screen.name)}Screen';
      final fileName = '${_fileName(screen.name)}_screen.dart';
      screenClasses[screen.id] = className;
      final hasDataImages = screen.widgetTree.nodes.any((node) {
        final config = node.config;
        return config is ImageConfig && config.source.startsWith('data:image/');
      });
      final hasFileImages = screen.widgetTree.nodes.any((node) {
        final config = node.config;
        if (config is! ImageConfig) return false;
        final source = config.source;
        return source.isNotEmpty &&
            !source.startsWith('http://') &&
            !source.startsWith('https://') &&
            !source.startsWith('assets/') &&
            !source.startsWith('data:image/');
      });
      final screenImports = [
        if (hasDataImages) "import 'dart:convert';",
        if (hasFileImages) "import 'dart:io';",
        "import 'package:flutter/material.dart';",
      ].join('\n');
      files['lib/screens/$fileName'] =
          '$screenImports\n\n'
          'class $className extends StatelessWidget {\n'
          '  const $className({super.key});\n\n'
          '  @override\n'
          '  Widget build(BuildContext context) => ${screen.toCode(screenRoutes: routes)};\n'
          '}\n';
    }

    final initial = app.initialScreen;
    final mainImports = [
      for (final screen in orderedScreens)
        "import 'screens/${_fileName(screen.name)}_screen.dart';",
    ].join('\n');
    files['lib/main.dart'] =
        "import 'package:flutter/material.dart';\n"
        '$mainImports\n\n'
        'void main() => runApp(const ${_identifier(app.name)}App());\n\n'
        'class ${_identifier(app.name)}App extends StatelessWidget {\n'
        '  const ${_identifier(app.name)}App({super.key});\n\n'
        '  @override\n'
        '  Widget build(BuildContext context) => MaterialApp(\n'
        '    title: ${_dartString(app.name)},\n'
        '    home: const ${screenClasses[initial.id]}(),\n'
        '    routes: {\n'
        '${[for (final screen in orderedScreens) "      ${_dartString(screen.routeName)}: (context) => const ${screenClasses[screen.id]}(),"].join('\n')}\n'
        '    },\n'
        '  );\n'
        '}\n';
    files['pubspec.yaml'] =
        'name: ${_packageName(app.packageName)}\n'
        'description: Generated Flutter application from GUS.\n'
        'publish_to: none\n'
        'version: 1.0.0+1\n\n'
        'environment:\n'
        '  sdk: ^3.14.0\n\n'
        'dependencies:\n'
        '  flutter:\n'
        '    sdk: flutter\n\n'
        'flutter:\n'
        '  uses-material-design: true\n';
    files['.gus/project.json'] = jsonEncode(app.toJson());
    return Map.unmodifiable(files);
  }

  String _identifier(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '');
    final prefixed = cleaned.isEmpty || RegExp(r'^[0-9]').hasMatch(cleaned)
        ? 'Generated$cleaned'
        : cleaned;
    return '${prefixed[0].toUpperCase()}${prefixed.substring(1)}';
  }

  String _fileName(String value) {
    final cleaned = value
        .trim()
        .replaceAllMapped(
          RegExp(r'[A-Z]'),
          (match) => '_${match.group(0)!.toLowerCase()}',
        )
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '')
        .toLowerCase();
    return cleaned.isEmpty ? 'screen' : cleaned;
  }

  String _packageName(String value) {
    final name = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return name.isEmpty || RegExp(r'^[0-9]').hasMatch(name)
        ? 'generated_app'
        : name;
  }

  String _dartString(String value) =>
      "'${value.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";
}
