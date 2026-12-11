//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/pronunciation_result_pitch.dart';
import 'package:nonlyphony_api/src/model/pronunciation_result_influence_hint.dart';
import 'package:nonlyphony_api/src/model/pronunciation_result_words_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pronunciation_result.g.dart';

/// PronunciationResult
///
/// Properties:
/// * [attemptId] 
/// * [score] 
/// * [grade] 
/// * [words] 
/// * [influenceHint] 
/// * [pitch] 
/// * [audioKept] 
@BuiltValue()
abstract class PronunciationResult implements Built<PronunciationResult, PronunciationResultBuilder> {
  @BuiltValueField(wireName: r'attempt_id')
  String get attemptId;

  @BuiltValueField(wireName: r'score')
  num? get score;

  @BuiltValueField(wireName: r'grade')
  PronunciationResultGradeEnum get grade;
  // enum gradeEnum {  great,  good,  try_again,  };

  @BuiltValueField(wireName: r'words')
  BuiltList<PronunciationResultWordsInner> get words;

  @BuiltValueField(wireName: r'influence_hint')
  PronunciationResultInfluenceHint? get influenceHint;

  @BuiltValueField(wireName: r'pitch')
  PronunciationResultPitch? get pitch;

  @BuiltValueField(wireName: r'audio_kept')
  bool? get audioKept;

  PronunciationResult._();

  factory PronunciationResult([void updates(PronunciationResultBuilder b)]) = _$PronunciationResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PronunciationResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PronunciationResult> get serializer => _$PronunciationResultSerializer();
}

class _$PronunciationResultSerializer implements PrimitiveSerializer<PronunciationResult> {
  @override
  final Iterable<Type> types = const [PronunciationResult, _$PronunciationResult];

  @override
  final String wireName = r'PronunciationResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PronunciationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'attempt_id';
    yield serializers.serialize(
      object.attemptId,
      specifiedType: const FullType(String),
    );
    if (object.score != null) {
      yield r'score';
      yield serializers.serialize(
        object.score,
        specifiedType: const FullType(num),
      );
    }
    yield r'grade';
    yield serializers.serialize(
      object.grade,
      specifiedType: const FullType(PronunciationResultGradeEnum),
    );
    yield r'words';
    yield serializers.serialize(
      object.words,
      specifiedType: const FullType(BuiltList, [FullType(PronunciationResultWordsInner)]),
    );
    if (object.influenceHint != null) {
      yield r'influence_hint';
      yield serializers.serialize(
        object.influenceHint,
        specifiedType: const FullType.nullable(PronunciationResultInfluenceHint),
      );
    }
    if (object.pitch != null) {
      yield r'pitch';
      yield serializers.serialize(
        object.pitch,
        specifiedType: const FullType.nullable(PronunciationResultPitch),
      );
    }
    if (object.audioKept != null) {
      yield r'audio_kept';
      yield serializers.serialize(
        object.audioKept,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PronunciationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PronunciationResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'attempt_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.attemptId = valueDes;
          break;
        case r'score':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.score = valueDes;
          break;
        case r'grade':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PronunciationResultGradeEnum),
          ) as PronunciationResultGradeEnum;
          result.grade = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PronunciationResultWordsInner)]),
          ) as BuiltList<PronunciationResultWordsInner>;
          result.words.replace(valueDes);
          break;
        case r'influence_hint':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PronunciationResultInfluenceHint),
          ) as PronunciationResultInfluenceHint?;
          if (valueDes == null) continue;
          result.influenceHint.replace(valueDes);
          break;
        case r'pitch':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PronunciationResultPitch),
          ) as PronunciationResultPitch?;
          if (valueDes == null) continue;
          result.pitch.replace(valueDes);
          break;
        case r'audio_kept':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.audioKept = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PronunciationResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PronunciationResultBuilder();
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


class PronunciationResultGradeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'great')
  static const PronunciationResultGradeEnum great = _$pronunciationResultGradeEnum_great;
  @BuiltValueEnumConst(wireName: r'good')
  static const PronunciationResultGradeEnum good = _$pronunciationResultGradeEnum_good;
  @BuiltValueEnumConst(wireName: r'try_again')
  static const PronunciationResultGradeEnum tryAgain = _$pronunciationResultGradeEnum_tryAgain;

  static Serializer<PronunciationResultGradeEnum> get serializer => _$pronunciationResultGradeEnumSerializer;

  const PronunciationResultGradeEnum._(String name): super(name);

  static BuiltSet<PronunciationResultGradeEnum> get values => _$pronunciationResultGradeEnumValues;
  static PronunciationResultGradeEnum valueOf(String name) => _$pronunciationResultGradeEnumValueOf(name);
}

