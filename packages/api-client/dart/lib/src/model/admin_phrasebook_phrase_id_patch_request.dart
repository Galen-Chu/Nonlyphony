//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/admin_phrasebook_phrase_id_patch_request_variants_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_phrasebook_phrase_id_patch_request.g.dart';

/// AdminPhrasebookPhraseIdPatchRequest
///
/// Properties:
/// * [sourceText] 
/// * [topic] 
/// * [active] - false = 停用（App 端句庫不再顯示）
/// * [variants] - 以語言為鍵新增或覆寫人工校對譯文（provider=human）
@BuiltValue()
abstract class AdminPhrasebookPhraseIdPatchRequest implements Built<AdminPhrasebookPhraseIdPatchRequest, AdminPhrasebookPhraseIdPatchRequestBuilder> {
  @BuiltValueField(wireName: r'source_text')
  String? get sourceText;

  @BuiltValueField(wireName: r'topic')
  AdminPhrasebookPhraseIdPatchRequestTopicEnum? get topic;
  // enum topicEnum {  travel,  work,  daily,  };

  /// false = 停用（App 端句庫不再顯示）
  @BuiltValueField(wireName: r'active')
  bool? get active;

  /// 以語言為鍵新增或覆寫人工校對譯文（provider=human）
  @BuiltValueField(wireName: r'variants')
  BuiltList<AdminPhrasebookPhraseIdPatchRequestVariantsInner>? get variants;

  AdminPhrasebookPhraseIdPatchRequest._();

  factory AdminPhrasebookPhraseIdPatchRequest([void updates(AdminPhrasebookPhraseIdPatchRequestBuilder b)]) = _$AdminPhrasebookPhraseIdPatchRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminPhrasebookPhraseIdPatchRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminPhrasebookPhraseIdPatchRequest> get serializer => _$AdminPhrasebookPhraseIdPatchRequestSerializer();
}

class _$AdminPhrasebookPhraseIdPatchRequestSerializer implements PrimitiveSerializer<AdminPhrasebookPhraseIdPatchRequest> {
  @override
  final Iterable<Type> types = const [AdminPhrasebookPhraseIdPatchRequest, _$AdminPhrasebookPhraseIdPatchRequest];

  @override
  final String wireName = r'AdminPhrasebookPhraseIdPatchRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminPhrasebookPhraseIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
        specifiedType: const FullType(AdminPhrasebookPhraseIdPatchRequestTopicEnum),
      );
    }
    if (object.active != null) {
      yield r'active';
      yield serializers.serialize(
        object.active,
        specifiedType: const FullType(bool),
      );
    }
    if (object.variants != null) {
      yield r'variants';
      yield serializers.serialize(
        object.variants,
        specifiedType: const FullType(BuiltList, [FullType(AdminPhrasebookPhraseIdPatchRequestVariantsInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminPhrasebookPhraseIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminPhrasebookPhraseIdPatchRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType.nullable(AdminPhrasebookPhraseIdPatchRequestTopicEnum),
          ) as AdminPhrasebookPhraseIdPatchRequestTopicEnum?;
          if (valueDes == null) continue;
          result.topic = valueDes;
          break;
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.active = valueDes;
          break;
        case r'variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AdminPhrasebookPhraseIdPatchRequestVariantsInner)]),
          ) as BuiltList<AdminPhrasebookPhraseIdPatchRequestVariantsInner>?;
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
  AdminPhrasebookPhraseIdPatchRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminPhrasebookPhraseIdPatchRequestBuilder();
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


class AdminPhrasebookPhraseIdPatchRequestTopicEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'travel')
  static const AdminPhrasebookPhraseIdPatchRequestTopicEnum travel = _$adminPhrasebookPhraseIdPatchRequestTopicEnum_travel;
  @BuiltValueEnumConst(wireName: r'work')
  static const AdminPhrasebookPhraseIdPatchRequestTopicEnum work = _$adminPhrasebookPhraseIdPatchRequestTopicEnum_work;
  @BuiltValueEnumConst(wireName: r'daily')
  static const AdminPhrasebookPhraseIdPatchRequestTopicEnum daily = _$adminPhrasebookPhraseIdPatchRequestTopicEnum_daily;

  static Serializer<AdminPhrasebookPhraseIdPatchRequestTopicEnum> get serializer => _$adminPhrasebookPhraseIdPatchRequestTopicEnumSerializer;

  const AdminPhrasebookPhraseIdPatchRequestTopicEnum._(String name): super(name);

  static BuiltSet<AdminPhrasebookPhraseIdPatchRequestTopicEnum> get values => _$adminPhrasebookPhraseIdPatchRequestTopicEnumValues;
  static AdminPhrasebookPhraseIdPatchRequestTopicEnum valueOf(String name) => _$adminPhrasebookPhraseIdPatchRequestTopicEnumValueOf(name);
}

