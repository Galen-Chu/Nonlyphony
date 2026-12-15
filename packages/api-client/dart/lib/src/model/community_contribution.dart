//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'community_contribution.g.dart';

/// CommunityContribution
///
/// Properties:
/// * [contributionId] 
/// * [sourceText] 
/// * [sourceLang] 
/// * [topic] 
/// * [status] 
/// * [submittedBy] 
/// * [createdAt] 
/// * [phraseId] 
/// * [reviewNote] 
/// * [reviewedAt] 
@BuiltValue()
abstract class CommunityContribution implements Built<CommunityContribution, CommunityContributionBuilder> {
  @BuiltValueField(wireName: r'contribution_id')
  String? get contributionId;

  @BuiltValueField(wireName: r'source_text')
  String? get sourceText;

  @BuiltValueField(wireName: r'source_lang')
  String? get sourceLang;

  @BuiltValueField(wireName: r'topic')
  String? get topic;

  @BuiltValueField(wireName: r'status')
  CommunityContributionStatusEnum? get status;
  // enum statusEnum {  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'submitted_by')
  String? get submittedBy;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'phrase_id')
  String? get phraseId;

  @BuiltValueField(wireName: r'review_note')
  String? get reviewNote;

  @BuiltValueField(wireName: r'reviewed_at')
  DateTime? get reviewedAt;

  CommunityContribution._();

  factory CommunityContribution([void updates(CommunityContributionBuilder b)]) = _$CommunityContribution;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommunityContributionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommunityContribution> get serializer => _$CommunityContributionSerializer();
}

class _$CommunityContributionSerializer implements PrimitiveSerializer<CommunityContribution> {
  @override
  final Iterable<Type> types = const [CommunityContribution, _$CommunityContribution];

  @override
  final String wireName = r'CommunityContribution';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommunityContribution object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.contributionId != null) {
      yield r'contribution_id';
      yield serializers.serialize(
        object.contributionId,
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
    if (object.sourceLang != null) {
      yield r'source_lang';
      yield serializers.serialize(
        object.sourceLang,
        specifiedType: const FullType(String),
      );
    }
    if (object.topic != null) {
      yield r'topic';
      yield serializers.serialize(
        object.topic,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(CommunityContributionStatusEnum),
      );
    }
    if (object.submittedBy != null) {
      yield r'submitted_by';
      yield serializers.serialize(
        object.submittedBy,
        specifiedType: const FullType(String),
      );
    }
    if (object.createdAt != null) {
      yield r'created_at';
      yield serializers.serialize(
        object.createdAt,
        specifiedType: const FullType(DateTime),
      );
    }
    if (object.phraseId != null) {
      yield r'phrase_id';
      yield serializers.serialize(
        object.phraseId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.reviewNote != null) {
      yield r'review_note';
      yield serializers.serialize(
        object.reviewNote,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.reviewedAt != null) {
      yield r'reviewed_at';
      yield serializers.serialize(
        object.reviewedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CommunityContribution object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommunityContributionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'contribution_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.contributionId = valueDes;
          break;
        case r'source_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceText = valueDes;
          break;
        case r'source_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceLang = valueDes;
          break;
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.topic = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CommunityContributionStatusEnum),
          ) as CommunityContributionStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'submitted_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.submittedBy = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'phrase_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phraseId = valueDes;
          break;
        case r'review_note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reviewNote = valueDes;
          break;
        case r'reviewed_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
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
  CommunityContribution deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommunityContributionBuilder();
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


class CommunityContributionStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const CommunityContributionStatusEnum pending = _$communityContributionStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const CommunityContributionStatusEnum approved = _$communityContributionStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const CommunityContributionStatusEnum rejected = _$communityContributionStatusEnum_rejected;

  static Serializer<CommunityContributionStatusEnum> get serializer => _$communityContributionStatusEnumSerializer;

  const CommunityContributionStatusEnum._(String name): super(name);

  static BuiltSet<CommunityContributionStatusEnum> get values => _$communityContributionStatusEnumValues;
  static CommunityContributionStatusEnum valueOf(String name) => _$communityContributionStatusEnumValueOf(name);
}

