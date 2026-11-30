part of '../phone_preview.dart';

class ImageWidget extends StatelessWidget{
  final ImageConfig config;
  const ImageWidget({required this.config,super.key});


  @override
  Widget build(BuildContext context) {
   
    if (config.source.isEmpty) {
      return SizedBox(
        width: config.width,
        height: config.height,
        child: const CustomPaint(painter: _FoodPainter()),
      );
    }

    final frameBuilder = config.frameBuilder == 'fadeIn'
        ? (
            BuildContext context,
            Widget child,
            int? frame,
            bool wasSynchronouslyLoaded,
          ) => AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: child,
          )
        : null;
    final loadingBuilder = config.loadingBuilder == 'progress'
        ? (BuildContext context, Widget child, ImageChunkEvent? progress) =>
              progress == null
              ? child
              : const Center(child: CircularProgressIndicator())
        : null;
    final ImageErrorWidgetBuilder errorBuilder = switch (config.errorBuilder) {
      'icon' => (_, _, _) => const Icon(Icons.broken_image_outlined),
      'none' => (_, _, _) => const SizedBox.shrink(),
      _ => (_, _, _) => const _ImagePlaceholder(),
    };
    final sourceUri = Uri.tryParse(config.source);
    final isNetworkImage =
        sourceUri?.scheme == 'http' || sourceUri?.scheme == 'https';
    final semanticLabel = config.semanticLabel.isEmpty
        ? null
        : config.semanticLabel;
    final color = _optionalColor(config.color);
    final opacity = AlwaysStoppedAnimation<double>(
      config.opacity.clamp(0, 1).toDouble(),
    );
    final colorBlendMode = _optionalBlendMode(config.colorBlendMode);
    final fit = _boxFit(config.fit);
    final alignment = _alignment(config.alignment);
    final repeat = _imageRepeat(config.repeat);
    final centerSlice = config.centerSlice.length == 4
        ? Rect.fromLTRB(
            config.centerSlice[0],
            config.centerSlice[1],
            config.centerSlice[2],
            config.centerSlice[3],
          )
        : null;
    final filterQuality = _filterQuality(config.filterQuality);
    final cacheWidth = config.cacheWidth > 0 ? config.cacheWidth : null;
    final cacheHeight = config.cacheHeight > 0 ? config.cacheHeight : null;

    if (isNetworkImage) {
      return Image.network(
        config.source,
        scale: config.scale,
        frameBuilder: frameBuilder,
        loadingBuilder: loadingBuilder,
        errorBuilder: errorBuilder,
        semanticLabel: semanticLabel,
        excludeFromSemantics: config.excludeFromSemantics,
        width: config.width,
        height: config.height,
        color: color,
        opacity: opacity,
        colorBlendMode: colorBlendMode,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
        centerSlice: centerSlice,
        matchTextDirection: config.matchTextDirection,
        gaplessPlayback: config.gaplessPlayback,
        filterQuality: filterQuality,
        isAntiAlias: config.isAntiAlias,
        headers: config.headers.isEmpty ? null : config.headers,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        useLogicalCacheSize: config.useLogicalCacheSize,
        webHtmlElementStrategy: _webHtmlElementStrategy(
          config.webHtmlElementStrategy,
        ),
      );
    }

    final ImageProvider<Object>? imageProvider;
    if (config.source.startsWith('assets/')) {
      imageProvider = ExactAssetImage(config.source, scale: config.scale);
    } else if (config.source.startsWith('data:image/')) {
      final separator = config.source.indexOf(',');
      if (separator < 0) return const _ImagePlaceholder();
      try {
        imageProvider = MemoryImage(
          base64Decode(config.source.substring(separator + 1)),
          scale: config.scale,
        );
      } on FormatException {
        return const _ImagePlaceholder();
      }
    } else {
      final filePath = sourceUri?.scheme == 'file'
          ? sourceUri!.toFilePath()
          : config.source;
      imageProvider = localImageProvider(filePath, scale: config.scale);
    }
    if (imageProvider == null) return const _ImagePlaceholder();

    return Image(
      image: ResizeImage.resizeIfNeeded(
        cacheWidth,
        cacheHeight,
        imageProvider,
        useLogicalSize: config.useLogicalCacheSize,
      ),
      frameBuilder: frameBuilder,
      loadingBuilder: loadingBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: config.excludeFromSemantics,
      width: config.width,
      height: config.height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: config.matchTextDirection,
      gaplessPlayback: config.gaplessPlayback,
      filterQuality: filterQuality,
      isAntiAlias: config.isAntiAlias,
    );
  }

  }


class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 190,
    height: 140,
    child: Icon(Icons.broken_image_outlined, color: Colors.white70, size: 42),
  );
}

class _FoodPainter extends CustomPainter {
  const _FoodPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 190;
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()..isAntiAlias = true;
    paint.color = const Color(0xFFFFC900);
    final drink = Path()
      ..moveTo(126, 46)
      ..lineTo(167, 46)
      ..lineTo(159, 97)
      ..quadraticBezierTo(157, 111, 145, 117)
      ..quadraticBezierTo(133, 111, 131, 98)
      ..close();
    canvas.drawPath(drink, paint);
    paint.color = const Color(0xFFFFE25A);
    canvas.drawOval(const Rect.fromLTWH(128, 43, 38, 9), paint);
    paint.color = const Color(0xFFDBE5F8);
    paint.strokeWidth = 3;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(145, 115), const Offset(141, 156), paint);
    canvas.drawOval(const Rect.fromLTWH(128, 154, 28, 5), paint);
    paint.color = const Color(0xFFE83E57);
    paint.strokeWidth = 5;
    canvas.drawLine(const Offset(154, 44), const Offset(175, 27), paint);
    paint.color = const Color(0xFFFC8A19);
    canvas.drawCircle(const Offset(128, 42), 9, paint);
    paint.color = const Color(0xFFF4F6F8);
    final bowl = Path()
      ..moveTo(33, 99)
      ..lineTo(115, 99)
      ..quadraticBezierTo(111, 137, 79, 145)
      ..quadraticBezierTo(46, 143, 33, 99);
    canvas.drawPath(bowl, paint);
    paint.color = const Color(0xFFD8DEE8);
    canvas.drawOval(const Rect.fromLTWH(33, 94, 83, 16), paint);
    paint.color = const Color(0xFFF7F8FA);
    canvas.drawOval(const Rect.fromLTWH(33, 94, 83, 11), paint);
    _leaf(canvas, const Offset(48, 77), -0.5, const Color(0xFF73C82B), 25, 16);
    _leaf(canvas, const Offset(66, 63), 0.65, const Color(0xFF319E37), 25, 17);
    _leaf(canvas, const Offset(82, 77), -0.2, const Color(0xFF58B72B), 27, 18);
    _leaf(canvas, const Offset(100, 58), 0.8, const Color(0xFF6AC629), 24, 17);
    _leaf(
      canvas,
      const Offset(114, 73),
      -0.85,
      const Color(0xFF389B34),
      25,
      18,
    );
    _leaf(canvas, const Offset(71, 87), -0.4, const Color(0xFF208B32), 23, 18);
    _leaf(canvas, const Offset(97, 91), 0.7, const Color(0xFF3BA73A), 23, 19);
    _leaf(canvas, const Offset(127, 28), 1.1, const Color(0xFF46A832), 27, 18);
    paint.color = const Color(0xFFB5DE48);
    paint.strokeWidth = 2;
    canvas.drawLine(const Offset(39, 77), const Offset(57, 78), paint);
    canvas.drawLine(const Offset(57, 61), const Offset(73, 68), paint);
    canvas.drawLine(const Offset(89, 77), const Offset(106, 74), paint);
    canvas.drawLine(const Offset(100, 58), const Offset(115, 53), paint);
    canvas.drawLine(const Offset(117, 74), const Offset(131, 64), paint);
    paint.color = const Color(0xFFFFC400);
    canvas.drawCircle(const Offset(27, 84), 8, paint);
    canvas.drawCircle(const Offset(99, 59), 8, paint);
    paint.color = const Color(0xFFFF8420);
    canvas.drawCircle(const Offset(73, 53), 8, paint);
    _leaf(canvas, const Offset(70, 38), 0.2, const Color(0xFFE54843), 15, 23);
    _leaf(canvas, const Offset(58, 95), 0.4, const Color(0xFFE54843), 14, 22);
    paint.color = const Color(0xFFFFE646);
    canvas.drawCircle(const Offset(91, 60), 8, paint);
    paint.color = const Color(0xFF6DAF2D);
    canvas.drawCircle(const Offset(87, 87), 4, paint);
    canvas.drawCircle(const Offset(104, 96), 4, paint);
    canvas.drawCircle(const Offset(123, 51), 3, paint);
    canvas.restore();
  }

  void _leaf(
    Canvas canvas,
    Offset center,
    double rotation,
    Color color,
    double width,
    double height,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
