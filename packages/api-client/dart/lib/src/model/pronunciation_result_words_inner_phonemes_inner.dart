//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pronunciation_result_words_inner_phonemes_inner.g.dart';

/// PronunciationResultWordsInnerPhonemesInner
///
/// Properties:
/// * [expected] 
/// * [heard] 
/// * [ok] 
@BuiltValue()
abstract class PronunciationResultWordsInnerPhonemesInner implements Built<PronunciationResultWordsInnerPhonemesInner, PronunciationResultWordsInnerPhonemesInnerBuilder> {
  @BuiltValueField(wireName: r'expected')
  String? get expected;

  @BuiltValueField(wireName: r'heard')
  String? get heard;

  @BuiltValueField(wireName: r'ok')
  bool? get ok;

  PronunciationResultWordsInnerPhonemesInner._();

  factory PronunciationResultWordsInnerPhonemesInner([void updates(PronunciationResultWordsInnerPhonemesInnerBuilder b)]) = _$PronunciationResultWordsInnerPhonemesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PronunciationResultWordsInnerPhonemesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PronunciationResultWordsInnerPhonemesInner> get serializer => _$PronunciationResultWordsInnerPhonemesInnerSerializer();
}

class _$PronunciationResultWordsInnerPhonemesInnerSerializer implements PrimitiveSerializer<PronunciationResultWordsInnerPhonemesInner> {
  @override
  final Iterable<Type> types = const [PronunciationResultWordsInnerPhonemesInner, _$PronunciationResultWordsInnerPhonemesInner];

  @override
  final String wireName = r'PronunciationResultWordsInnerPhonemesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PronunciationResultWordsInnerPhonemesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.expected != null) {
      yield r'expected';
      yield serializers.serialize(
        object.expected,
        specifiedType: const FullType(String),
      );
    }
    if (object.heard != null) {
      yield r'heard';
      yield serializers.serialize(
        object.heard,
        specifiedType: const FullType(String),
      );
    }
    if (object.ok != null) {
      yield r'ok';
      yield serializers.serialize(
        object.ok,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PronunciationResultWordsInnerPhonemesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PronunciationResultWordsInnerPhonemesInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expected':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.expected = valueDes;
          break;
        case r'heard':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.heard = valueDes;
          break;
        case r'ok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.ok = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PronunciationResultWordsInnerPhonemesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PronunciationResultWordsInnerPhonemesInnerBuilder();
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


