//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'community_contributions_post201_response.g.dart';

/// CommunityContributionsPost201Response
///
/// Properties:
/// * [contributionId] 
/// * [status] 
@BuiltValue()
abstract class CommunityContributionsPost201Response implements Built<CommunityContributionsPost201Response, CommunityContributionsPost201ResponseBuilder> {
  @BuiltValueField(wireName: r'contribution_id')
  String? get contributionId;

  @BuiltValueField(wireName: r'status')
  CommunityContributionsPost201ResponseStatusEnum? get status;
  // enum statusEnum {  pending,  };

  CommunityContributionsPost201Response._();

  factory CommunityContributionsPost201Response([void updates(CommunityContributionsPost201ResponseBuilder b)]) = _$CommunityContributionsPost201Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommunityContributionsPost201ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommunityContributionsPost201Response> get serializer => _$CommunityContributionsPost201ResponseSerializer();
}

class _$CommunityContributionsPost201ResponseSerializer implements PrimitiveSerializer<CommunityContributionsPost201Response> {
  @override
  final Iterable<Type> types = const [CommunityContributionsPost201Response, _$CommunityContributionsPost201Response];

  @override
  final String wireName = r'CommunityContributionsPost201Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommunityContributionsPost201Response object, {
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
        specifiedType: const FullType(CommunityContributionsPost201ResponseStatusEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CommunityContributionsPost201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommunityContributionsPost201ResponseBuilder result,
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
            specifiedType: const FullType.nullable(CommunityContributionsPost201ResponseStatusEnum),
          ) as CommunityContributionsPost201ResponseStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommunityContributionsPost201Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommunityContributionsPost201ResponseBuilder();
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


class CommunityContributionsPost201ResponseStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const CommunityContributionsPost201ResponseStatusEnum pending = _$communityContributionsPost201ResponseStatusEnum_pending;

  static Serializer<CommunityContributionsPost201ResponseStatusEnum> get serializer => _$communityContributionsPost201ResponseStatusEnumSerializer;

  const CommunityContributionsPost201ResponseStatusEnum._(String name): super(name);

  static BuiltSet<CommunityContributionsPost201ResponseStatusEnum> get values => _$communityContributionsPost201ResponseStatusEnumValues;
  static CommunityContributionsPost201ResponseStatusEnum valueOf(String name) => _$communityContributionsPost201ResponseStatusEnumValueOf(name);
}

