import 'dart:io';

Future<void> writeSourceFiles(
  String folderPath,
  Map<String, String> files,
) async {
  final root = Directory(folderPath);
  await root.create(recursive: true);
  final rootPath = root.absolute.path;
  for (final entry in files.entries) {
    final segments = entry.key.split(RegExp(r'[/\\]'));
    if (segments.any((segment) => segment.isEmpty || segment == '..')) {
      throw ArgumentError.value(entry.key, 'filePath', 'Unsafe output path');
    }
    final file = File(
      '$rootPath${Platform.pathSeparator}${segments.join(Platform.pathSeparator)}',
    );
    await file.parent.create(recursive: true);
    await file.writeAsString(entry.value, flush: true);
  }
}
