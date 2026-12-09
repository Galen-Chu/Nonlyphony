//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/tutor_ask_post_request_history_inner.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tutor_ask_post_request.g.dart';

/// TutorAskPostRequest
///
/// Properties:
/// * [variantId] 
/// * [question] 
/// * [history] 
@BuiltValue()
abstract class TutorAskPostRequest implements Built<TutorAskPostRequest, TutorAskPostRequestBuilder> {
  @BuiltValueField(wireName: r'variant_id')
  String get variantId;

  @BuiltValueField(wireName: r'question')
  String get question;

  @BuiltValueField(wireName: r'history')
  BuiltList<TutorAskPostRequestHistoryInner>? get history;

  TutorAskPostRequest._();

  factory TutorAskPostRequest([void updates(TutorAskPostRequestBuilder b)]) = _$TutorAskPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TutorAskPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TutorAskPostRequest> get serializer => _$TutorAskPostRequestSerializer();
}

class _$TutorAskPostRequestSerializer implements PrimitiveSerializer<TutorAskPostRequest> {
  @override
  final Iterable<Type> types = const [TutorAskPostRequest, _$TutorAskPostRequest];

  @override
  final String wireName = r'TutorAskPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TutorAskPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'variant_id';
    yield serializers.serialize(
      object.variantId,
      specifiedType: const FullType(String),
    );
    yield r'question';
    yield serializers.serialize(
      object.question,
      specifiedType: const FullType(String),
    );
    if (object.history != null) {
      yield r'history';
      yield serializers.serialize(
        object.history,
        specifiedType: const FullType(BuiltList, [FullType(TutorAskPostRequestHistoryInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TutorAskPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TutorAskPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'variant_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.variantId = valueDes;
          break;
        case r'question':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.question = valueDes;
          break;
        case r'history':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(TutorAskPostRequestHistoryInner)]),
          ) as BuiltList<TutorAskPostRequestHistoryInner>?;
          if (valueDes == null) continue;
          result.history.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TutorAskPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TutorAskPostRequestBuilder();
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


