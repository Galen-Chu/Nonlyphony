//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/contrast_note_alignment_inner_spans_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contrast_note_alignment_inner.g.dart';

/// ContrastNoteAlignmentInner
///
/// Properties:
/// * [gloss] - 以母語寫的詞義
/// * [spans] 
@BuiltValue()
abstract class ContrastNoteAlignmentInner implements Built<ContrastNoteAlignmentInner, ContrastNoteAlignmentInnerBuilder> {
  /// 以母語寫的詞義
  @BuiltValueField(wireName: r'gloss')
  String? get gloss;

  @BuiltValueField(wireName: r'spans')
  BuiltList<ContrastNoteAlignmentInnerSpansInner>? get spans;

  ContrastNoteAlignmentInner._();

  factory ContrastNoteAlignmentInner([void updates(ContrastNoteAlignmentInnerBuilder b)]) = _$ContrastNoteAlignmentInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContrastNoteAlignmentInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContrastNoteAlignmentInner> get serializer => _$ContrastNoteAlignmentInnerSerializer();
}

class _$ContrastNoteAlignmentInnerSerializer implements PrimitiveSerializer<ContrastNoteAlignmentInner> {
  @override
  final Iterable<Type> types = const [ContrastNoteAlignmentInner, _$ContrastNoteAlignmentInner];

  @override
  final String wireName = r'ContrastNoteAlignmentInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContrastNoteAlignmentInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.gloss != null) {
      yield r'gloss';
      yield serializers.serialize(
        object.gloss,
        specifiedType: const FullType(String),
      );
    }
    if (object.spans != null) {
      yield r'spans';
      yield serializers.serialize(
        object.spans,
        specifiedType: const FullType(BuiltList, [FullType(ContrastNoteAlignmentInnerSpansInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContrastNoteAlignmentInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContrastNoteAlignmentInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'gloss':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.gloss = valueDes;
          break;
        case r'spans':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ContrastNoteAlignmentInnerSpansInner)]),
          ) as BuiltList<ContrastNoteAlignmentInnerSpansInner>?;
          if (valueDes == null) continue;
          result.spans.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContrastNoteAlignmentInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContrastNoteAlignmentInnerBuilder();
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


