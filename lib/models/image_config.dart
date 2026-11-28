part of 'widget_config.dart';


class ImageConfig extends WidgetConfig {
  const ImageConfig({
    this.source = '',
    this.fit = 'contain',
    this.width = 190,
    this.height = 184,
  });

  final String source;
  final String fit;
  final double width;
  final double height;

  @override
  WidgetKind get kind => WidgetKind.image;

  factory ImageConfig.fromJson(Map<String, dynamic> json) => ImageConfig(
    source: json['source'] as String? ?? '',
    fit: json['fit'] as String? ?? 'contain',
    width: (json['width'] as num?)?.toDouble() ?? 190,
    height: (json['height'] as num?)?.toDouble() ?? 184,
  );

  factory ImageConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! ImageConfig) {
      throw const FormatException('Expected Image code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'source': source,
    'fit': fit,
    'width': width,
    'height': height,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) {
    final image = source.isEmpty
        ? 'SizedBox(width: $width, height: $height, '
              'child: const Icon(Icons.image_outlined))'
        : source.startsWith('assets/')
        ? 'Image.asset(${jsonEncode(source)}, fit: BoxFit.$fit, width: $width, height: $height)'
        : 'Image.network(${jsonEncode(source)}, fit: BoxFit.$fit, width: $width, height: $height)';
    return _taggedCode(image);
  }
}
