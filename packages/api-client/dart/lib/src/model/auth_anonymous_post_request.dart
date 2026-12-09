//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/native_lang.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_anonymous_post_request.g.dart';

/// AuthAnonymousPostRequest
///
/// Properties:
/// * [deviceId] - App 首次啟動產生的 UUID，伺服器只存雜湊
/// * [nativeLang] 
@BuiltValue()
abstract class AuthAnonymousPostRequest implements Built<AuthAnonymousPostRequest, AuthAnonymousPostRequestBuilder> {
  /// App 首次啟動產生的 UUID，伺服器只存雜湊
  @BuiltValueField(wireName: r'device_id')
  String get deviceId;

  @BuiltValueField(wireName: r'native_lang')
  NativeLang get nativeLang;
  // enum nativeLangEnum {  zh-Hant,  en,  };

  AuthAnonymousPostRequest._();

  factory AuthAnonymousPostRequest([void updates(AuthAnonymousPostRequestBuilder b)]) = _$AuthAnonymousPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuthAnonymousPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuthAnonymousPostRequest> get serializer => _$AuthAnonymousPostRequestSerializer();
}

class _$AuthAnonymousPostRequestSerializer implements PrimitiveSerializer<AuthAnonymousPostRequest> {
  @override
  final Iterable<Type> types = const [AuthAnonymousPostRequest, _$AuthAnonymousPostRequest];

  @override
  final String wireName = r'AuthAnonymousPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuthAnonymousPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'device_id';
    yield serializers.serialize(
      object.deviceId,
      specifiedType: const FullType(String),
    );
    yield r'native_lang';
    yield serializers.serialize(
      object.nativeLang,
      specifiedType: const FullType(NativeLang),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AuthAnonymousPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuthAnonymousPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'device_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.deviceId = valueDes;
          break;
        case r'native_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NativeLang),
          ) as NativeLang;
          result.nativeLang = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuthAnonymousPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuthAnonymousPostRequestBuilder();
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


