part of 'method_config.dart';

class RestMethodConfig extends MethodConfig {
  RestMethodConfig({
    super.id,
    String? name,
    super.status,
    super.isEnabled,
    super.isAsync = true,
    super.returnMode = MethodReturnMode.future,
    super.resultType,
    required this.method,
    RestRequestConfig? request,
  }) : request = request ?? RestRequestConfig(),
       super(name: name ?? '${method.name.toUpperCase()} request');

  RestMethodConfig.get({
    String? id,
    String? name,
    MethodStatus status = MethodStatus.draft,
    bool isEnabled = true,
    bool isAsync = true,
    MethodReturnMode returnMode = MethodReturnMode.future,
    String resultType = 'dynamic',
    RestRequestConfig? request,
  }) : this(
         id: id,
         name: name ?? 'GET request',
         status: status,
         isEnabled: isEnabled,
         isAsync: isAsync,
         returnMode: returnMode,
         resultType: resultType,
         method: RestHttpMethod.get,
         request: request,
       );

  RestMethodConfig.post({
    String? id,
    String? name,
    MethodStatus status = MethodStatus.draft,
    bool isEnabled = true,
    bool isAsync = true,
    MethodReturnMode returnMode = MethodReturnMode.future,
    String resultType = 'dynamic',
    RestRequestConfig? request,
  }) : this(
         id: id,
         name: name ?? 'POST request',
         status: status,
         isEnabled: isEnabled,
         isAsync: isAsync,
         returnMode: returnMode,
         resultType: resultType,
         method: RestHttpMethod.post,
         request: request,
       );

  RestMethodConfig.patch({
    String? id,
    String? name,
    MethodStatus status = MethodStatus.draft,
    bool isEnabled = true,
    bool isAsync = true,
    MethodReturnMode returnMode = MethodReturnMode.future,
    String resultType = 'dynamic',
    RestRequestConfig? request,
  }) : this(
         id: id,
         name: name ?? 'PATCH request',
         status: status,
         isEnabled: isEnabled,
         isAsync: isAsync,
         returnMode: returnMode,
         resultType: resultType,
         method: RestHttpMethod.patch,
         request: request,
       );

  RestMethodConfig.delete({
    String? id,
    String? name,
    MethodStatus status = MethodStatus.draft,
    bool isEnabled = true,
    bool isAsync = true,
    MethodReturnMode returnMode = MethodReturnMode.future,
    String resultType = 'dynamic',
    RestRequestConfig? request,
  }) : this(
         id: id,
         name: name ?? 'DELETE request',
         status: status,
         isEnabled: isEnabled,
         isAsync: isAsync,
         returnMode: returnMode,
         resultType: resultType,
         method: RestHttpMethod.delete,
         request: request,
       );

  final RestHttpMethod method;
  final RestRequestConfig request;

  @override
  MethodConfigKind get kind => MethodConfigKind.restRequest;

  factory RestMethodConfig.fromJson(Map<String, dynamic> json) =>
      RestMethodConfig(
        id: json['id'] as String,
        name: json['name'] as String?,
        status: MethodStatus.values.byName(
          json['status'] as String? ?? MethodStatus.draft.name,
        ),
        isEnabled: json['isEnabled'] as bool? ?? true,
        isAsync: json['isAsync'] as bool? ?? true,
        returnMode: MethodReturnMode.values.byName(
          json['returnMode'] as String? ?? MethodReturnMode.future.name,
        ),
        resultType: json['resultType'] as String? ?? 'dynamic',
        method: RestHttpMethod.values.byName(json['method'] as String),
        request: json['request'] == null
            ? RestRequestConfig()
            : RestRequestConfig.fromJson(_jsonMap(json['request'], 'request')),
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
    'method': method.name,
    'request': request.toJson(),
  };
}

class MethodValueConfig {
  const MethodValueConfig({
    required this.value,
    this.source = MethodValueSource.literal,
    this.isSecret = false,
  });

  final String value;
  final MethodValueSource source;
  final bool isSecret;

  factory MethodValueConfig.fromJson(Map<String, dynamic> json) =>
      MethodValueConfig(
        value: json['value'] as String? ?? '',
        source: MethodValueSource.values.byName(
          json['source'] as String? ?? MethodValueSource.literal.name,
        ),
        isSecret: json['isSecret'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'value': value,
    'source': source.name,
    'isSecret': isSecret,
  };
}

class RestRequestConfig {
  RestRequestConfig({
    this.url = '',
    Map<String, MethodValueConfig>? pathParameters,
    Map<String, MethodValueConfig>? queryParameters,
    Map<String, MethodValueConfig>? headers,
    RestAuthorizationConfig? authorization,
    RestBodyConfig? body,
    this.timeoutMilliseconds = 30000,
    this.followRedirects = true,
    this.maxRedirects = 5,
    this.responseType = RestResponseType.json,
    this.acceptedStatusMin = 200,
    this.acceptedStatusMax = 299,
  }) : pathParameters = Map.unmodifiable(pathParameters ?? const {}),
       queryParameters = Map.unmodifiable(queryParameters ?? const {}),
       headers = Map.unmodifiable(headers ?? const {}),
       authorization = authorization ?? RestAuthorizationConfig(),
       body = body ?? RestBodyConfig();

  final String url;
  final Map<String, MethodValueConfig> pathParameters;
  final Map<String, MethodValueConfig> queryParameters;
  final Map<String, MethodValueConfig> headers;
  final RestAuthorizationConfig authorization;
  final RestBodyConfig body;
  final int timeoutMilliseconds;
  final bool followRedirects;
  final int maxRedirects;
  final RestResponseType responseType;
  final int acceptedStatusMin;
  final int acceptedStatusMax;

  factory RestRequestConfig.fromJson(Map<String, dynamic> json) =>
      RestRequestConfig(
        url: json['url'] as String? ?? '',
        pathParameters: _readMethodValues(json['pathParameters']),
        queryParameters: _readMethodValues(json['queryParameters']),
        headers: _readMethodValues(json['headers']),
        authorization: json['authorization'] == null
            ? null
            : RestAuthorizationConfig.fromJson(
                _jsonMap(json['authorization'], 'authorization'),
              ),
        body: json['body'] == null
            ? null
            : RestBodyConfig.fromJson(_jsonMap(json['body'], 'body')),
        timeoutMilliseconds: json['timeoutMilliseconds'] as int? ?? 30000,
        followRedirects: json['followRedirects'] as bool? ?? true,
        maxRedirects: json['maxRedirects'] as int? ?? 5,
        responseType: RestResponseType.values.byName(
          json['responseType'] as String? ?? RestResponseType.json.name,
        ),
        acceptedStatusMin: json['acceptedStatusMin'] as int? ?? 200,
        acceptedStatusMax: json['acceptedStatusMax'] as int? ?? 299,
      );

  Map<String, dynamic> toJson() => {
    'url': url,
    'pathParameters': _writeMethodValues(pathParameters),
    'queryParameters': _writeMethodValues(queryParameters),
    'headers': _writeMethodValues(headers),
    'authorization': authorization.toJson(),
    'body': body.toJson(),
    'timeoutMilliseconds': timeoutMilliseconds,
    'followRedirects': followRedirects,
    'maxRedirects': maxRedirects,
    'responseType': responseType.name,
    'acceptedStatusMin': acceptedStatusMin,
    'acceptedStatusMax': acceptedStatusMax,
  };
}

class RestAuthorizationConfig {
  const RestAuthorizationConfig({
    this.type = RestAuthorizationType.none,
    this.token,
    this.username,
    this.password,
    this.apiKeyName = '',
    this.apiKeyValue,
    this.apiKeyLocation = RestApiKeyLocation.header,
  });

  final RestAuthorizationType type;
  final MethodValueConfig? token;
  final MethodValueConfig? username;
  final MethodValueConfig? password;
  final String apiKeyName;
  final MethodValueConfig? apiKeyValue;
  final RestApiKeyLocation apiKeyLocation;

  factory RestAuthorizationConfig.fromJson(Map<String, dynamic> json) =>
      RestAuthorizationConfig(
        type: RestAuthorizationType.values.byName(
          json['type'] as String? ?? RestAuthorizationType.none.name,
        ),
        token: _readOptionalMethodValue(json['token']),
        username: _readOptionalMethodValue(json['username']),
        password: _readOptionalMethodValue(json['password']),
        apiKeyName: json['apiKeyName'] as String? ?? '',
        apiKeyValue: _readOptionalMethodValue(json['apiKeyValue']),
        apiKeyLocation: RestApiKeyLocation.values.byName(
          json['apiKeyLocation'] as String? ?? RestApiKeyLocation.header.name,
        ),
      );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'token': token?.toJson(),
    'username': username?.toJson(),
    'password': password?.toJson(),
    'apiKeyName': apiKeyName,
    'apiKeyValue': apiKeyValue?.toJson(),
    'apiKeyLocation': apiKeyLocation.name,
  };
}

class RestBodyConfig {
  RestBodyConfig({
    this.format = RestBodyFormat.none,
    this.rawBody = '',
    this.contentType,
    Map<String, MethodValueConfig>? fields,
    List<MultipartPartConfig>? multipartParts,
  }) : fields = Map.unmodifiable(fields ?? const {}),
       multipartParts = List.unmodifiable(multipartParts ?? const []);

  final RestBodyFormat format;
  final String rawBody;
  final String? contentType;
  final Map<String, MethodValueConfig> fields;
  final List<MultipartPartConfig> multipartParts;

  factory RestBodyConfig.fromJson(Map<String, dynamic> json) => RestBodyConfig(
    format: RestBodyFormat.values.byName(
      json['format'] as String? ?? RestBodyFormat.none.name,
    ),
    rawBody: json['rawBody'] as String? ?? '',
    contentType: json['contentType'] as String?,
    fields: _readMethodValues(json['fields']),
    multipartParts: [
      for (final part in json['multipartParts'] as List<dynamic>? ?? const [])
        MultipartPartConfig.fromJson(_jsonMap(part, 'multipartParts item')),
    ],
  );

  Map<String, dynamic> toJson() => {
    'format': format.name,
    'rawBody': rawBody,
    'contentType': contentType,
    'fields': _writeMethodValues(fields),
    'multipartParts': multipartParts.map((part) => part.toJson()).toList(),
  };
}

class MultipartPartConfig {
  const MultipartPartConfig({
    required this.name,
    required this.value,
    this.type = MultipartPartType.text,
    this.fileName,
    this.contentType,
  });

  final String name;
  final MultipartPartType type;
  final MethodValueConfig value;
  final String? fileName;
  final String? contentType;

  factory MultipartPartConfig.fromJson(Map<String, dynamic> json) =>
      MultipartPartConfig(
        name: json['name'] as String? ?? '',
        type: MultipartPartType.values.byName(
          json['type'] as String? ?? MultipartPartType.text.name,
        ),
        value: MethodValueConfig.fromJson(
          _jsonMap(json['value'], 'multipart value'),
        ),
        fileName: json['fileName'] as String?,
        contentType: json['contentType'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type.name,
    'value': value.toJson(),
    'fileName': fileName,
    'contentType': contentType,
  };
}



Map<String, MethodValueConfig> _readMethodValues(Object? value) {
  if (value == null) return const {};
  final json = _jsonMap(value, 'values');
  return {
    for (final entry in json.entries)
      entry.key: MethodValueConfig.fromJson(
        _jsonMap(entry.value, 'value for ${entry.key}'),
      ),
  };
}

Map<String, dynamic> _writeMethodValues(
  Map<String, MethodValueConfig> values,
) => {for (final entry in values.entries) entry.key: entry.value.toJson()};

MethodValueConfig? _readOptionalMethodValue(Object? value) => value == null
    ? null
    : MethodValueConfig.fromJson(_jsonMap(value, 'method value'));
