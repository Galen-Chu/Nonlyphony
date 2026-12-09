//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tutor_ask_post_request_history_inner.g.dart';

/// TutorAskPostRequestHistoryInner
///
/// Properties:
/// * [role] 
/// * [content] 
@BuiltValue()
abstract class TutorAskPostRequestHistoryInner implements Built<TutorAskPostRequestHistoryInner, TutorAskPostRequestHistoryInnerBuilder> {
  @BuiltValueField(wireName: r'role')
  TutorAskPostRequestHistoryInnerRoleEnum? get role;
  // enum roleEnum {  user,  assistant,  };

  @BuiltValueField(wireName: r'content')
  String? get content;

  TutorAskPostRequestHistoryInner._();

  factory TutorAskPostRequestHistoryInner([void updates(TutorAskPostRequestHistoryInnerBuilder b)]) = _$TutorAskPostRequestHistoryInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TutorAskPostRequestHistoryInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TutorAskPostRequestHistoryInner> get serializer => _$TutorAskPostRequestHistoryInnerSerializer();
}

class _$TutorAskPostRequestHistoryInnerSerializer implements PrimitiveSerializer<TutorAskPostRequestHistoryInner> {
  @override
  final Iterable<Type> types = const [TutorAskPostRequestHistoryInner, _$TutorAskPostRequestHistoryInner];

  @override
  final String wireName = r'TutorAskPostRequestHistoryInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TutorAskPostRequestHistoryInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.role != null) {
      yield r'role';
      yield serializers.serialize(
        object.role,
        specifiedType: const FullType(TutorAskPostRequestHistoryInnerRoleEnum),
      );
    }
    if (object.content != null) {
      yield r'content';
      yield serializers.serialize(
        object.content,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TutorAskPostRequestHistoryInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TutorAskPostRequestHistoryInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TutorAskPostRequestHistoryInnerRoleEnum),
          ) as TutorAskPostRequestHistoryInnerRoleEnum?;
          if (valueDes == null) continue;
          result.role = valueDes;
          break;
        case r'content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.content = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TutorAskPostRequestHistoryInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TutorAskPostRequestHistoryInnerBuilder();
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


class TutorAskPostRequestHistoryInnerRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'user')
  static const TutorAskPostRequestHistoryInnerRoleEnum user = _$tutorAskPostRequestHistoryInnerRoleEnum_user;
  @BuiltValueEnumConst(wireName: r'assistant')
  static const TutorAskPostRequestHistoryInnerRoleEnum assistant = _$tutorAskPostRequestHistoryInnerRoleEnum_assistant;

  static Serializer<TutorAskPostRequestHistoryInnerRoleEnum> get serializer => _$tutorAskPostRequestHistoryInnerRoleEnumSerializer;

  const TutorAskPostRequestHistoryInnerRoleEnum._(String name): super(name);

  static BuiltSet<TutorAskPostRequestHistoryInnerRoleEnum> get values => _$tutorAskPostRequestHistoryInnerRoleEnumValues;
  static TutorAskPostRequestHistoryInnerRoleEnum valueOf(String name) => _$tutorAskPostRequestHistoryInnerRoleEnumValueOf(name);
}

