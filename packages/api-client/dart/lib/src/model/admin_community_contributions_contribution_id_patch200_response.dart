//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_community_contributions_contribution_id_patch200_response.g.dart';

/// AdminCommunityContributionsContributionIdPatch200Response
///
/// Properties:
/// * [contributionId] 
/// * [status] 
/// * [phraseId] 
@BuiltValue()
abstract class AdminCommunityContributionsContributionIdPatch200Response implements Built<AdminCommunityContributionsContributionIdPatch200Response, AdminCommunityContributionsContributionIdPatch200ResponseBuilder> {
  @BuiltValueField(wireName: r'contribution_id')
  String? get contributionId;

  @BuiltValueField(wireName: r'status')
  AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum? get status;
  // enum statusEnum {  approved,  rejected,  };

  @BuiltValueField(wireName: r'phrase_id')
  String? get phraseId;

  AdminCommunityContributionsContributionIdPatch200Response._();

  factory AdminCommunityContributionsContributionIdPatch200Response([void updates(AdminCommunityContributionsContributionIdPatch200ResponseBuilder b)]) = _$AdminCommunityContributionsContributionIdPatch200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminCommunityContributionsContributionIdPatch200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminCommunityContributionsContributionIdPatch200Response> get serializer => _$AdminCommunityContributionsContributionIdPatch200ResponseSerializer();
}

class _$AdminCommunityContributionsContributionIdPatch200ResponseSerializer implements PrimitiveSerializer<AdminCommunityContributionsContributionIdPatch200Response> {
  @override
  final Iterable<Type> types = const [AdminCommunityContributionsContributionIdPatch200Response, _$AdminCommunityContributionsContributionIdPatch200Response];

  @override
  final String wireName = r'AdminCommunityContributionsContributionIdPatch200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminCommunityContributionsContributionIdPatch200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.contributionId != null) {
      yield r'contribution_id';
      yield serializers.serialize(
        object.contributionId,
        specifiedType: const FullType(String),
      );
    }
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum),
      );
    }
    if (object.phraseId != null) {
      yield r'phrase_id';
      yield serializers.serialize(
        object.phraseId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminCommunityContributionsContributionIdPatch200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminCommunityContributionsContributionIdPatch200ResponseBuilder result,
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum),
          ) as AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'phrase_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phraseId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminCommunityContributionsContributionIdPatch200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminCommunityContributionsContributionIdPatch200ResponseBuilder();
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


class AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'approved')
  static const AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum approved = _$adminCommunityContributionsContributionIdPatch200ResponseStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum rejected = _$adminCommunityContributionsContributionIdPatch200ResponseStatusEnum_rejected;

  static Serializer<AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum> get serializer => _$adminCommunityContributionsContributionIdPatch200ResponseStatusEnumSerializer;

  const AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum._(String name): super(name);

  static BuiltSet<AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum> get values => _$adminCommunityContributionsContributionIdPatch200ResponseStatusEnumValues;
  static AdminCommunityContributionsContributionIdPatch200ResponseStatusEnum valueOf(String name) => _$adminCommunityContributionsContributionIdPatch200ResponseStatusEnumValueOf(name);
}

