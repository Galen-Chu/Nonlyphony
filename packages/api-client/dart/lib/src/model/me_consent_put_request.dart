//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me_consent_put_request.g.dart';

/// MeConsentPutRequest
///
/// Properties:
/// * [research] 
/// * [keepRecordings] 
@BuiltValue()
abstract class MeConsentPutRequest implements Built<MeConsentPutRequest, MeConsentPutRequestBuilder> {
  @BuiltValueField(wireName: r'research')
  bool? get research;

  @BuiltValueField(wireName: r'keep_recordings')
  bool? get keepRecordings;

  MeConsentPutRequest._();

  factory MeConsentPutRequest([void updates(MeConsentPutRequestBuilder b)]) = _$MeConsentPutRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeConsentPutRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MeConsentPutRequest> get serializer => _$MeConsentPutRequestSerializer();
}

class _$MeConsentPutRequestSerializer implements PrimitiveSerializer<MeConsentPutRequest> {
  @override
  final Iterable<Type> types = const [MeConsentPutRequest, _$MeConsentPutRequest];

  @override
  final String wireName = r'MeConsentPutRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MeConsentPutRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.research != null) {
      yield r'research';
      yield serializers.serialize(
        object.research,
        specifiedType: const FullType(bool),
      );
    }
    if (object.keepRecordings != null) {
      yield r'keep_recordings';
      yield serializers.serialize(
        object.keepRecordings,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MeConsentPutRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeConsentPutRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'research':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.research = valueDes;
          break;
        case r'keep_recordings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.keepRecordings = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MeConsentPutRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeConsentPutRequestBuilder();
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


