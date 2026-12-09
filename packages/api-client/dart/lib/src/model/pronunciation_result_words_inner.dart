//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/pronunciation_result_words_inner_phonemes_inner.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pronunciation_result_words_inner.g.dart';

/// PronunciationResultWordsInner
///
/// Properties:
/// * [word] 
/// * [score] 
/// * [grade] 
/// * [phonemes] 
@BuiltValue()
abstract class PronunciationResultWordsInner implements Built<PronunciationResultWordsInner, PronunciationResultWordsInnerBuilder> {
  @BuiltValueField(wireName: r'word')
  String? get word;

  @BuiltValueField(wireName: r'score')
  num? get score;

  @BuiltValueField(wireName: r'grade')
  PronunciationResultWordsInnerGradeEnum? get grade;
  // enum gradeEnum {  great,  good,  try_again,  };

  @BuiltValueField(wireName: r'phonemes')
  BuiltList<PronunciationResultWordsInnerPhonemesInner>? get phonemes;

  PronunciationResultWordsInner._();

  factory PronunciationResultWordsInner([void updates(PronunciationResultWordsInnerBuilder b)]) = _$PronunciationResultWordsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PronunciationResultWordsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PronunciationResultWordsInner> get serializer => _$PronunciationResultWordsInnerSerializer();
}

class _$PronunciationResultWordsInnerSerializer implements PrimitiveSerializer<PronunciationResultWordsInner> {
  @override
  final Iterable<Type> types = const [PronunciationResultWordsInner, _$PronunciationResultWordsInner];

  @override
  final String wireName = r'PronunciationResultWordsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PronunciationResultWordsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.word != null) {
      yield r'word';
      yield serializers.serialize(
        object.word,
        specifiedType: const FullType(String),
      );
    }
    if (object.score != null) {
      yield r'score';
      yield serializers.serialize(
        object.score,
        specifiedType: const FullType(num),
      );
    }
    if (object.grade != null) {
      yield r'grade';
      yield serializers.serialize(
        object.grade,
        specifiedType: const FullType(PronunciationResultWordsInnerGradeEnum),
      );
    }
    if (object.phonemes != null) {
      yield r'phonemes';
      yield serializers.serialize(
        object.phonemes,
        specifiedType: const FullType(BuiltList, [FullType(PronunciationResultWordsInnerPhonemesInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PronunciationResultWordsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PronunciationResultWordsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'word':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.word = valueDes;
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
            specifiedType: const FullType.nullable(PronunciationResultWordsInnerGradeEnum),
          ) as PronunciationResultWordsInnerGradeEnum?;
          if (valueDes == null) continue;
          result.grade = valueDes;
          break;
        case r'phonemes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(PronunciationResultWordsInnerPhonemesInner)]),
          ) as BuiltList<PronunciationResultWordsInnerPhonemesInner>?;
          if (valueDes == null) continue;
          result.phonemes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PronunciationResultWordsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PronunciationResultWordsInnerBuilder();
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


class PronunciationResultWordsInnerGradeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'great')
  static const PronunciationResultWordsInnerGradeEnum great = _$pronunciationResultWordsInnerGradeEnum_great;
  @BuiltValueEnumConst(wireName: r'good')
  static const PronunciationResultWordsInnerGradeEnum good = _$pronunciationResultWordsInnerGradeEnum_good;
  @BuiltValueEnumConst(wireName: r'try_again')
  static const PronunciationResultWordsInnerGradeEnum tryAgain = _$pronunciationResultWordsInnerGradeEnum_tryAgain;

  static Serializer<PronunciationResultWordsInnerGradeEnum> get serializer => _$pronunciationResultWordsInnerGradeEnumSerializer;

  const PronunciationResultWordsInnerGradeEnum._(String name): super(name);

  static BuiltSet<PronunciationResultWordsInnerGradeEnum> get values => _$pronunciationResultWordsInnerGradeEnumValues;
  static PronunciationResultWordsInnerGradeEnum valueOf(String name) => _$pronunciationResultWordsInnerGradeEnumValueOf(name);
}

