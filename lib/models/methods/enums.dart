part of 'method_config.dart';

enum MethodConfigKind { restRequest, sequence }

enum MethodStatus { draft, ready, disabled }

enum MethodReturnMode { direct, future, nullValue }

enum MethodTrigger {
  manual,
  initState,
  onTap,
  onDoubleTap,
  onLongPress,
  onChanged,
  onSubmitted,
}

enum MethodSequenceMode { sequential, parallel }

enum MethodValueSource { literal, variable, expression }

enum RestHttpMethod { get, post, patch, delete }

enum RestBodyFormat { none, json, formUrlEncoded, raw, multipart }

enum RestAuthorizationType { none, bearer, basic, apiKey }

enum RestApiKeyLocation { header, query }

enum RestResponseType { json, text, bytes }

enum MultipartPartType { text, file }