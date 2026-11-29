part of 'widget_config.dart';

class ImageConfig extends WidgetConfig {
  const ImageConfig({
    this.source = '',
    this.fit = 'contain',
    this.width = 190,
    this.height = 184,
    this.scale = 1,
    this.semanticLabel = '',
    this.excludeFromSemantics = false,
    this.color = '',
    this.opacity = 1,
    this.colorBlendMode = '',
    this.alignment = 'center',
    this.repeat = 'noRepeat',
    this.centerSlice = const [],
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.filterQuality = 'medium',
    this.isAntiAlias = false,
    this.headers = const {},
    this.cacheWidth = 0,
    this.cacheHeight = 0,
    this.useLogicalCacheSize = false,
    this.webHtmlElementStrategy = 'never',
    this.frameBuilder = 'none',
    this.loadingBuilder = 'none',
    this.errorBuilder = 'placeholder',
  });

  final String source;
  final String fit;
  final double width;
  final double height;
  final double scale;
  final String semanticLabel;
  final bool excludeFromSemantics;
  final String color;
  final double opacity;
  final String colorBlendMode;
  final String alignment;
  final String repeat;
  final List<double> centerSlice;
  final bool matchTextDirection;
  final bool gaplessPlayback;
  final String filterQuality;
  final bool isAntiAlias;
  final Map<String, String> headers;
  final int cacheWidth;
  final int cacheHeight;
  final bool useLogicalCacheSize;
  final String webHtmlElementStrategy;
  final String frameBuilder;
  final String loadingBuilder;
  final String errorBuilder;

  ImageConfig copyWith({
    String? source,
    String? fit,
    double? width,
    double? height,
    double? scale,
    String? semanticLabel,
    bool? excludeFromSemantics,
    String? color,
    double? opacity,
    String? colorBlendMode,
    String? alignment,
    String? repeat,
    List<double>? centerSlice,
    bool? matchTextDirection,
    bool? gaplessPlayback,
    String? filterQuality,
    bool? isAntiAlias,
    Map<String, String>? headers,
    int? cacheWidth,
    int? cacheHeight,
    bool? useLogicalCacheSize,
    String? webHtmlElementStrategy,
    String? frameBuilder,
    String? loadingBuilder,
    String? errorBuilder,
  }) => ImageConfig(
    source: source ?? this.source,
    fit: fit ?? this.fit,
    width: width ?? this.width,
    height: height ?? this.height,
    scale: scale ?? this.scale,
    semanticLabel: semanticLabel ?? this.semanticLabel,
    excludeFromSemantics: excludeFromSemantics ?? this.excludeFromSemantics,
    color: color ?? this.color,
    opacity: opacity ?? this.opacity,
    colorBlendMode: colorBlendMode ?? this.colorBlendMode,
    alignment: alignment ?? this.alignment,
    repeat: repeat ?? this.repeat,
    centerSlice: List.unmodifiable(centerSlice ?? this.centerSlice),
    matchTextDirection: matchTextDirection ?? this.matchTextDirection,
    gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
    filterQuality: filterQuality ?? this.filterQuality,
    isAntiAlias: isAntiAlias ?? this.isAntiAlias,
    headers: Map.unmodifiable(headers ?? this.headers),
    cacheWidth: cacheWidth ?? this.cacheWidth,
    cacheHeight: cacheHeight ?? this.cacheHeight,
    useLogicalCacheSize: useLogicalCacheSize ?? this.useLogicalCacheSize,
    webHtmlElementStrategy:
        webHtmlElementStrategy ?? this.webHtmlElementStrategy,
    frameBuilder: frameBuilder ?? this.frameBuilder,
    loadingBuilder: loadingBuilder ?? this.loadingBuilder,
    errorBuilder: errorBuilder ?? this.errorBuilder,
  );

  @override
  WidgetKind get kind => WidgetKind.image;

  factory ImageConfig.fromJson(Map<String, dynamic> json) => ImageConfig(
    source: json['source'] as String? ?? '',
    fit: json['fit'] as String? ?? 'contain',
    width: (json['width'] as num?)?.toDouble() ?? 190,
    height: (json['height'] as num?)?.toDouble() ?? 184,
    scale: (json['scale'] as num?)?.toDouble() ?? 1,
    semanticLabel: json['semanticLabel'] as String? ?? '',
    excludeFromSemantics: json['excludeFromSemantics'] as bool? ?? false,
    color: json['color'] as String? ?? '',
    opacity: (json['opacity'] as num?)?.toDouble() ?? 1,
    colorBlendMode: json['colorBlendMode'] as String? ?? '',
    alignment: json['alignment'] as String? ?? 'center',
    repeat: json['repeat'] as String? ?? 'noRepeat',
    centerSlice: [
      for (final value in json['centerSlice'] as List<dynamic>? ?? const [])
        (value as num).toDouble(),
    ],
    matchTextDirection: json['matchTextDirection'] as bool? ?? false,
    gaplessPlayback: json['gaplessPlayback'] as bool? ?? false,
    filterQuality: json['filterQuality'] as String? ?? 'medium',
    isAntiAlias: json['isAntiAlias'] as bool? ?? false,
    headers: Map<String, String>.from(
      json['headers'] as Map? ?? const <String, String>{},
    ),
    cacheWidth: json['cacheWidth'] as int? ?? 0,
    cacheHeight: json['cacheHeight'] as int? ?? 0,
    useLogicalCacheSize: json['useLogicalCacheSize'] as bool? ?? false,
    webHtmlElementStrategy:
        json['webHtmlElementStrategy'] as String? ?? 'never',
    frameBuilder: json['frameBuilder'] as String? ?? 'none',
    loadingBuilder: json['loadingBuilder'] as String? ?? 'none',
    errorBuilder: json['errorBuilder'] as String? ?? 'placeholder',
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
    'scale': scale,
    'semanticLabel': semanticLabel,
    'excludeFromSemantics': excludeFromSemantics,
    'color': color,
    'opacity': opacity,
    'colorBlendMode': colorBlendMode,
    'alignment': alignment,
    'repeat': repeat,
    'centerSlice': centerSlice,
    'matchTextDirection': matchTextDirection,
    'gaplessPlayback': gaplessPlayback,
    'filterQuality': filterQuality,
    'isAntiAlias': isAntiAlias,
    'headers': headers,
    'cacheWidth': cacheWidth,
    'cacheHeight': cacheHeight,
    'useLogicalCacheSize': useLogicalCacheSize,
    'webHtmlElementStrategy': webHtmlElementStrategy,
    'frameBuilder': frameBuilder,
    'loadingBuilder': loadingBuilder,
    'errorBuilder': errorBuilder,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) {
    if (source.isEmpty) {
      return _taggedCode(
        'SizedBox(width: $width, height: $height, '
        'child: const Icon(Icons.image_outlined))',
      );
    }

    final namedArguments = <String>[
      'scale: $scale',
      'frameBuilder: ${_frameBuilderCode()}',
      'errorBuilder: ${_errorBuilderCode()}',
      if (semanticLabel.isNotEmpty)
        'semanticLabel: ${jsonEncode(semanticLabel)}',
      'excludeFromSemantics: $excludeFromSemantics',
      'width: $width',
      'height: $height',
      if (_colorCode() case final color?) 'color: $color',
      'opacity: AlwaysStoppedAnimation<double>($opacity)',
      if (colorBlendMode.isNotEmpty)
        'colorBlendMode: BlendMode.$colorBlendMode',
      'fit: BoxFit.$fit',
      'alignment: ${_alignmentCode()}',
      'repeat: ImageRepeat.$repeat',
      if (centerSlice.length == 4)
        'centerSlice: Rect.fromLTRB(${centerSlice.join(', ')})',
      'matchTextDirection: $matchTextDirection',
      'gaplessPlayback: $gaplessPlayback',
      'filterQuality: FilterQuality.$filterQuality',
      'isAntiAlias: $isAntiAlias',
      if (cacheWidth > 0) 'cacheWidth: $cacheWidth',
      if (cacheHeight > 0) 'cacheHeight: $cacheHeight',
      'useLogicalCacheSize: $useLogicalCacheSize',
    ];

    late final String expression;
    if (source.startsWith('http://') || source.startsWith('https://')) {
      expression =
          'Image.network(${jsonEncode(source)}, '
          '${[...namedArguments, 'loadingBuilder: ${_loadingBuilderCode()}', if (headers.isNotEmpty) 'headers: const ${jsonEncode(headers)}', 'webHtmlElementStrategy: '
              'WebHtmlElementStrategy.$webHtmlElementStrategy'].join(', ')})';
    } else if (source.startsWith('assets/')) {
      expression =
          'Image.asset(${jsonEncode(source)}, ${namedArguments.join(', ')})';
    } else if (_isDataUri) {
      expression =
          'Image.memory(base64Decode(${jsonEncode(_dataUriPayload)}), '
          '${namedArguments.join(', ')})';
    } else {
      final uri = Uri.tryParse(source);
      final filePath = uri?.scheme == 'file' ? uri!.toFilePath() : source;
      expression =
          'Image.file(File(${jsonEncode(filePath)}), '
          '${namedArguments.join(', ')})';
    }
    return _taggedCode(expression);
  }

  bool get _isDataUri =>
      source.startsWith('data:image/') && source.contains(',');

  String get _dataUriPayload => source.substring(source.indexOf(',') + 1);

  String? _colorCode() {
    if (color.isEmpty) return null;
    final hex = color.replaceFirst('#', '');
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(hex)) {
      return null;
    }
    return 'Color(0x${hex.length == 6 ? 'FF$hex' : hex})';
  }

  String _alignmentCode() => switch (alignment) {
    'topLeft' => 'Alignment.topLeft',
    'topCenter' => 'Alignment.topCenter',
    'topRight' => 'Alignment.topRight',
    'centerLeft' => 'Alignment.centerLeft',
    'centerRight' => 'Alignment.centerRight',
    'bottomLeft' => 'Alignment.bottomLeft',
    'bottomCenter' => 'Alignment.bottomCenter',
    'bottomRight' => 'Alignment.bottomRight',
    'topStart' => 'AlignmentDirectional.topStart',
    'topEnd' => 'AlignmentDirectional.topEnd',
    'centerStart' => 'AlignmentDirectional.centerStart',
    'centerEnd' => 'AlignmentDirectional.centerEnd',
    'bottomStart' => 'AlignmentDirectional.bottomStart',
    'bottomEnd' => 'AlignmentDirectional.bottomEnd',
    _ => 'Alignment.center',
  };

  String _frameBuilderCode() => frameBuilder == 'fadeIn'
      ? '(context, child, frame, wasSynchronouslyLoaded) => AnimatedOpacity('
            'opacity: frame == null ? 0 : 1, '
            'duration: const Duration(milliseconds: 250), child: child)'
      : 'null';

  String _loadingBuilderCode() => loadingBuilder == 'progress'
      ? '(context, child, progress) => progress == null ? child : '
            'const Center(child: CircularProgressIndicator())'
      : 'null';

  String _errorBuilderCode() => switch (errorBuilder) {
    'icon' =>
      '(context, error, stackTrace) => const Icon(Icons.broken_image_outlined)',
    'none' => '(context, error, stackTrace) => const SizedBox.shrink()',
    _ =>
      '(context, error, stackTrace) => const Center('
          'child: Icon(Icons.broken_image_outlined))',
  };
}
