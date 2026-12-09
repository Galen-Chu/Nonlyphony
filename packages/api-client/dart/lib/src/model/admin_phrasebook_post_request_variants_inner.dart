//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_phrasebook_post_request_variants_inner.g.dart';

/// AdminPhrasebookPostRequestVariantsInner
///
/// Properties:
/// * [lang] 
/// * [text] 
/// * [romanization] 
@BuiltValue()
abstract class AdminPhrasebookPostRequestVariantsInner implements Built<AdminPhrasebookPostRequestVariantsInner, AdminPhrasebookPostRequestVariantsInnerBuilder> {
  @BuiltValueField(wireName: r'lang')
  LangCode? get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'text')
  String? get text;

  @BuiltValueField(wireName: r'romanization')
  String? get romanization;

  AdminPhrasebookPostRequestVariantsInner._();

  factory AdminPhrasebookPostRequestVariantsInner([void updates(AdminPhrasebookPostRequestVariantsInnerBuilder b)]) = _$AdminPhrasebookPostRequestVariantsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminPhrasebookPostRequestVariantsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminPhrasebookPostRequestVariantsInner> get serializer => _$AdminPhrasebookPostRequestVariantsInnerSerializer();
}

class _$AdminPhrasebookPostRequestVariantsInnerSerializer implements PrimitiveSerializer<AdminPhrasebookPostRequestVariantsInner> {
  @override
  final Iterable<Type> types = const [AdminPhrasebookPostRequestVariantsInner, _$AdminPhrasebookPostRequestVariantsInner];

  @override
  final String wireName = r'AdminPhrasebookPostRequestVariantsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminPhrasebookPostRequestVariantsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.lang != null) {
      yield r'lang';
      yield serializers.serialize(
        object.lang,
        specifiedType: const FullType(LangCode),
      );
    }
    if (object.text != null) {
      yield r'text';
      yield serializers.serialize(
        object.text,
        specifiedType: const FullType(String),
      );
    }
    if (object.romanization != null) {
      yield r'romanization';
      yield serializers.serialize(
        object.romanization,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminPhrasebookPostRequestVariantsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminPhrasebookPostRequestVariantsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LangCode),
          ) as LangCode?;
          if (valueDes == null) continue;
          result.lang = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.text = valueDes;
          break;
        case r'romanization':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.romanization = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminPhrasebookPostRequestVariantsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminPhrasebookPostRequestVariantsInnerBuilder();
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


