//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contrast_note_alignment_inner_spans_inner.g.dart';

/// ContrastNoteAlignmentInnerSpansInner
///
/// Properties:
/// * [lang] 
/// * [start] 
/// * [end] 
@BuiltValue()
abstract class ContrastNoteAlignmentInnerSpansInner implements Built<ContrastNoteAlignmentInnerSpansInner, ContrastNoteAlignmentInnerSpansInnerBuilder> {
  @BuiltValueField(wireName: r'lang')
  LangCode? get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'start')
  int? get start;

  @BuiltValueField(wireName: r'end')
  int? get end;

  ContrastNoteAlignmentInnerSpansInner._();

  factory ContrastNoteAlignmentInnerSpansInner([void updates(ContrastNoteAlignmentInnerSpansInnerBuilder b)]) = _$ContrastNoteAlignmentInnerSpansInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContrastNoteAlignmentInnerSpansInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContrastNoteAlignmentInnerSpansInner> get serializer => _$ContrastNoteAlignmentInnerSpansInnerSerializer();
}

class _$ContrastNoteAlignmentInnerSpansInnerSerializer implements PrimitiveSerializer<ContrastNoteAlignmentInnerSpansInner> {
  @override
  final Iterable<Type> types = const [ContrastNoteAlignmentInnerSpansInner, _$ContrastNoteAlignmentInnerSpansInner];

  @override
  final String wireName = r'ContrastNoteAlignmentInnerSpansInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContrastNoteAlignmentInnerSpansInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.lang != null) {
      yield r'lang';
      yield serializers.serialize(
        object.lang,
        specifiedType: const FullType(LangCode),
      );
    }
    if (object.start != null) {
      yield r'start';
      yield serializers.serialize(
        object.start,
        specifiedType: const FullType(int),
      );
    }
    if (object.end != null) {
      yield r'end';
      yield serializers.serialize(
        object.end,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContrastNoteAlignmentInnerSpansInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContrastNoteAlignmentInnerSpansInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LangCode),
          ) as LangCode?;
          if (valueDes == null) continue;
          result.lang = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.end = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContrastNoteAlignmentInnerSpansInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContrastNoteAlignmentInnerSpansInnerBuilder();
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


