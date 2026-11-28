part of 'widget_config.dart';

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

