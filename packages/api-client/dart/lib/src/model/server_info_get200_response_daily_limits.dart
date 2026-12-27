//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'server_info_get200_response_daily_limits.g.dart';

/// NULL 表示不設限（自架預設）
///
/// Properties:
/// * [translations] 
/// * [pronunciationChecks] 
/// * [tutorQuestions] 
/// * [voiceInputs] 
@BuiltValue()
abstract class ServerInfoGet200ResponseDailyLimits implements Built<ServerInfoGet200ResponseDailyLimits, ServerInfoGet200ResponseDailyLimitsBuilder> {
  @BuiltValueField(wireName: r'translations')
  int? get translations;

  @BuiltValueField(wireName: r'pronunciation_checks')
  int? get pronunciationChecks;

  @BuiltValueField(wireName: r'tutor_questions')
  int? get tutorQuestions;

  @BuiltValueField(wireName: r'voice_inputs')
  int? get voiceInputs;

  ServerInfoGet200ResponseDailyLimits._();

  factory ServerInfoGet200ResponseDailyLimits([void updates(ServerInfoGet200ResponseDailyLimitsBuilder b)]) = _$ServerInfoGet200ResponseDailyLimits;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ServerInfoGet200ResponseDailyLimitsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ServerInfoGet200ResponseDailyLimits> get serializer => _$ServerInfoGet200ResponseDailyLimitsSerializer();
}

class _$ServerInfoGet200ResponseDailyLimitsSerializer implements PrimitiveSerializer<ServerInfoGet200ResponseDailyLimits> {
  @override
  final Iterable<Type> types = const [ServerInfoGet200ResponseDailyLimits, _$ServerInfoGet200ResponseDailyLimits];

  @override
  final String wireName = r'ServerInfoGet200ResponseDailyLimits';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ServerInfoGet200ResponseDailyLimits object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.translations != null) {
      yield r'translations';
      yield serializers.serialize(
        object.translations,
        specifiedType: const FullType(int),
      );
    }
    if (object.pronunciationChecks != null) {
      yield r'pronunciation_checks';
      yield serializers.serialize(
        object.pronunciationChecks,
        specifiedType: const FullType(int),
      );
    }
    if (object.tutorQuestions != null) {
      yield r'tutor_questions';
      yield serializers.serialize(
        object.tutorQuestions,
        specifiedType: const FullType(int),
      );
    }
    if (object.voiceInputs != null) {
      yield r'voice_inputs';
      yield serializers.serialize(
        object.voiceInputs,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ServerInfoGet200ResponseDailyLimits object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ServerInfoGet200ResponseDailyLimitsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'translations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.translations = valueDes;
          break;
        case r'pronunciation_checks':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.pronunciationChecks = valueDes;
          break;
        case r'tutor_questions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.tutorQuestions = valueDes;
          break;
        case r'voice_inputs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.voiceInputs = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ServerInfoGet200ResponseDailyLimits deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ServerInfoGet200ResponseDailyLimitsBuilder();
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


