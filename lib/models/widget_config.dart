import 'dart:convert';

enum WidgetKind { row, column, image, textButton, text, editableText, listView }

abstract class WidgetConfig {
  const WidgetConfig();

  WidgetKind get kind;
  Map<String, dynamic> toJson();
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  });

  static WidgetConfig fromJson(Map<String, dynamic> json) {
    final kind = WidgetKind.values.byName(json['kind'] as String);
    return switch (kind) {
      WidgetKind.row => RowConfig.fromJson(json),
      WidgetKind.column => ColumnConfig.fromJson(json),
      WidgetKind.image => ImageConfig.fromJson(json),
      WidgetKind.textButton => TextButtonConfig.fromJson(json),
      WidgetKind.text => TextConfig.fromJson(json),
      WidgetKind.editableText => EditableTextConfig.fromJson(json),
      WidgetKind.listView => ListViewConfig.fromJson(json),
    };
  }

  static WidgetConfig fromCode(String code) {
    final json = _decodeTaggedJson(code, 'GUS_CONFIG');
    return fromJson(json);
  }

  String _taggedCode(String expression) =>
      '$expression /*GUS_CONFIG:${_encodeTaggedJson(toJson())}*/';
}

class RowConfig extends WidgetConfig {
  const RowConfig({
    this.mainAxisAlignment = 'center',
    this.crossAxisAlignment = 'center',
    this.mainAxisSize = 'max',
    this.padding = 0,
  });
  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final String mainAxisSize;
  final double padding;

  @override
  WidgetKind get kind => WidgetKind.row;

  factory RowConfig.fromJson(Map<String, dynamic> json) => RowConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'center',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    padding: (json['padding'] as num?)?.toDouble() ?? 0,
  );

  factory RowConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! RowConfig) throw const FormatException('Expected Row code');
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'mainAxisAlignment': mainAxisAlignment,
    'crossAxisAlignment': crossAxisAlignment,
    'mainAxisSize': mainAxisSize,
    'padding': padding,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'Padding(padding: EdgeInsets.all($padding), child: Row('
    'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
    'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
    'mainAxisSize: MainAxisSize.$mainAxisSize, '
    'children: [${children.join(', ')}]))',
  );
}

class ColumnConfig extends WidgetConfig {
  const ColumnConfig({
    this.mainAxisAlignment = 'spaceEvenly',
    this.crossAxisAlignment = 'center',
    this.mainAxisSize = 'max',
    this.padding = 16,
    this.spacing = 12,
  });

  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final String mainAxisSize;
  final double padding;
  final double spacing;

  @override
  WidgetKind get kind => WidgetKind.column;

  factory ColumnConfig.fromJson(Map<String, dynamic> json) => ColumnConfig(
    mainAxisAlignment: json['mainAxisAlignment'] as String? ?? 'spaceEvenly',
    crossAxisAlignment: json['crossAxisAlignment'] as String? ?? 'center',
    mainAxisSize: json['mainAxisSize'] as String? ?? 'max',
    padding: (json['padding'] as num?)?.toDouble() ?? 16,
    spacing: (json['spacing'] as num?)?.toDouble() ?? 12,
  );

  factory ColumnConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! ColumnConfig) {
      throw const FormatException('Expected Column code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'mainAxisAlignment': mainAxisAlignment,
    'crossAxisAlignment': crossAxisAlignment,
    'mainAxisSize': mainAxisSize,
    'padding': padding,
    'spacing': spacing,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) {
    final spacedChildren = <String>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0 && spacing > 0) {
        spacedChildren.add('SizedBox(height: $spacing)');
      }
      spacedChildren.add(children[index]);
    }
    return _taggedCode(
      'Padding(padding: EdgeInsets.all($padding), child: Column('
      'mainAxisAlignment: MainAxisAlignment.$mainAxisAlignment, '
      'crossAxisAlignment: CrossAxisAlignment.$crossAxisAlignment, '
      'mainAxisSize: MainAxisSize.$mainAxisSize, '
      'children: [${spacedChildren.join(', ')}]))',
    );
  }
}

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

class TextButtonConfig extends WidgetConfig {
  const TextButtonConfig({
    this.label = 'Next',
    this.onPressedCode,
    this.navigationScreenId,
  });

  final String label;
  final String? onPressedCode;
  final String? navigationScreenId;

  @override
  WidgetKind get kind => WidgetKind.textButton;

  factory TextButtonConfig.fromJson(Map<String, dynamic> json) =>
      TextButtonConfig(
        label: json['label'] as String? ?? 'Next',
        onPressedCode: json['onPressedCode'] as String?,
        navigationScreenId: json['navigationScreenId'] as String?,
      );

  factory TextButtonConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! TextButtonConfig) {
      throw const FormatException('Expected TextButton code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'label': label,
    'onPressedCode': onPressedCode,
    'navigationScreenId': navigationScreenId,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) {
    if (navigationScreenId != null &&
        !screenRoutes.containsKey(navigationScreenId)) {
      throw StateError(
        'No generated route exists for screen ID $navigationScreenId',
      );
    }
    final route = navigationScreenId == null
        ? null
        : screenRoutes[navigationScreenId];
    final handler =
        onPressedCode ??
        (route == null
            ? '() {}'
            : '() => Navigator.of(context).pushNamed(${jsonEncode(route)})');
    return _taggedCode(
      'TextButton(onPressed: $handler, child: Text(${jsonEncode(label)}))',
    );
  }
}

class TextConfig extends WidgetConfig {
  const TextConfig({
    this.data = 'Text',
    this.fontSize = 18,
    this.color = 'FFFFFFFF',
    this.fontWeight = 'normal',
    this.textAlign = 'center',
  });

  final String data;
  final double fontSize;
  final String color;
  final String fontWeight;
  final String textAlign;

  @override
  WidgetKind get kind => WidgetKind.text;

  factory TextConfig.fromJson(Map<String, dynamic> json) => TextConfig(
    data: json['data'] as String? ?? 'Text',
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
    color: json['color'] as String? ?? 'FFFFFFFF',
    fontWeight: json['fontWeight'] as String? ?? 'normal',
    textAlign: json['textAlign'] as String? ?? 'center',
  );

  factory TextConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! TextConfig) {
      throw const FormatException('Expected Text code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'data': data,
    'fontSize': fontSize,
    'color': color,
    'fontWeight': fontWeight,
    'textAlign': textAlign,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'Text(${jsonEncode(data)}, textAlign: TextAlign.$textAlign, '
    'style: TextStyle(fontSize: $fontSize, color: Color(0x$color), '
    'fontWeight: FontWeight.$fontWeight))',
  );
}

class EditableTextConfig extends WidgetConfig {
  const EditableTextConfig({
    this.hintText = 'Enter text',
    this.initialText = '',
    this.maxLines = 1,
    this.obscureText = false,
  });

  final String hintText;
  final String initialText;
  final int maxLines;
  final bool obscureText;

  @override
  WidgetKind get kind => WidgetKind.editableText;

  factory EditableTextConfig.fromJson(Map<String, dynamic> json) =>
      EditableTextConfig(
        hintText: json['hintText'] as String? ?? 'Enter text',
        initialText: json['initialText'] as String? ?? '',
        maxLines: json['maxLines'] as int? ?? 1,
        obscureText: json['obscureText'] as bool? ?? false,
      );

  factory EditableTextConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! EditableTextConfig) {
      throw const FormatException('Expected EditableText code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'hintText': hintText,
    'initialText': initialText,
    'maxLines': maxLines,
    'obscureText': obscureText,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'TextFormField(initialValue: ${jsonEncode(initialText)}, maxLines: $maxLines, '
    'obscureText: $obscureText, decoration: InputDecoration('
    'hintText: ${jsonEncode(hintText)}))',
  );
}

class ListViewConfig extends WidgetConfig {
  const ListViewConfig({
    this.scrollDirection = 'vertical',
    this.reverse = false,
    this.padding = 0,
    this.shrinkWrap = false,
  });

  final String scrollDirection;
  final bool reverse;
  final double padding;
  final bool shrinkWrap;

  @override
  WidgetKind get kind => WidgetKind.listView;

  factory ListViewConfig.fromJson(Map<String, dynamic> json) => ListViewConfig(
    scrollDirection: json['scrollDirection'] as String? ?? 'vertical',
    reverse: json['reverse'] as bool? ?? false,
    padding: (json['padding'] as num?)?.toDouble() ?? 0,
    shrinkWrap: json['shrinkWrap'] as bool? ?? false,
  );

  factory ListViewConfig.fromCode(String code) {
    final config = WidgetConfig.fromCode(code);
    if (config is! ListViewConfig) {
      throw const FormatException('Expected ListView code');
    }
    return config;
  }

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'scrollDirection': scrollDirection,
    'reverse': reverse,
    'padding': padding,
    'shrinkWrap': shrinkWrap,
  };

  @override
  String toCode({
    required List<String> children,
    Map<String, String> screenRoutes = const {},
  }) => _taggedCode(
    'ListView(scrollDirection: Axis.$scrollDirection, reverse: $reverse, '
    'padding: EdgeInsets.all($padding), shrinkWrap: $shrinkWrap, '
    'children: [${children.join(', ')}])',
  );
}

Map<String, dynamic> _decodeTaggedJson(String source, String tag) {
  final match = RegExp('/\\*$tag:([A-Za-z0-9_-]+)\\*/')
      .allMatches(source)
      .lastOrNull;
  if (match == null) throw FormatException('Missing $tag metadata');
  final encoded = match.group(1)!;
  final padding = '=' * ((4 - encoded.length % 4) % 4);
  final decoded = utf8.decode(base64Url.decode('$encoded$padding'));
  final json = jsonDecode(decoded);
  if (json is! Map<String, dynamic>) {
    throw FormatException('Invalid $tag metadata');
  }
  return json;
}

String _encodeTaggedJson(Map<String, dynamic> json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

extension<T> on Iterable<T> {
  T? get lastOrNull {
    if (isEmpty) return null;
    return last;
  }
}
