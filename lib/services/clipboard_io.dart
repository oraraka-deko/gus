import 'dart:convert';
import 'dart:io';

import 'package:gus/models/widgets/widget_model.dart' show createModelId;
import 'package:pasteboard/pasteboard.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String?> clipboardReadAndWriteFiles(List<String>? fpath) async {
  if (fpath != null) {
    await Pasteboard.writeFiles(fpath);
    return null;
  }

  final files = await Pasteboard.files();
  if (files.isNotEmpty) {
    return await _imageDataUriForPath(files.first) ?? files.first;
  }

  final imagePath = await clipboardReadImages();
  if (imagePath != null) {
    return await _imageDataUriForPath(imagePath) ?? imagePath;
  }

  final text = await Pasteboard.text;
  if (text == null) return null;
  var trimmedText = text.trim();
  if (trimmedText.length >= 2 &&
      trimmedText.startsWith('"') &&
      trimmedText.endsWith('"')) {
    trimmedText = trimmedText.substring(1, trimmedText.length - 1);
  }
  return await _imageDataUriForPath(trimmedText) ?? trimmedText;
}

Future<String?> clipboardReadImages() async {
  final imageBytes = await Pasteboard.image;
  if (imageBytes == null) return null;

  final supportDirectory = await getApplicationSupportDirectory();
  final imageDirectory = Directory(
    p.join(supportDirectory.path, 'imageclipboard'),
  );
  await imageDirectory.create(recursive: true);

  final imageFile = File(p.join(imageDirectory.path, '${createModelId()}.png'));
  await imageFile.writeAsBytes(imageBytes, flush: true);
  return imageFile.path;
}

Future<String?> _imageDataUriForPath(String path) async {
  final filePath = _filePathFromClipboard(path);
  final extension = p.extension(filePath).toLowerCase();
  final mimeType = switch (extension) {
    '.png' => 'image/png',
    '.jpg' || '.jpeg' => 'image/jpeg',
    '.gif' => 'image/gif',
    '.webp' => 'image/webp',
    '.bmp' => 'image/bmp',
    '.svg' => 'image/svg+xml',
    _ => null,
  };
  if (mimeType == null) return null;

  final file = File(filePath);
  if (!await file.exists()) return null;
  final bytes = await file.readAsBytes();
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

String _filePathFromClipboard(String value) {
  final uri = Uri.tryParse(value);
  return uri?.scheme == 'file' ? uri!.toFilePath() : value;
}
