//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'community_contributions_post_request.g.dart';

/// CommunityContributionsPostRequest
///
/// Properties:
/// * [sourceText] 
/// * [topic] 
/// * [cc0] - 必須明確同意 CC0 1.0 公眾領域貢獻
@BuiltValue()
abstract class CommunityContributionsPostRequest implements Built<CommunityContributionsPostRequest, CommunityContributionsPostRequestBuilder> {
  @BuiltValueField(wireName: r'source_text')
  String get sourceText;

  @BuiltValueField(wireName: r'topic')
  CommunityContributionsPostRequestTopicEnum? get topic;
  // enum topicEnum {  travel,  work,  daily,  };

  /// 必須明確同意 CC0 1.0 公眾領域貢獻
  @BuiltValueField(wireName: r'cc0')
  CommunityContributionsPostRequestCc0Enum get cc0;
  // enum cc0Enum {  true,  };

  CommunityContributionsPostRequest._();

  factory CommunityContributionsPostRequest([void updates(CommunityContributionsPostRequestBuilder b)]) = _$CommunityContributionsPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommunityContributionsPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommunityContributionsPostRequest> get serializer => _$CommunityContributionsPostRequestSerializer();
}

class _$CommunityContributionsPostRequestSerializer implements PrimitiveSerializer<CommunityContributionsPostRequest> {
  @override
  final Iterable<Type> types = const [CommunityContributionsPostRequest, _$CommunityContributionsPostRequest];

  @override
  final String wireName = r'CommunityContributionsPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommunityContributionsPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'source_text';
    yield serializers.serialize(
      object.sourceText,
      specifiedType: const FullType(String),
    );
    if (object.topic != null) {
      yield r'topic';
      yield serializers.serialize(
        object.topic,
        specifiedType: const FullType(CommunityContributionsPostRequestTopicEnum),
      );
    }
    yield r'cc0';
    yield serializers.serialize(
      object.cc0,
      specifiedType: const FullType(CommunityContributionsPostRequestCc0Enum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CommunityContributionsPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommunityContributionsPostRequestBuilder result,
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
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CommunityContributionsPostRequestTopicEnum),
          ) as CommunityContributionsPostRequestTopicEnum?;
          if (valueDes == null) continue;
          result.topic = valueDes;
          break;
        case r'cc0':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CommunityContributionsPostRequestCc0Enum),
          ) as CommunityContributionsPostRequestCc0Enum;
          result.cc0 = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommunityContributionsPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommunityContributionsPostRequestBuilder();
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


class CommunityContributionsPostRequestTopicEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'travel')
  static const CommunityContributionsPostRequestTopicEnum travel = _$communityContributionsPostRequestTopicEnum_travel;
  @BuiltValueEnumConst(wireName: r'work')
  static const CommunityContributionsPostRequestTopicEnum work = _$communityContributionsPostRequestTopicEnum_work;
  @BuiltValueEnumConst(wireName: r'daily')
  static const CommunityContributionsPostRequestTopicEnum daily = _$communityContributionsPostRequestTopicEnum_daily;

  static Serializer<CommunityContributionsPostRequestTopicEnum> get serializer => _$communityContributionsPostRequestTopicEnumSerializer;

  const CommunityContributionsPostRequestTopicEnum._(String name): super(name);

  static BuiltSet<CommunityContributionsPostRequestTopicEnum> get values => _$communityContributionsPostRequestTopicEnumValues;
  static CommunityContributionsPostRequestTopicEnum valueOf(String name) => _$communityContributionsPostRequestTopicEnumValueOf(name);
}

/// 必須明確同意 CC0 1.0 公眾領域貢獻
class CommunityContributionsPostRequestCc0Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const CommunityContributionsPostRequestCc0Enum true_ = _$communityContributionsPostRequestCc0Enum_true_;

  static Serializer<CommunityContributionsPostRequestCc0Enum> get serializer => _$communityContributionsPostRequestCc0EnumSerializer;

  const CommunityContributionsPostRequestCc0Enum._(String name): super(name);

  static BuiltSet<CommunityContributionsPostRequestCc0Enum> get values => _$communityContributionsPostRequestCc0EnumValues;
  static CommunityContributionsPostRequestCc0Enum valueOf(String name) => _$communityContributionsPostRequestCc0EnumValueOf(name);
}

