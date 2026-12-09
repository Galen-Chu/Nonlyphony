//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_login_post_request.g.dart';

/// AuthLoginPostRequest
///
/// Properties:
/// * [provider] 
/// * [idToken] - Google 或 Apple 的 ID token
/// * [email] 
/// * [magicCode] - Email 登入驗證碼
/// * [guestToken] - 目前的訪客 Token，用於合併
@BuiltValue()
abstract class AuthLoginPostRequest implements Built<AuthLoginPostRequest, AuthLoginPostRequestBuilder> {
  @BuiltValueField(wireName: r'provider')
  AuthLoginPostRequestProviderEnum get provider;
  // enum providerEnum {  google,  apple,  email,  };

  /// Google 或 Apple 的 ID token
  @BuiltValueField(wireName: r'id_token')
  String? get idToken;

  @BuiltValueField(wireName: r'email')
  String? get email;

  /// Email 登入驗證碼
  @BuiltValueField(wireName: r'magic_code')
  String? get magicCode;

  /// 目前的訪客 Token，用於合併
  @BuiltValueField(wireName: r'guest_token')
  String? get guestToken;

  AuthLoginPostRequest._();

  factory AuthLoginPostRequest([void updates(AuthLoginPostRequestBuilder b)]) = _$AuthLoginPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuthLoginPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuthLoginPostRequest> get serializer => _$AuthLoginPostRequestSerializer();
}

class _$AuthLoginPostRequestSerializer implements PrimitiveSerializer<AuthLoginPostRequest> {
  @override
  final Iterable<Type> types = const [AuthLoginPostRequest, _$AuthLoginPostRequest];

  @override
  final String wireName = r'AuthLoginPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuthLoginPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(AuthLoginPostRequestProviderEnum),
    );
    if (object.idToken != null) {
      yield r'id_token';
      yield serializers.serialize(
        object.idToken,
        specifiedType: const FullType(String),
      );
    }
    if (object.email != null) {
      yield r'email';
      yield serializers.serialize(
        object.email,
        specifiedType: const FullType(String),
      );
    }
    if (object.magicCode != null) {
      yield r'magic_code';
      yield serializers.serialize(
        object.magicCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.guestToken != null) {
      yield r'guest_token';
      yield serializers.serialize(
        object.guestToken,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AuthLoginPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuthLoginPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AuthLoginPostRequestProviderEnum),
          ) as AuthLoginPostRequestProviderEnum;
          result.provider = valueDes;
          break;
        case r'id_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.idToken = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'magic_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.magicCode = valueDes;
          break;
        case r'guest_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.guestToken = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuthLoginPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuthLoginPostRequestBuilder();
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


class AuthLoginPostRequestProviderEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'google')
  static const AuthLoginPostRequestProviderEnum google = _$authLoginPostRequestProviderEnum_google;
  @BuiltValueEnumConst(wireName: r'apple')
  static const AuthLoginPostRequestProviderEnum apple = _$authLoginPostRequestProviderEnum_apple;
  @BuiltValueEnumConst(wireName: r'email')
  static const AuthLoginPostRequestProviderEnum email = _$authLoginPostRequestProviderEnum_email;

  static Serializer<AuthLoginPostRequestProviderEnum> get serializer => _$authLoginPostRequestProviderEnumSerializer;

  const AuthLoginPostRequestProviderEnum._(String name): super(name);

  static BuiltSet<AuthLoginPostRequestProviderEnum> get values => _$authLoginPostRequestProviderEnumValues;
  static AuthLoginPostRequestProviderEnum valueOf(String name) => _$authLoginPostRequestProviderEnumValueOf(name);
}

