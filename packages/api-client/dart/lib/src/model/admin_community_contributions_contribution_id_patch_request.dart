//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_community_contributions_contribution_id_patch_request.g.dart';

/// AdminCommunityContributionsContributionIdPatchRequest
///
/// Properties:
/// * [action] 
/// * [note] 
@BuiltValue()
abstract class AdminCommunityContributionsContributionIdPatchRequest implements Built<AdminCommunityContributionsContributionIdPatchRequest, AdminCommunityContributionsContributionIdPatchRequestBuilder> {
  @BuiltValueField(wireName: r'action')
  AdminCommunityContributionsContributionIdPatchRequestActionEnum get action;
  // enum actionEnum {  approve,  reject,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  AdminCommunityContributionsContributionIdPatchRequest._();

  factory AdminCommunityContributionsContributionIdPatchRequest([void updates(AdminCommunityContributionsContributionIdPatchRequestBuilder b)]) = _$AdminCommunityContributionsContributionIdPatchRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminCommunityContributionsContributionIdPatchRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminCommunityContributionsContributionIdPatchRequest> get serializer => _$AdminCommunityContributionsContributionIdPatchRequestSerializer();
}

class _$AdminCommunityContributionsContributionIdPatchRequestSerializer implements PrimitiveSerializer<AdminCommunityContributionsContributionIdPatchRequest> {
  @override
  final Iterable<Type> types = const [AdminCommunityContributionsContributionIdPatchRequest, _$AdminCommunityContributionsContributionIdPatchRequest];

  @override
  final String wireName = r'AdminCommunityContributionsContributionIdPatchRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminCommunityContributionsContributionIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(AdminCommunityContributionsContributionIdPatchRequestActionEnum),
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
    AdminCommunityContributionsContributionIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminCommunityContributionsContributionIdPatchRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AdminCommunityContributionsContributionIdPatchRequestActionEnum),
          ) as AdminCommunityContributionsContributionIdPatchRequestActionEnum;
          result.action = valueDes;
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
  AdminCommunityContributionsContributionIdPatchRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminCommunityContributionsContributionIdPatchRequestBuilder();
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


class AdminCommunityContributionsContributionIdPatchRequestActionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'approve')
  static const AdminCommunityContributionsContributionIdPatchRequestActionEnum approve = _$adminCommunityContributionsContributionIdPatchRequestActionEnum_approve;
  @BuiltValueEnumConst(wireName: r'reject')
  static const AdminCommunityContributionsContributionIdPatchRequestActionEnum reject = _$adminCommunityContributionsContributionIdPatchRequestActionEnum_reject;

  static Serializer<AdminCommunityContributionsContributionIdPatchRequestActionEnum> get serializer => _$adminCommunityContributionsContributionIdPatchRequestActionEnumSerializer;

  const AdminCommunityContributionsContributionIdPatchRequestActionEnum._(String name): super(name);

  static BuiltSet<AdminCommunityContributionsContributionIdPatchRequestActionEnum> get values => _$adminCommunityContributionsContributionIdPatchRequestActionEnumValues;
  static AdminCommunityContributionsContributionIdPatchRequestActionEnum valueOf(String name) => _$adminCommunityContributionsContributionIdPatchRequestActionEnumValueOf(name);
}

