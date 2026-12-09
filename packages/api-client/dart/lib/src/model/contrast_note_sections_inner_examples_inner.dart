//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contrast_note_sections_inner_examples_inner.g.dart';

/// ContrastNoteSectionsInnerExamplesInner
///
/// Properties:
/// * [lang] 
/// * [text] 
/// * [note] 
@BuiltValue()
abstract class ContrastNoteSectionsInnerExamplesInner implements Built<ContrastNoteSectionsInnerExamplesInner, ContrastNoteSectionsInnerExamplesInnerBuilder> {
  @BuiltValueField(wireName: r'lang')
  LangCode? get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'text')
  String? get text;

  @BuiltValueField(wireName: r'note')
  String? get note;

  ContrastNoteSectionsInnerExamplesInner._();

  factory ContrastNoteSectionsInnerExamplesInner([void updates(ContrastNoteSectionsInnerExamplesInnerBuilder b)]) = _$ContrastNoteSectionsInnerExamplesInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContrastNoteSectionsInnerExamplesInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContrastNoteSectionsInnerExamplesInner> get serializer => _$ContrastNoteSectionsInnerExamplesInnerSerializer();
}

class _$ContrastNoteSectionsInnerExamplesInnerSerializer implements PrimitiveSerializer<ContrastNoteSectionsInnerExamplesInner> {
  @override
  final Iterable<Type> types = const [ContrastNoteSectionsInnerExamplesInner, _$ContrastNoteSectionsInnerExamplesInner];

  @override
  final String wireName = r'ContrastNoteSectionsInnerExamplesInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContrastNoteSectionsInnerExamplesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.lang != null) {
      yield r'lang';
      yield serializers.serialize(
        object.lang,
        specifiedType: const FullType(LangCode),
      );
    }
    if (object.text != null) {
      yield r'text';
      yield serializers.serialize(
        object.text,
        specifiedType: const FullType(String),
      );
    }
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContrastNoteSectionsInnerExamplesInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContrastNoteSectionsInnerExamplesInnerBuilder result,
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
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.text = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContrastNoteSectionsInnerExamplesInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContrastNoteSectionsInnerExamplesInnerBuilder();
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


