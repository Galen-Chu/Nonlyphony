//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_auth_token_post_request.g.dart';

/// AdminAuthTokenPostRequest
///
/// Properties:
/// * [adminCode] 
@BuiltValue()
abstract class AdminAuthTokenPostRequest implements Built<AdminAuthTokenPostRequest, AdminAuthTokenPostRequestBuilder> {
  @BuiltValueField(wireName: r'admin_code')
  String get adminCode;

  AdminAuthTokenPostRequest._();

  factory AdminAuthTokenPostRequest([void updates(AdminAuthTokenPostRequestBuilder b)]) = _$AdminAuthTokenPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminAuthTokenPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminAuthTokenPostRequest> get serializer => _$AdminAuthTokenPostRequestSerializer();
}

class _$AdminAuthTokenPostRequestSerializer implements PrimitiveSerializer<AdminAuthTokenPostRequest> {
  @override
  final Iterable<Type> types = const [AdminAuthTokenPostRequest, _$AdminAuthTokenPostRequest];

  @override
  final String wireName = r'AdminAuthTokenPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminAuthTokenPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'admin_code';
    yield serializers.serialize(
      object.adminCode,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminAuthTokenPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminAuthTokenPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'admin_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.adminCode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminAuthTokenPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminAuthTokenPostRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


