import 'dart:math';
part 'rest_config.dart';
part 'enums.dart';

abstract class MethodConfig {
  MethodConfig({
    String? id,
    required this.name,
    this.status = MethodStatus.draft,
    this.isEnabled = true,
    this.isAsync = false,
    this.returnMode = MethodReturnMode.direct,
    this.resultType = 'dynamic',
  }) : id = id ?? _createMethodId();

  final String id;
  final String name;
  final MethodStatus status;
  final bool isEnabled;
  final bool isAsync;
  final MethodReturnMode returnMode;
  final String resultType;

  MethodConfigKind get kind;

  Map<String, dynamic> toJson();

  static MethodConfig fromJson(Map<String, dynamic> json) {
    final kind = MethodConfigKind.values.byName(json['kind'] as String);
    return switch (kind) {
      MethodConfigKind.restRequest => RestMethodConfig.fromJson(json),
      MethodConfigKind.sequence => MethodSequenceConfig.fromJson(json),
    };
  }
}

class MethodBindingConfig {
  MethodBindingConfig({
    String? id,
    required this.trigger,
    required this.method,
    this.isEnabled = true,
    this.callerIsAsync = false,
    this.awaitResult = false,
  }) : id = id ?? _createMethodId() {
    if (awaitResult && !callerIsAsync) {
      throw ArgumentError('An async caller is required to await a method');
    }
  }

  final String id;
  final MethodTrigger trigger;
  final MethodConfig method;
  final bool isEnabled;
  final bool callerIsAsync;
  final bool awaitResult;

  factory MethodBindingConfig.fromJson(Map<String, dynamic> json) {
    final methodJson = _jsonMap(json['method'], 'method');
    return MethodBindingConfig(
      id: json['id'] as String,
      trigger: MethodTrigger.values.byName(json['trigger'] as String),
      method: MethodConfig.fromJson(methodJson),
      isEnabled: json['isEnabled'] as bool? ?? true,
      callerIsAsync: json['callerIsAsync'] as bool? ?? false,
      awaitResult: json['awaitResult'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'trigger': trigger.name,
    'method': method.toJson(),
    'isEnabled': isEnabled,
    'callerIsAsync': callerIsAsync,
    'awaitResult': awaitResult,
  };
}

class MethodSequenceConfig extends MethodConfig {
  MethodSequenceConfig({
    super.id,
    super.name = 'Method sequence',
    super.status,
    super.isEnabled,
    super.isAsync = true,
    super.returnMode = MethodReturnMode.future,
    super.resultType,
    required List<MethodConfig> actions,
    this.mode = MethodSequenceMode.sequential,
    this.awaitResults = true,
    this.stopOnError = true,
  }) : actions = List.unmodifiable(actions);

  final List<MethodConfig> actions;
  final MethodSequenceMode mode;
  final bool awaitResults;
  final bool stopOnError;

  @override
  MethodConfigKind get kind => MethodConfigKind.sequence;

  factory MethodSequenceConfig.fromJson(Map<String, dynamic> json) =>
      MethodSequenceConfig(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Method sequence',
        status: MethodStatus.values.byName(
          json['status'] as String? ?? MethodStatus.draft.name,
        ),
        isEnabled: json['isEnabled'] as bool? ?? true,
        isAsync: json['isAsync'] as bool? ?? true,
        returnMode: MethodReturnMode.values.byName(
          json['returnMode'] as String? ?? MethodReturnMode.future.name,
        ),
        resultType: json['resultType'] as String? ?? 'dynamic',
        actions: [
          for (final action in json['actions'] as List<dynamic>? ?? const [])
            MethodConfig.fromJson(_jsonMap(action, 'actions item')),
        ],
        mode: MethodSequenceMode.values.byName(
          json['mode'] as String? ?? MethodSequenceMode.sequential.name,
        ),
        awaitResults: json['awaitResults'] as bool? ?? true,
        stopOnError: json['stopOnError'] as bool? ?? true,
      );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'id': id,
    'name': name,
    'status': status.name,
    'isEnabled': isEnabled,
    'isAsync': isAsync,
    'returnMode': returnMode.name,
    'resultType': resultType,
    'actions': actions.map((action) => action.toJson()).toList(),
    'mode': mode.name,
    'awaitResults': awaitResults,
    'stopOnError': stopOnError,
  };
}


String _createMethodId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}
Map<String, dynamic> _jsonMap(Object? value, String fieldName) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('$fieldName must be an object');
}