import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/widget_config.dart';
import '../models/widget_model.dart';
import 'editor_drag_data.dart';
import 'editor_theme.dart';
import 'local_image_provider.dart';

class PhonePreview extends StatelessWidget {
  const PhonePreview({
    required this.tree,
    required this.appName,
    required this.screenName,
    required this.isRunMode,
    required this.selectedWidgetId,
    required this.hoveredWidgetId,
    required this.onSelectWidget,
    required this.onHoverWidget,
    required this.onDropWidget,
    super.key,
  });

  final WidgetTree tree;
  final String appName;
  final String screenName;
  final bool isRunMode;
  final String? selectedWidgetId;
  final String? hoveredWidgetId;
  final ValueChanged<String> onSelectWidget;
  final ValueChanged<String?> onHoverWidget;
  final void Function(EditorDragData data, String parentId) onDropWidget;

  @override
  Widget build(BuildContext context) {
    final background = _parseColor(
      tree.configs['backgroundColor'] as String? ?? 'FF3D59E8',
    );
    final roots = tree.rootNodes.where((node) => node.isVisible).toList();
    final content = roots.isEmpty
        ? Center(
            child: Text(
              isRunMode
                  ? 'This screen has no widgets yet'
                  : 'Drop a widget here',
            ),
          )
        : Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: isRunMode ? 0 : 90),
              child: _buildNode(roots.first, interactive: !isRunMode),
            ),
          );
    return MaterialApp(
      key: const ValueKey('run-preview-app'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: EditorColors.accent),
        useMaterial3: true,
      ),
      home: Scaffold(
        key: const ValueKey('run-preview-scaffold'),
        appBar: AppBar(title: Text(screenName)),
        drawer: _PreviewDrawer(appName: appName),
        body: SizedBox.expand(
          child: ColoredBox(color: background, child: content),
        ),
      ),
    );
  }

  Widget _buildNode(WidgetModel model, {required bool interactive}) {
    final children = tree
        .childrenOf(model.id)
        .where((child) => child.isVisible)
        .map((child) => _buildNode(child, interactive: interactive))
        .toList();
    final config = model.config;
    late final Widget content;
    switch (config) {
      case RowConfig():
        content = Row(
          mainAxisAlignment: _mainAxis(config.mainAxisAlignment),
          crossAxisAlignment: _crossAxis(config.crossAxisAlignment),
          mainAxisSize: _mainAxisSize(config.mainAxisSize),
          children: children,
        );
      case ColumnConfig():
        final spacedChildren = <Widget>[];
        for (var index = 0; index < children.length; index++) {
          spacedChildren.add(children[index]);
        }
        content = Column(
          mainAxisAlignment: _mainAxis(config.mainAxisAlignment),
          crossAxisAlignment: _crossAxis(config.crossAxisAlignment),
          mainAxisSize: _mainAxisSize(config.mainAxisSize),
          children: spacedChildren,
        );
      case ImageConfig():
        content = _buildImage(config);
      case TextConfig():
        content = Text(
          config.data,
          textAlign: _textAlign(config.textAlign),
          style: TextStyle(
            color: _parseColor(config.color),
            fontSize: config.fontSize,
            fontWeight: _fontWeight(config.fontWeight),
          ),
        );
      case TextButtonConfig():
        content = SizedBox(
          width: 150,
          height: 40,
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: EditorColors.accent,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Text(config.label),
          ),
        );
      case EditableTextConfig():
        content = SizedBox(
          width: 220,
          child: TextFormField(
            key: ValueKey('${model.id}-${config.initialText}'),
            initialValue: config.initialText,
            maxLines: config.maxLines,
            obscureText: config.obscureText,
            decoration: InputDecoration(hintText: config.hintText),
          ),
        );
      case ListViewConfig():
        content = SizedBox(
          width: 250,
          height: 300,
          child: ListView(
            scrollDirection: config.scrollDirection == 'horizontal'
                ? Axis.horizontal
                : Axis.vertical,
            reverse: config.reverse,
            padding: EdgeInsets.all(config.padding),
            shrinkWrap: config.shrinkWrap,
            children: children,
          ),
        );
    }
    if (!interactive) return content;
    return _WidgetDropTarget(
      model: model,
      isSelected: selectedWidgetId == model.id,
      isHovered: hoveredWidgetId == model.id,
      onSelect: () => onSelectWidget(model.id),
      onHover: onHoverWidget,
      onDrop: (data) => onDropWidget(data, model.id),
      child: content,
    );
  }

  Widget _buildImage(ImageConfig config) {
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

  static Color? _optionalColor(String value) {
    if (value.isEmpty) return null;
    final hex = value.replaceFirst('#', '');
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(hex)) {
      return null;
    }
    return Color(int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16));
  }

  static BlendMode? _optionalBlendMode(String value) {
    if (value.isEmpty) return null;
    for (final mode in BlendMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  static AlignmentGeometry _alignment(String value) => switch (value) {
    'topLeft' => Alignment.topLeft,
    'topCenter' => Alignment.topCenter,
    'topRight' => Alignment.topRight,
    'centerLeft' => Alignment.centerLeft,
    'centerRight' => Alignment.centerRight,
    'bottomLeft' => Alignment.bottomLeft,
    'bottomCenter' => Alignment.bottomCenter,
    'bottomRight' => Alignment.bottomRight,
    'topStart' => AlignmentDirectional.topStart,
    'topEnd' => AlignmentDirectional.topEnd,
    'centerStart' => AlignmentDirectional.centerStart,
    'centerEnd' => AlignmentDirectional.centerEnd,
    'bottomStart' => AlignmentDirectional.bottomStart,
    'bottomEnd' => AlignmentDirectional.bottomEnd,
    _ => Alignment.center,
  };

  static ImageRepeat _imageRepeat(String value) => switch (value) {
    'repeat' => ImageRepeat.repeat,
    'repeatX' => ImageRepeat.repeatX,
    'repeatY' => ImageRepeat.repeatY,
    _ => ImageRepeat.noRepeat,
  };

  static FilterQuality _filterQuality(String value) => switch (value) {
    'none' => FilterQuality.none,
    'low' => FilterQuality.low,
    'high' => FilterQuality.high,
    _ => FilterQuality.medium,
  };

  static WebHtmlElementStrategy _webHtmlElementStrategy(String value) =>
      switch (value) {
        'fallback' => WebHtmlElementStrategy.fallback,
        'prefer' => WebHtmlElementStrategy.prefer,
        _ => WebHtmlElementStrategy.never,
      };

  static MainAxisAlignment _mainAxis(String value) => switch (value) {
    'start' => MainAxisAlignment.start,
    'end' => MainAxisAlignment.end,
    'center' => MainAxisAlignment.center,
    'spaceBetween' => MainAxisAlignment.spaceBetween,
    'spaceAround' => MainAxisAlignment.spaceAround,
    _ => MainAxisAlignment.spaceEvenly,
  };

  static CrossAxisAlignment _crossAxis(String value) => switch (value) {
    'start' => CrossAxisAlignment.start,
    'end' => CrossAxisAlignment.end,
    'stretch' => CrossAxisAlignment.stretch,
    _ => CrossAxisAlignment.center,
  };

  static MainAxisSize _mainAxisSize(String value) =>
      value == 'min' ? MainAxisSize.min : MainAxisSize.max;

  static BoxFit _boxFit(String value) => switch (value) {
    'cover' => BoxFit.cover,
    'fill' => BoxFit.fill,
    'fitWidth' => BoxFit.fitWidth,
    'fitHeight' => BoxFit.fitHeight,
    'none' => BoxFit.none,
    'scaleDown' => BoxFit.scaleDown,
    _ => BoxFit.contain,
  };

  static TextAlign _textAlign(String value) => switch (value) {
    'left' => TextAlign.left,
    'right' => TextAlign.right,
    'start' => TextAlign.start,
    'end' => TextAlign.end,
    'justify' => TextAlign.justify,
    _ => TextAlign.center,
  };

  static FontWeight _fontWeight(String value) => switch (value) {
    'bold' => FontWeight.bold,
    'w100' => FontWeight.w100,
    'w200' => FontWeight.w200,
    'w300' => FontWeight.w300,
    'w500' => FontWeight.w500,
    'w600' => FontWeight.w600,
    'w700' => FontWeight.w700,
    'w800' => FontWeight.w800,
    'w900' => FontWeight.w900,
    _ => FontWeight.normal,
  };

  static Color _parseColor(String value) {
    final hex = value.replaceFirst('#', '');
    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    return Color(int.tryParse(normalized, radix: 16) ?? 0xFF3D59E8);
  }
}

class _PreviewDrawer extends StatelessWidget {
  const _PreviewDrawer({required this.appName});

  final String appName;

  @override
  Widget build(BuildContext context) {
    void closeDrawer() => Navigator.of(context).pop();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(appName),
              accountEmail: const Text('App preview'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.widgets_outlined),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Preview Home'),
              selected: true,
              onTap: closeDrawer,
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: closeDrawer,
            ),
          ],
        ),
      ),
    );
  }
}

class _WidgetDropTarget extends StatelessWidget {
  const _WidgetDropTarget({
    required this.model,
    required this.isSelected,
    required this.isHovered,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    required this.child,
  });

  final WidgetModel model;
  final bool isSelected;
  final bool isHovered;
  final VoidCallback onSelect;
  final ValueChanged<String?> onHover;
  final ValueChanged<EditorDragData> onDrop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DragTarget<EditorDragData>(
      key: ValueKey('widget-drop-${model.id}'),
      hitTestBehavior: HitTestBehavior.translucent,
      onWillAcceptWithDetails: (details) => model.supportsChildren,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, rejected) {
        final highlighted = isSelected || isHovered || candidates.isNotEmpty;
        return MouseRegion(
          onEnter: (_) => onHover(model.id),
          onExit: (_) => onHover(null),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onSelect,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              decoration: BoxDecoration(
                border: highlighted
                    ? Border.all(color: EditorColors.selection, width: 1.5)
                    : null,
              ),
              child: child,
            ),
          ),
        );
      },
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
