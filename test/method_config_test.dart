import 'package:flutter_test/flutter_test.dart';
import 'package:gus/models/methods/method_config.dart';

void main() {
  test('REST method configs round-trip request options for each verb', () {
    final request = RestRequestConfig(
      url: 'https://service.example.test/users/{userId}',
      pathParameters: {
        'userId': const MethodValueConfig(
          value: 'selectedUserId',
          source: MethodValueSource.variable,
        ),
      },
      queryParameters: {'include': const MethodValueConfig(value: 'profile')},
      headers: {
        'X-Client': const MethodValueConfig(value: 'gus-editor'),
        'X-Session': const MethodValueConfig(
          value: 'sessionToken',
          source: MethodValueSource.variable,
          isSecret: true,
        ),
      },
      authorization: const RestAuthorizationConfig(
        type: RestAuthorizationType.bearer,
        token: MethodValueConfig(
          value: 'accessToken',
          source: MethodValueSource.variable,
          isSecret: true,
        ),
      ),
      body: RestBodyConfig(
        format: RestBodyFormat.multipart,
        fields: {
          'caption': const MethodValueConfig(
            value: 'description',
            source: MethodValueSource.variable,
          ),
        },
        multipartParts: [
          const MultipartPartConfig(
            name: 'avatar',
            type: MultipartPartType.file,
            value: MethodValueConfig(
              value: 'selectedImage',
              source: MethodValueSource.variable,
            ),
            fileName: 'avatar.png',
            contentType: 'image/png',
          ),
        ],
      ),
      timeoutMilliseconds: 12000,
      responseType: RestResponseType.json,
    );
    final methods = [
      RestMethodConfig.get(id: 'get-id', request: request),
      RestMethodConfig.post(id: 'post-id', request: request),
      RestMethodConfig.patch(id: 'patch-id', request: request),
      RestMethodConfig.delete(id: 'delete-id', request: request),
    ];

    for (final method in methods) {
      final restored = MethodConfig.fromJson(method.toJson());
      expect(restored.toJson(), method.toJson());
      expect(restored.isAsync, isTrue);
      expect(restored.returnMode, MethodReturnMode.future);
    }

    expect(
      methods.map((method) => method.method).toList(),
      RestHttpMethod.values,
    );
  });

  test(
    'method IDs are generated and can be preserved across serialization',
    () {
      final first = RestMethodConfig.get();
      final second = RestMethodConfig.post();

      expect(first.id, isNotEmpty);
      expect(first.id, isNot(second.id));
      expect(MethodConfig.fromJson(first.toJson()).id, first.id);
    },
  );

  test('bindings support initState and ordered multi-method sequences', () {
    final sequence = MethodSequenceConfig(
      id: 'sequence-id',
      name: 'Load then update',
      status: MethodStatus.ready,
      actions: [
        RestMethodConfig.get(
          id: 'load-id',
          request: RestRequestConfig(url: '/items'),
        ),
        RestMethodConfig.patch(
          id: 'update-id',
          request: RestRequestConfig(url: '/items/{id}'),
        ),
      ],
      mode: MethodSequenceMode.sequential,
      awaitResults: true,
      stopOnError: false,
    );
    final binding = MethodBindingConfig(
      id: 'binding-id',
      trigger: MethodTrigger.initState,
      method: sequence,
    );
    final asyncBinding = MethodBindingConfig(
      trigger: MethodTrigger.onTap,
      method: RestMethodConfig.get(),
      callerIsAsync: true,
      awaitResult: true,
    );

    final restored = MethodBindingConfig.fromJson(binding.toJson());
    expect(restored.toJson(), binding.toJson());
    expect(restored.trigger, MethodTrigger.initState);
    expect(restored.method, isA<MethodSequenceConfig>());
    expect((restored.method as MethodSequenceConfig).actions, hasLength(2));
    expect(
      MethodBindingConfig.fromJson(asyncBinding.toJson()).awaitResult,
      isTrue,
    );
    expect(
      () => MethodBindingConfig(
        trigger: MethodTrigger.onTap,
        method: RestMethodConfig.get(),
        awaitResult: true,
      ),
      throwsArgumentError,
    );
  });

  test('method return modes distinguish values, futures, and no value', () {
    expect(MethodReturnMode.values, [
      MethodReturnMode.direct,
      MethodReturnMode.future,
      MethodReturnMode.nullValue,
    ]);

    final config = RestMethodConfig.get(
      returnMode: MethodReturnMode.direct,
      isAsync: false,
    );
    final restored = MethodConfig.fromJson(config.toJson());
    expect(restored.isAsync, isFalse);
    expect(restored.returnMode, MethodReturnMode.direct);
  });
}
