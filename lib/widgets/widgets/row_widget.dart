part of '../phone_preview.dart';
class RowWidget extends StatelessWidget {
  const RowWidget({
    required this.config,
    required this.children,
    super.key,
  });

  final RowConfig config;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: _mainAxis(config.mainAxisAlignment),
    crossAxisAlignment: _crossAxis(config.crossAxisAlignment),
    mainAxisSize: _mainAxisSize(config.mainAxisSize),
    textDirection: _textDirection(config.textDirection),
    verticalDirection: _verticalDirection(config.verticalDirection),
    textBaseline: _textBaseline(config.textBaseline),
    spacing: config.spacing,
    children: children,
  );
}
