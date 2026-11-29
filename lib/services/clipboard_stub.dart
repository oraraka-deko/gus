import 'package:flutter/services.dart';

Future<String?> clipboardReadAndWriteFiles(List<String>? fpath) async {
  if (fpath != null) {
    throw UnsupportedError('Writing files to the clipboard is unavailable.');
  }
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text;
}
