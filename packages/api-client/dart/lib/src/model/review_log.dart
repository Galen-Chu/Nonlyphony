//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'review_log.g.dart';

/// ReviewLog
///
/// Properties:
/// * [logId] 
/// * [cardId] 
/// * [questionType] 
/// * [rating] 
/// * [correct] 
/// * [confusedWithLang] 
/// * [pronunciationGrade] 
/// * [isDelayedTest] 
/// * [reviewedAt] 
@BuiltValue()
abstract class ReviewLog implements Built<ReviewLog, ReviewLogBuilder> {
  @BuiltValueField(wireName: r'log_id')
  String get logId;

  @BuiltValueField(wireName: r'card_id')
  String get cardId;

  @BuiltValueField(wireName: r'question_type')
  ReviewLogQuestionTypeEnum get questionType;
  // enum questionTypeEnum {  speak_from_native,  listen_choose,  cloze,  };

  @BuiltValueField(wireName: r'rating')
  int get rating;

  @BuiltValueField(wireName: r'correct')
  bool get correct;

  @BuiltValueField(wireName: r'confused_with_lang')
  String? get confusedWithLang;

  @BuiltValueField(wireName: r'pronunciation_grade')
  ReviewLogPronunciationGradeEnum? get pronunciationGrade;
  // enum pronunciationGradeEnum {  great,  good,  try_again,  ,  };

  @BuiltValueField(wireName: r'is_delayed_test')
  bool? get isDelayedTest;

  @BuiltValueField(wireName: r'reviewed_at')
  DateTime get reviewedAt;

  ReviewLog._();

  factory ReviewLog([void updates(ReviewLogBuilder b)]) = _$ReviewLog;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReviewLogBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReviewLog> get serializer => _$ReviewLogSerializer();
}

class _$ReviewLogSerializer implements PrimitiveSerializer<ReviewLog> {
  @override
  final Iterable<Type> types = const [ReviewLog, _$ReviewLog];

  @override
  final String wireName = r'ReviewLog';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReviewLog object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'log_id';
    yield serializers.serialize(
      object.logId,
      specifiedType: const FullType(String),
    );
    yield r'card_id';
    yield serializers.serialize(
      object.cardId,
      specifiedType: const FullType(String),
    );
    yield r'question_type';
    yield serializers.serialize(
      object.questionType,
      specifiedType: const FullType(ReviewLogQuestionTypeEnum),
    );
    yield r'rating';
    yield serializers.serialize(
      object.rating,
      specifiedType: const FullType(int),
    );
    yield r'correct';
    yield serializers.serialize(
      object.correct,
      specifiedType: const FullType(bool),
    );
    if (object.confusedWithLang != null) {
      yield r'confused_with_lang';
      yield serializers.serialize(
        object.confusedWithLang,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.pronunciationGrade != null) {
      yield r'pronunciation_grade';
      yield serializers.serialize(
        object.pronunciationGrade,
        specifiedType: const FullType.nullable(ReviewLogPronunciationGradeEnum),
      );
    }
    if (object.isDelayedTest != null) {
      yield r'is_delayed_test';
      yield serializers.serialize(
        object.isDelayedTest,
        specifiedType: const FullType(bool),
      );
    }
    yield r'reviewed_at';
    yield serializers.serialize(
      object.reviewedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReviewLog object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReviewLogBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'log_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.logId = valueDes;
          break;
        case r'card_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cardId = valueDes;
          break;
        case r'question_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReviewLogQuestionTypeEnum),
          ) as ReviewLogQuestionTypeEnum;
          result.questionType = valueDes;
          break;
        case r'rating':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.rating = valueDes;
          break;
        case r'correct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.correct = valueDes;
          break;
        case r'confused_with_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.confusedWithLang = valueDes;
          break;
        case r'pronunciation_grade':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ReviewLogPronunciationGradeEnum),
          ) as ReviewLogPronunciationGradeEnum?;
          if (valueDes == null) continue;
          result.pronunciationGrade = valueDes;
          break;
        case r'is_delayed_test':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isDelayedTest = valueDes;
          break;
        case r'reviewed_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.reviewedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReviewLog deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReviewLogBuilder();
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


class ReviewLogQuestionTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'speak_from_native')
  static const ReviewLogQuestionTypeEnum speakFromNative = _$reviewLogQuestionTypeEnum_speakFromNative;
  @BuiltValueEnumConst(wireName: r'listen_choose')
  static const ReviewLogQuestionTypeEnum listenChoose = _$reviewLogQuestionTypeEnum_listenChoose;
  @BuiltValueEnumConst(wireName: r'cloze')
  static const ReviewLogQuestionTypeEnum cloze = _$reviewLogQuestionTypeEnum_cloze;

  static Serializer<ReviewLogQuestionTypeEnum> get serializer => _$reviewLogQuestionTypeEnumSerializer;

  const ReviewLogQuestionTypeEnum._(String name): super(name);

  static BuiltSet<ReviewLogQuestionTypeEnum> get values => _$reviewLogQuestionTypeEnumValues;
  static ReviewLogQuestionTypeEnum valueOf(String name) => _$reviewLogQuestionTypeEnumValueOf(name);
}

class ReviewLogPronunciationGradeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'great')
  static const ReviewLogPronunciationGradeEnum great = _$reviewLogPronunciationGradeEnum_great;
  @BuiltValueEnumConst(wireName: r'good')
  static const ReviewLogPronunciationGradeEnum good = _$reviewLogPronunciationGradeEnum_good;
  @BuiltValueEnumConst(wireName: r'try_again')
  static const ReviewLogPronunciationGradeEnum tryAgain = _$reviewLogPronunciationGradeEnum_tryAgain;

  static Serializer<ReviewLogPronunciationGradeEnum> get serializer => _$reviewLogPronunciationGradeEnumSerializer;

  const ReviewLogPronunciationGradeEnum._(String name): super(name);

  static BuiltSet<ReviewLogPronunciationGradeEnum> get values => _$reviewLogPronunciationGradeEnumValues;
  static ReviewLogPronunciationGradeEnum valueOf(String name) => _$reviewLogPronunciationGradeEnumValueOf(name);
}

