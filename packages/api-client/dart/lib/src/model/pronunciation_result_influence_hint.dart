//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pronunciation_result_influence_hint.g.dart';

/// FR-15（P2）可能受哪個已學語言影響
///
/// Properties:
/// * [lang] 
/// * [ruleId] 
@BuiltValue()
abstract class PronunciationResultInfluenceHint implements Built<PronunciationResultInfluenceHint, PronunciationResultInfluenceHintBuilder> {
  @BuiltValueField(wireName: r'lang')
  String? get lang;

  @BuiltValueField(wireName: r'rule_id')
  String? get ruleId;

  PronunciationResultInfluenceHint._();

  factory PronunciationResultInfluenceHint([void updates(PronunciationResultInfluenceHintBuilder b)]) = _$PronunciationResultInfluenceHint;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PronunciationResultInfluenceHintBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PronunciationResultInfluenceHint> get serializer => _$PronunciationResultInfluenceHintSerializer();
}

class _$PronunciationResultInfluenceHintSerializer implements PrimitiveSerializer<PronunciationResultInfluenceHint> {
  @override
  final Iterable<Type> types = const [PronunciationResultInfluenceHint, _$PronunciationResultInfluenceHint];

  @override
  final String wireName = r'PronunciationResultInfluenceHint';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PronunciationResultInfluenceHint object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.lang != null) {
      yield r'lang';
      yield serializers.serialize(
        object.lang,
        specifiedType: const FullType(String),
      );
    }
    if (object.ruleId != null) {
      yield r'rule_id';
      yield serializers.serialize(
        object.ruleId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PronunciationResultInfluenceHint object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PronunciationResultInfluenceHintBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.lang = valueDes;
          break;
        case r'rule_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ruleId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PronunciationResultInfluenceHint deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PronunciationResultInfluenceHintBuilder();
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


