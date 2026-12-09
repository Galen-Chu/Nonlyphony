//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'server_info_get200_response_features.g.dart';

/// ServerInfoGet200ResponseFeatures
///
/// Properties:
/// * [contrast] 
/// * [tutor] 
/// * [asr] 
/// * [pronunciation] - 支援評分的語言
@BuiltValue()
abstract class ServerInfoGet200ResponseFeatures implements Built<ServerInfoGet200ResponseFeatures, ServerInfoGet200ResponseFeaturesBuilder> {
  @BuiltValueField(wireName: r'contrast')
  bool? get contrast;

  @BuiltValueField(wireName: r'tutor')
  bool? get tutor;

  @BuiltValueField(wireName: r'asr')
  bool? get asr;

  /// 支援評分的語言
  @BuiltValueField(wireName: r'pronunciation')
  BuiltList<LangCode>? get pronunciation;

  ServerInfoGet200ResponseFeatures._();

  factory ServerInfoGet200ResponseFeatures([void updates(ServerInfoGet200ResponseFeaturesBuilder b)]) = _$ServerInfoGet200ResponseFeatures;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ServerInfoGet200ResponseFeaturesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ServerInfoGet200ResponseFeatures> get serializer => _$ServerInfoGet200ResponseFeaturesSerializer();
}

class _$ServerInfoGet200ResponseFeaturesSerializer implements PrimitiveSerializer<ServerInfoGet200ResponseFeatures> {
  @override
  final Iterable<Type> types = const [ServerInfoGet200ResponseFeatures, _$ServerInfoGet200ResponseFeatures];

  @override
  final String wireName = r'ServerInfoGet200ResponseFeatures';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ServerInfoGet200ResponseFeatures object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.contrast != null) {
      yield r'contrast';
      yield serializers.serialize(
        object.contrast,
        specifiedType: const FullType(bool),
      );
    }
    if (object.tutor != null) {
      yield r'tutor';
      yield serializers.serialize(
        object.tutor,
        specifiedType: const FullType(bool),
      );
    }
    if (object.asr != null) {
      yield r'asr';
      yield serializers.serialize(
        object.asr,
        specifiedType: const FullType(bool),
      );
    }
    if (object.pronunciation != null) {
      yield r'pronunciation';
      yield serializers.serialize(
        object.pronunciation,
        specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ServerInfoGet200ResponseFeatures object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ServerInfoGet200ResponseFeaturesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'contrast':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.contrast = valueDes;
          break;
        case r'tutor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.tutor = valueDes;
          break;
        case r'asr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.asr = valueDes;
          break;
        case r'pronunciation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(LangCode)]),
          ) as BuiltList<LangCode>?;
          if (valueDes == null) continue;
          result.pronunciation.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ServerInfoGet200ResponseFeatures deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ServerInfoGet200ResponseFeaturesBuilder();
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


