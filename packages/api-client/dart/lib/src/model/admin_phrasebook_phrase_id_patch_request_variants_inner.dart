//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_phrasebook_phrase_id_patch_request_variants_inner.g.dart';

/// AdminPhrasebookPhraseIdPatchRequestVariantsInner
///
/// Properties:
/// * [lang] 
/// * [text] 
/// * [romanization] 
@BuiltValue()
abstract class AdminPhrasebookPhraseIdPatchRequestVariantsInner implements Built<AdminPhrasebookPhraseIdPatchRequestVariantsInner, AdminPhrasebookPhraseIdPatchRequestVariantsInnerBuilder> {
  @BuiltValueField(wireName: r'lang')
  LangCode get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'text')
  String get text;

  @BuiltValueField(wireName: r'romanization')
  String? get romanization;

  AdminPhrasebookPhraseIdPatchRequestVariantsInner._();

  factory AdminPhrasebookPhraseIdPatchRequestVariantsInner([void updates(AdminPhrasebookPhraseIdPatchRequestVariantsInnerBuilder b)]) = _$AdminPhrasebookPhraseIdPatchRequestVariantsInner;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminPhrasebookPhraseIdPatchRequestVariantsInnerBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminPhrasebookPhraseIdPatchRequestVariantsInner> get serializer => _$AdminPhrasebookPhraseIdPatchRequestVariantsInnerSerializer();
}

class _$AdminPhrasebookPhraseIdPatchRequestVariantsInnerSerializer implements PrimitiveSerializer<AdminPhrasebookPhraseIdPatchRequestVariantsInner> {
  @override
  final Iterable<Type> types = const [AdminPhrasebookPhraseIdPatchRequestVariantsInner, _$AdminPhrasebookPhraseIdPatchRequestVariantsInner];

  @override
  final String wireName = r'AdminPhrasebookPhraseIdPatchRequestVariantsInner';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminPhrasebookPhraseIdPatchRequestVariantsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'lang';
    yield serializers.serialize(
      object.lang,
      specifiedType: const FullType(LangCode),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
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
    AdminPhrasebookPhraseIdPatchRequestVariantsInner object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminPhrasebookPhraseIdPatchRequestVariantsInnerBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(LangCode),
          ) as LangCode;
          result.lang = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
  AdminPhrasebookPhraseIdPatchRequestVariantsInner deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminPhrasebookPhraseIdPatchRequestVariantsInnerBuilder();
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


