//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/card.dart';
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/review_log.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_post200_response.g.dart';

/// SyncPost200Response
///
/// Properties:
/// * [serverTime] 
/// * [cards] 
/// * [reviewLogs] 
@BuiltValue()
abstract class SyncPost200Response implements Built<SyncPost200Response, SyncPost200ResponseBuilder> {
  @BuiltValueField(wireName: r'server_time')
  DateTime? get serverTime;

  @BuiltValueField(wireName: r'cards')
  BuiltList<Card>? get cards;

  @BuiltValueField(wireName: r'review_logs')
  BuiltList<ReviewLog>? get reviewLogs;

  SyncPost200Response._();

  factory SyncPost200Response([void updates(SyncPost200ResponseBuilder b)]) = _$SyncPost200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncPost200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncPost200Response> get serializer => _$SyncPost200ResponseSerializer();
}

class _$SyncPost200ResponseSerializer implements PrimitiveSerializer<SyncPost200Response> {
  @override
  final Iterable<Type> types = const [SyncPost200Response, _$SyncPost200Response];

  @override
  final String wireName = r'SyncPost200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncPost200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.serverTime != null) {
      yield r'server_time';
      yield serializers.serialize(
        object.serverTime,
        specifiedType: const FullType(DateTime),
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
    SyncPost200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncPost200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'server_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.serverTime = valueDes;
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
  SyncPost200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncPost200ResponseBuilder();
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


