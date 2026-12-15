//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/phrase_variant.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'phrasebook_get200_response_inner.g.dart';

/// PhrasebookGet200ResponseInner
///
/// Properties:
/// * [phraseId] 
/// * [sourceText] 
/// * [topic] 
/// * [origin] - official＝已校對；community＝社群貢獻（T3.04、ADR-014）
/// * [variants] 
@BuiltValue()
abstract class PhrasebookGet200ResponseInner implements Built<PhrasebookGet200ResponseInner, PhrasebookGet200ResponseInnerBuilder> {
  @BuiltValueField(wireName: r'phrase_id')
  String? get phraseId;

  @BuiltValueField(wireName: r'source_text')
  String? get sourceText;

  @BuiltValueField(wireName: r'topic')
  String? get topic;

  /// official＝已校對；community＝社群貢獻（T3.04、ADR-014）
  @BuiltValueField(wireName: r'origin')
  PhrasebookGet200ResponseInnerOriginEnum? get origin;
  // enum originEnum {  official,  community,  };

  @BuiltValueField(wireName: r'variants')
  BuiltList<PhraseVariant>? get variants;

  PhrasebookGet200ResponseInner._();

  factory PhrasebookGet200ResponseInner([void updates(PhrasebookGet200ResponseInnerBuilder b)]) = _$PhrasebookGet200ResponseInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PhrasebookGet200ResponseInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PhrasebookGet200ResponseInner> get serializer => _$PhrasebookGet200ResponseInnerSerializer();
}

class _$PhrasebookGet200ResponseInnerSerializer implements PrimitiveSerializer<PhrasebookGet200ResponseInner> {
  @override
  final Iterable<Type> types = const [PhrasebookGet200ResponseInner, _$PhrasebookGet200ResponseInner];

  @override
  final String wireName = r'PhrasebookGet200ResponseInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PhrasebookGet200ResponseInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.phraseId != null) {
      yield r'phrase_id';
      yield serializers.serialize(
        object.phraseId,
        specifiedType: const FullType(String),
      );
    }
    if (object.sourceText != null) {
      yield r'source_text';
      yield serializers.serialize(
        object.sourceText,
        specifiedType: const FullType(String),
      );
    }
    if (object.topic != null) {
      yield r'topic';
      yield serializers.serialize(
        object.topic,
        specifiedType: const FullType(String),
      );
    }
    if (object.origin != null) {
      yield r'origin';
      yield serializers.serialize(
        object.origin,
        specifiedType: const FullType(PhrasebookGet200ResponseInnerOriginEnum),
      );
    }
    if (object.variants != null) {
      yield r'variants';
      yield serializers.serialize(
        object.variants,
        specifiedType: const FullType(BuiltList, [FullType(PhraseVariant)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PhrasebookGet200ResponseInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PhrasebookGet200ResponseInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'phrase_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phraseId = valueDes;
          break;
        case r'source_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceText = valueDes;
          break;
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.topic = valueDes;
          break;
        case r'origin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PhrasebookGet200ResponseInnerOriginEnum),
          ) as PhrasebookGet200ResponseInnerOriginEnum?;
          if (valueDes == null) continue;
          result.origin = valueDes;
          break;
        case r'variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(PhraseVariant)]),
          ) as BuiltList<PhraseVariant>?;
          if (valueDes == null) continue;
          result.variants.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PhrasebookGet200ResponseInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PhrasebookGet200ResponseInnerBuilder();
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


/// official＝已校對；community＝社群貢獻（T3.04、ADR-014）
class PhrasebookGet200ResponseInnerOriginEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'official')
  static const PhrasebookGet200ResponseInnerOriginEnum official = _$phrasebookGet200ResponseInnerOriginEnum_official;
  @BuiltValueEnumConst(wireName: r'community')
  static const PhrasebookGet200ResponseInnerOriginEnum community = _$phrasebookGet200ResponseInnerOriginEnum_community;

  static Serializer<PhrasebookGet200ResponseInnerOriginEnum> get serializer => _$phrasebookGet200ResponseInnerOriginEnumSerializer;

  const PhrasebookGet200ResponseInnerOriginEnum._(String name): super(name);

  static BuiltSet<PhrasebookGet200ResponseInnerOriginEnum> get values => _$phrasebookGet200ResponseInnerOriginEnumValues;
  static PhrasebookGet200ResponseInnerOriginEnum valueOf(String name) => _$phrasebookGet200ResponseInnerOriginEnumValueOf(name);
}

