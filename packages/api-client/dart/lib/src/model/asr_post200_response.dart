//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asr_post200_response.g.dart';

/// AsrPost200Response
///
/// Properties:
/// * [text] 
/// * [detectedLang] 
/// * [confidence] 
@BuiltValue()
abstract class AsrPost200Response implements Built<AsrPost200Response, AsrPost200ResponseBuilder> {
  @BuiltValueField(wireName: r'text')
  String? get text;

  @BuiltValueField(wireName: r'detected_lang')
  String? get detectedLang;

  @BuiltValueField(wireName: r'confidence')
  num? get confidence;

  AsrPost200Response._();

  factory AsrPost200Response([void updates(AsrPost200ResponseBuilder b)]) = _$AsrPost200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AsrPost200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AsrPost200Response> get serializer => _$AsrPost200ResponseSerializer();
}

class _$AsrPost200ResponseSerializer implements PrimitiveSerializer<AsrPost200Response> {
  @override
  final Iterable<Type> types = const [AsrPost200Response, _$AsrPost200Response];

  @override
  final String wireName = r'AsrPost200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AsrPost200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.text != null) {
      yield r'text';
      yield serializers.serialize(
        object.text,
        specifiedType: const FullType(String),
      );
    }
    if (object.detectedLang != null) {
      yield r'detected_lang';
      yield serializers.serialize(
        object.detectedLang,
        specifiedType: const FullType(String),
      );
    }
    if (object.confidence != null) {
      yield r'confidence';
      yield serializers.serialize(
        object.confidence,
        specifiedType: const FullType(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AsrPost200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AsrPost200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.text = valueDes;
          break;
        case r'detected_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.detectedLang = valueDes;
          break;
        case r'confidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.confidence = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AsrPost200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AsrPost200ResponseBuilder();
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


