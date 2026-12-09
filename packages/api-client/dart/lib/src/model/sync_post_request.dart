//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/card.dart';
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/review_log.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_post_request.g.dart';

/// SyncPostRequest
///
/// Properties:
/// * [since] - 上次同步時間
/// * [cards] 
/// * [reviewLogs] 
@BuiltValue()
abstract class SyncPostRequest implements Built<SyncPostRequest, SyncPostRequestBuilder> {
  /// 上次同步時間
  @BuiltValueField(wireName: r'since')
  DateTime? get since;

  @BuiltValueField(wireName: r'cards')
  BuiltList<Card>? get cards;

  @BuiltValueField(wireName: r'review_logs')
  BuiltList<ReviewLog>? get reviewLogs;

  SyncPostRequest._();

  factory SyncPostRequest([void updates(SyncPostRequestBuilder b)]) = _$SyncPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncPostRequest> get serializer => _$SyncPostRequestSerializer();
}

class _$SyncPostRequestSerializer implements PrimitiveSerializer<SyncPostRequest> {
  @override
  final Iterable<Type> types = const [SyncPostRequest, _$SyncPostRequest];

  @override
  final String wireName = r'SyncPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.since != null) {
      yield r'since';
      yield serializers.serialize(
        object.since,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.cards != null) {
      yield r'cards';
      yield serializers.serialize(
        object.cards,
        specifiedType: const FullType(BuiltList, [FullType(Card)]),
      );
    }
    if (object.reviewLogs != null) {
      yield r'review_logs';
      yield serializers.serialize(
        object.reviewLogs,
        specifiedType: const FullType(BuiltList, [FullType(ReviewLog)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'since':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.since = valueDes;
          break;
        case r'cards':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Card)]),
          ) as BuiltList<Card>?;
          if (valueDes == null) continue;
          result.cards.replace(valueDes);
          break;
        case r'review_logs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ReviewLog)]),
          ) as BuiltList<ReviewLog>?;
          if (valueDes == null) continue;
          result.reviewLogs.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncPostRequestBuilder();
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


