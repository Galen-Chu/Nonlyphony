//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/contrast_note_sections_inner_examples_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'contrast_note_sections_inner.g.dart';

/// ContrastNoteSectionsInner
///
/// Properties:
/// * [type] 
/// * [title] 
/// * [body] 
/// * [examples] 
@BuiltValue()
abstract class ContrastNoteSectionsInner implements Built<ContrastNoteSectionsInner, ContrastNoteSectionsInnerBuilder> {
  @BuiltValueField(wireName: r'type')
  ContrastNoteSectionsInnerTypeEnum get type;
  // enum typeEnum {  word_order,  key_words,  politeness,  grammar,  culture,  };

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'body')
  String get body;

  @BuiltValueField(wireName: r'examples')
  BuiltList<ContrastNoteSectionsInnerExamplesInner>? get examples;

  ContrastNoteSectionsInner._();

  factory ContrastNoteSectionsInner([void updates(ContrastNoteSectionsInnerBuilder b)]) = _$ContrastNoteSectionsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContrastNoteSectionsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContrastNoteSectionsInner> get serializer => _$ContrastNoteSectionsInnerSerializer();
}

class _$ContrastNoteSectionsInnerSerializer implements PrimitiveSerializer<ContrastNoteSectionsInner> {
  @override
  final Iterable<Type> types = const [ContrastNoteSectionsInner, _$ContrastNoteSectionsInner];

  @override
  final String wireName = r'ContrastNoteSectionsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContrastNoteSectionsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(ContrastNoteSectionsInnerTypeEnum),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
    if (object.examples != null) {
      yield r'examples';
      yield serializers.serialize(
        object.examples,
        specifiedType: const FullType(BuiltList, [FullType(ContrastNoteSectionsInnerExamplesInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContrastNoteSectionsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContrastNoteSectionsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ContrastNoteSectionsInnerTypeEnum),
          ) as ContrastNoteSectionsInnerTypeEnum;
          result.type = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        case r'examples':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ContrastNoteSectionsInnerExamplesInner)]),
          ) as BuiltList<ContrastNoteSectionsInnerExamplesInner>?;
          if (valueDes == null) continue;
          result.examples.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContrastNoteSectionsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContrastNoteSectionsInnerBuilder();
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


class ContrastNoteSectionsInnerTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'word_order')
  static const ContrastNoteSectionsInnerTypeEnum wordOrder = _$contrastNoteSectionsInnerTypeEnum_wordOrder;
  @BuiltValueEnumConst(wireName: r'key_words')
  static const ContrastNoteSectionsInnerTypeEnum keyWords = _$contrastNoteSectionsInnerTypeEnum_keyWords;
  @BuiltValueEnumConst(wireName: r'politeness')
  static const ContrastNoteSectionsInnerTypeEnum politeness = _$contrastNoteSectionsInnerTypeEnum_politeness;
  @BuiltValueEnumConst(wireName: r'grammar')
  static const ContrastNoteSectionsInnerTypeEnum grammar = _$contrastNoteSectionsInnerTypeEnum_grammar;
  @BuiltValueEnumConst(wireName: r'culture')
  static const ContrastNoteSectionsInnerTypeEnum culture = _$contrastNoteSectionsInnerTypeEnum_culture;

  static Serializer<ContrastNoteSectionsInnerTypeEnum> get serializer => _$contrastNoteSectionsInnerTypeEnumSerializer;

  const ContrastNoteSectionsInnerTypeEnum._(String name): super(name);

  static BuiltSet<ContrastNoteSectionsInnerTypeEnum> get values => _$contrastNoteSectionsInnerTypeEnumValues;
  static ContrastNoteSectionsInnerTypeEnum valueOf(String name) => _$contrastNoteSectionsInnerTypeEnumValueOf(name);
}

