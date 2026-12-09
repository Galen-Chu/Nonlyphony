//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'phrases_translate_post_request.g.dart';

/// PhrasesTranslatePostRequest
///
/// Properties:
/// * [text] 
/// * [sourceLang] - 使用者手動指定時才帶；否則自動偵測
/// * [targets] 
/// * [register] 
@BuiltValue()
abstract class PhrasesTranslatePostRequest implements Built<PhrasesTranslatePostRequest, PhrasesTranslatePostRequestBuilder> {
  @BuiltValueField(wireName: r'text')
  String get text;

  /// 使用者手動指定時才帶；否則自動偵測
  @BuiltValueField(wireName: r'source_lang')
  String? get sourceLang;

  @BuiltValueField(wireName: r'targets')
  BuiltList<LangCode> get targets;

  @BuiltValueField(wireName: r'register')
  PhrasesTranslatePostRequestRegisterEnum? get register;
  // enum registerEnum {  neutral,  formal,  casual,  };

  PhrasesTranslatePostRequest._();

  factory PhrasesTranslatePostRequest([void updates(PhrasesTranslatePostRequestBuilder b)]) = _$PhrasesTranslatePostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PhrasesTranslatePostRequestBuilder b) => b
      ..register = PhrasesTranslatePostRequestRegisterEnum.valueOf('neutral');

  @BuiltValueSerializer(custom: true)
  static Serializer<PhrasesTranslatePostRequest> get serializer => _$PhrasesTranslatePostRequestSerializer();
}

class _$PhrasesTranslatePostRequestSerializer implements PrimitiveSerializer<PhrasesTranslatePostRequest> {
  @override
  final Iterable<Type> types = const [PhrasesTranslatePostRequest, _$PhrasesTranslatePostRequest];

  @override
  final String wireName = r'PhrasesTranslatePostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PhrasesTranslatePostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    if (object.sourceLang != null) {
      yield r'source_lang';
      yield serializers.serialize(
        object.sourceLang,
        specifiedType: const FullType(String),
      );
    }
    yield r'targets';
    yield serializers.serialize(
      object.targets,
      specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
    );
    if (object.register != null) {
      yield r'register';
      yield serializers.serialize(
        object.register,
        specifiedType: const FullType(PhrasesTranslatePostRequestRegisterEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PhrasesTranslatePostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PhrasesTranslatePostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'source_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceLang = valueDes;
          break;
        case r'targets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LangCode)]),
          ) as BuiltList<LangCode>;
          result.targets.replace(valueDes);
          break;
        case r'register':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PhrasesTranslatePostRequestRegisterEnum),
          ) as PhrasesTranslatePostRequestRegisterEnum?;
          if (valueDes == null) continue;
          result.register = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PhrasesTranslatePostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PhrasesTranslatePostRequestBuilder();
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


class PhrasesTranslatePostRequestRegisterEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'neutral')
  static const PhrasesTranslatePostRequestRegisterEnum neutral = _$phrasesTranslatePostRequestRegisterEnum_neutral;
  @BuiltValueEnumConst(wireName: r'formal')
  static const PhrasesTranslatePostRequestRegisterEnum formal = _$phrasesTranslatePostRequestRegisterEnum_formal;
  @BuiltValueEnumConst(wireName: r'casual')
  static const PhrasesTranslatePostRequestRegisterEnum casual = _$phrasesTranslatePostRequestRegisterEnum_casual;

  static Serializer<PhrasesTranslatePostRequestRegisterEnum> get serializer => _$phrasesTranslatePostRequestRegisterEnumSerializer;

  const PhrasesTranslatePostRequestRegisterEnum._(String name): super(name);

  static BuiltSet<PhrasesTranslatePostRequestRegisterEnum> get values => _$phrasesTranslatePostRequestRegisterEnumValues;
  static PhrasesTranslatePostRequestRegisterEnum valueOf(String name) => _$phrasesTranslatePostRequestRegisterEnumValueOf(name);
}

