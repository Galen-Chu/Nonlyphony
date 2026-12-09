//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/native_lang.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:nonlyphony_api/src/model/server_info_get200_response_daily_limits.dart';
import 'package:nonlyphony_api/src/model/server_info_get200_response_features.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'server_info_get200_response.g.dart';

/// ServerInfoGet200Response
///
/// Properties:
/// * [name] 
/// * [apiVersion] 
/// * [targetLanguages] 
/// * [nativeLanguages] 
/// * [features] 
/// * [dailyLimits] 
@BuiltValue()
abstract class ServerInfoGet200Response implements Built<ServerInfoGet200Response, ServerInfoGet200ResponseBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'api_version')
  String get apiVersion;

  @BuiltValueField(wireName: r'target_languages')
  BuiltList<LangCode> get targetLanguages;

  @BuiltValueField(wireName: r'native_languages')
  BuiltList<NativeLang>? get nativeLanguages;

  @BuiltValueField(wireName: r'features')
  ServerInfoGet200ResponseFeatures get features;

  @BuiltValueField(wireName: r'daily_limits')
  ServerInfoGet200ResponseDailyLimits? get dailyLimits;

  ServerInfoGet200Response._();

  factory ServerInfoGet200Response([void updates(ServerInfoGet200ResponseBuilder b)]) = _$ServerInfoGet200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ServerInfoGet200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ServerInfoGet200Response> get serializer => _$ServerInfoGet200ResponseSerializer();
}

class _$ServerInfoGet200ResponseSerializer implements PrimitiveSerializer<ServerInfoGet200Response> {
  @override
  final Iterable<Type> types = const [ServerInfoGet200Response, _$ServerInfoGet200Response];

  @override
  final String wireName = r'ServerInfoGet200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ServerInfoGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    yield r'api_version';
    yield serializers.serialize(
      object.apiVersion,
      specifiedType: const FullType(String),
    );
    yield r'target_languages';
    yield serializers.serialize(
      object.targetLanguages,
      specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
    );
    if (object.nativeLanguages != null) {
      yield r'native_languages';
      yield serializers.serialize(
        object.nativeLanguages,
        specifiedType: const FullType(BuiltList, [FullType(NativeLang)]),
      );
    }
    yield r'features';
    yield serializers.serialize(
      object.features,
      specifiedType: const FullType(ServerInfoGet200ResponseFeatures),
    );
    if (object.dailyLimits != null) {
      yield r'daily_limits';
      yield serializers.serialize(
        object.dailyLimits,
        specifiedType: const FullType.nullable(ServerInfoGet200ResponseDailyLimits),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ServerInfoGet200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ServerInfoGet200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'api_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.apiVersion = valueDes;
          break;
        case r'target_languages':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
          ) as BuiltList<LangCode>;
          result.targetLanguages.replace(valueDes);
          break;
        case r'native_languages':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(NativeLang)]),
          ) as BuiltList<NativeLang>?;
          if (valueDes == null) continue;
          result.nativeLanguages.replace(valueDes);
          break;
        case r'features':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ServerInfoGet200ResponseFeatures),
          ) as ServerInfoGet200ResponseFeatures;
          result.features.replace(valueDes);
          break;
        case r'daily_limits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ServerInfoGet200ResponseDailyLimits),
          ) as ServerInfoGet200ResponseDailyLimits?;
          if (valueDes == null) continue;
          result.dailyLimits.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ServerInfoGet200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ServerInfoGet200ResponseBuilder();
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


