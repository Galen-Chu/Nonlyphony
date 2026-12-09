//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/admin_phrasebook_post_request_variants_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_phrasebook_post_request.g.dart';

/// AdminPhrasebookPostRequest
///
/// Properties:
/// * [sourceText] 
/// * [sourceLang] 
/// * [topic] 
/// * [variants] 
@BuiltValue()
abstract class AdminPhrasebookPostRequest implements Built<AdminPhrasebookPostRequest, AdminPhrasebookPostRequestBuilder> {
  @BuiltValueField(wireName: r'source_text')
  String get sourceText;

  @BuiltValueField(wireName: r'source_lang')
  String get sourceLang;

  @BuiltValueField(wireName: r'topic')
  AdminPhrasebookPostRequestTopicEnum get topic;
  // enum topicEnum {  travel,  work,  daily,  };

  @BuiltValueField(wireName: r'variants')
  BuiltList<AdminPhrasebookPostRequestVariantsInner>? get variants;

  AdminPhrasebookPostRequest._();

  factory AdminPhrasebookPostRequest([void updates(AdminPhrasebookPostRequestBuilder b)]) = _$AdminPhrasebookPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminPhrasebookPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminPhrasebookPostRequest> get serializer => _$AdminPhrasebookPostRequestSerializer();
}

class _$AdminPhrasebookPostRequestSerializer implements PrimitiveSerializer<AdminPhrasebookPostRequest> {
  @override
  final Iterable<Type> types = const [AdminPhrasebookPostRequest, _$AdminPhrasebookPostRequest];

  @override
  final String wireName = r'AdminPhrasebookPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminPhrasebookPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'source_text';
    yield serializers.serialize(
      object.sourceText,
      specifiedType: const FullType(String),
    );
    yield r'source_lang';
    yield serializers.serialize(
      object.sourceLang,
      specifiedType: const FullType(String),
    );
    yield r'topic';
    yield serializers.serialize(
      object.topic,
      specifiedType: const FullType(AdminPhrasebookPostRequestTopicEnum),
    );
    if (object.variants != null) {
      yield r'variants';
      yield serializers.serialize(
        object.variants,
        specifiedType: const FullType(BuiltList, [FullType(AdminPhrasebookPostRequestVariantsInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminPhrasebookPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminPhrasebookPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'source_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceText = valueDes;
          break;
        case r'source_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sourceLang = valueDes;
          break;
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AdminPhrasebookPostRequestTopicEnum),
          ) as AdminPhrasebookPostRequestTopicEnum;
          result.topic = valueDes;
          break;
        case r'variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AdminPhrasebookPostRequestVariantsInner)]),
          ) as BuiltList<AdminPhrasebookPostRequestVariantsInner>?;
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
  AdminPhrasebookPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminPhrasebookPostRequestBuilder();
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


class AdminPhrasebookPostRequestTopicEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'travel')
  static const AdminPhrasebookPostRequestTopicEnum travel = _$adminPhrasebookPostRequestTopicEnum_travel;
  @BuiltValueEnumConst(wireName: r'work')
  static const AdminPhrasebookPostRequestTopicEnum work = _$adminPhrasebookPostRequestTopicEnum_work;
  @BuiltValueEnumConst(wireName: r'daily')
  static const AdminPhrasebookPostRequestTopicEnum daily = _$adminPhrasebookPostRequestTopicEnum_daily;

  static Serializer<AdminPhrasebookPostRequestTopicEnum> get serializer => _$adminPhrasebookPostRequestTopicEnumSerializer;

  const AdminPhrasebookPostRequestTopicEnum._(String name): super(name);

  static BuiltSet<AdminPhrasebookPostRequestTopicEnum> get values => _$adminPhrasebookPostRequestTopicEnumValues;
  static AdminPhrasebookPostRequestTopicEnum valueOf(String name) => _$adminPhrasebookPostRequestTopicEnumValueOf(name);
}

