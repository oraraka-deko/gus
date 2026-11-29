import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider<Object> createLocalImageProvider(
  String path, {
  required double scale,
}) => FileImage(File(path), scale: scale);
