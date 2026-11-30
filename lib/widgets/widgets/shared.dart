part of '../phone_preview.dart';

   Color? _optionalColor(String value) {
    if (value.isEmpty) return null;
    final hex = value.replaceFirst('#', '');
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(hex)) {
      return null;
    }
    return Color(int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16));
  }

   BlendMode? _optionalBlendMode(String value) {
    if (value.isEmpty) return null;
    for (final mode in BlendMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

   AlignmentGeometry _alignment(String value) => switch (value) {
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

   ImageRepeat _imageRepeat(String value) => switch (value) {
    'repeat' => ImageRepeat.repeat,
    'repeatX' => ImageRepeat.repeatX,
    'repeatY' => ImageRepeat.repeatY,
    _ => ImageRepeat.noRepeat,
  };

   FilterQuality _filterQuality(String value) => switch (value) {
    'none' => FilterQuality.none,
    'low' => FilterQuality.low,
    'high' => FilterQuality.high,
    _ => FilterQuality.medium,
  };

   WebHtmlElementStrategy _webHtmlElementStrategy(String value) =>
      switch (value) {
        'fallback' => WebHtmlElementStrategy.fallback,
        'prefer' => WebHtmlElementStrategy.prefer,
        _ => WebHtmlElementStrategy.never,
      };

   MainAxisAlignment _mainAxis(String value) => switch (value) {
    'start' => MainAxisAlignment.start,
    'end' => MainAxisAlignment.end,
    'center' => MainAxisAlignment.center,
    'spaceBetween' => MainAxisAlignment.spaceBetween,
    'spaceAround' => MainAxisAlignment.spaceAround,
    _ => MainAxisAlignment.spaceEvenly,
  };

   CrossAxisAlignment _crossAxis(String value) => switch (value) {
    'start' => CrossAxisAlignment.start,
    'end' => CrossAxisAlignment.end,
    'baseline' => CrossAxisAlignment.baseline,
    'stretch' => CrossAxisAlignment.stretch,
    _ => CrossAxisAlignment.center,
  };

   TextDirection _textDirection(String value) =>
      value == 'rtl' ? TextDirection.rtl : TextDirection.ltr;

   VerticalDirection _verticalDirection(String value) =>
      value == 'down' ? VerticalDirection.down : VerticalDirection.up;

   TextBaseline _textBaseline(String value) =>
      value == 'ideographic'
          ? TextBaseline.ideographic
          : TextBaseline.alphabetic;

   MainAxisSize _mainAxisSize(String value) =>
      value == 'min' ? MainAxisSize.min : MainAxisSize.max;

   BoxFit _boxFit(String value) => switch (value) {
    'cover' => BoxFit.cover,
    'fill' => BoxFit.fill,
    'fitWidth' => BoxFit.fitWidth,
    'fitHeight' => BoxFit.fitHeight,
    'none' => BoxFit.none,
    'scaleDown' => BoxFit.scaleDown,
    _ => BoxFit.contain,
  };

   TextAlign _textAlign(String value) => switch (value) {
    'left' => TextAlign.left,
    'right' => TextAlign.right,
    'start' => TextAlign.start,
    'end' => TextAlign.end,
    'justify' => TextAlign.justify,
    _ => TextAlign.center,
  };

   FontWeight _fontWeight(String value) => switch (value) {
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

   Color _parseColor(String value) {
    final hex = value.replaceFirst('#', '');
    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    return Color(int.tryParse(normalized, radix: 16) ?? 0xFF3D59E8);
  }