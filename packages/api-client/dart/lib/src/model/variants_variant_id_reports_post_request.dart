//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'variants_variant_id_reports_post_request.g.dart';

/// VariantsVariantIdReportsPostRequest
///
/// Properties:
/// * [category] 
/// * [note] 
@BuiltValue()
abstract class VariantsVariantIdReportsPostRequest implements Built<VariantsVariantIdReportsPostRequest, VariantsVariantIdReportsPostRequestBuilder> {
  @BuiltValueField(wireName: r'category')
  VariantsVariantIdReportsPostRequestCategoryEnum get category;
  // enum categoryEnum {  wrong_meaning,  unnatural,  wrong_romanization,  offensive,  other,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  VariantsVariantIdReportsPostRequest._();

  factory VariantsVariantIdReportsPostRequest([void updates(VariantsVariantIdReportsPostRequestBuilder b)]) = _$VariantsVariantIdReportsPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VariantsVariantIdReportsPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VariantsVariantIdReportsPostRequest> get serializer => _$VariantsVariantIdReportsPostRequestSerializer();
}

class _$VariantsVariantIdReportsPostRequestSerializer implements PrimitiveSerializer<VariantsVariantIdReportsPostRequest> {
  @override
  final Iterable<Type> types = const [VariantsVariantIdReportsPostRequest, _$VariantsVariantIdReportsPostRequest];

  @override
  final String wireName = r'VariantsVariantIdReportsPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VariantsVariantIdReportsPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(VariantsVariantIdReportsPostRequestCategoryEnum),
    );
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
    VariantsVariantIdReportsPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VariantsVariantIdReportsPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VariantsVariantIdReportsPostRequestCategoryEnum),
          ) as VariantsVariantIdReportsPostRequestCategoryEnum;
          result.category = valueDes;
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
  VariantsVariantIdReportsPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VariantsVariantIdReportsPostRequestBuilder();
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


class VariantsVariantIdReportsPostRequestCategoryEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'wrong_meaning')
  static const VariantsVariantIdReportsPostRequestCategoryEnum wrongMeaning = _$variantsVariantIdReportsPostRequestCategoryEnum_wrongMeaning;
  @BuiltValueEnumConst(wireName: r'unnatural')
  static const VariantsVariantIdReportsPostRequestCategoryEnum unnatural = _$variantsVariantIdReportsPostRequestCategoryEnum_unnatural;
  @BuiltValueEnumConst(wireName: r'wrong_romanization')
  static const VariantsVariantIdReportsPostRequestCategoryEnum wrongRomanization = _$variantsVariantIdReportsPostRequestCategoryEnum_wrongRomanization;
  @BuiltValueEnumConst(wireName: r'offensive')
  static const VariantsVariantIdReportsPostRequestCategoryEnum offensive = _$variantsVariantIdReportsPostRequestCategoryEnum_offensive;
  @BuiltValueEnumConst(wireName: r'other')
  static const VariantsVariantIdReportsPostRequestCategoryEnum other = _$variantsVariantIdReportsPostRequestCategoryEnum_other;

  static Serializer<VariantsVariantIdReportsPostRequestCategoryEnum> get serializer => _$variantsVariantIdReportsPostRequestCategoryEnumSerializer;

  const VariantsVariantIdReportsPostRequestCategoryEnum._(String name): super(name);

  static BuiltSet<VariantsVariantIdReportsPostRequestCategoryEnum> get values => _$variantsVariantIdReportsPostRequestCategoryEnumValues;
  static VariantsVariantIdReportsPostRequestCategoryEnum valueOf(String name) => _$variantsVariantIdReportsPostRequestCategoryEnumValueOf(name);
}

