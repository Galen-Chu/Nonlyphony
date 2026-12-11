//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/admin_phrasebook_entry_variants_inner.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_phrasebook_entry.g.dart';

/// AdminPhrasebookEntry
///
/// Properties:
/// * [phraseId] 
/// * [sourceText] 
/// * [sourceLang] 
/// * [topic] 
/// * [active] 
/// * [variants] 
@BuiltValue()
abstract class AdminPhrasebookEntry implements Built<AdminPhrasebookEntry, AdminPhrasebookEntryBuilder> {
  @BuiltValueField(wireName: r'phrase_id')
  String? get phraseId;

  @BuiltValueField(wireName: r'source_text')
  String? get sourceText;

  @BuiltValueField(wireName: r'source_lang')
  String? get sourceLang;

  @BuiltValueField(wireName: r'topic')
  String? get topic;

  @BuiltValueField(wireName: r'active')
  bool? get active;

  @BuiltValueField(wireName: r'variants')
  BuiltList<AdminPhrasebookEntryVariantsInner>? get variants;

  AdminPhrasebookEntry._();

  factory AdminPhrasebookEntry([void updates(AdminPhrasebookEntryBuilder b)]) = _$AdminPhrasebookEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminPhrasebookEntryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminPhrasebookEntry> get serializer => _$AdminPhrasebookEntrySerializer();
}

class _$AdminPhrasebookEntrySerializer implements PrimitiveSerializer<AdminPhrasebookEntry> {
  @override
  final Iterable<Type> types = const [AdminPhrasebookEntry, _$AdminPhrasebookEntry];

  @override
  final String wireName = r'AdminPhrasebookEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminPhrasebookEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.phraseId != null) {
      yield r'phrase_id';
      yield serializers.serialize(
        object.phraseId,
        specifiedType: const FullType(String),
      );
    }
    if (object.sourceText != null) {
      yield r'source_text';
      yield serializers.serialize(
        object.sourceText,
        specifiedType: const FullType(String),
      );
    }
    if (object.sourceLang != null) {
      yield r'source_lang';
      yield serializers.serialize(
        object.sourceLang,
        specifiedType: const FullType(String),
      );
    }
    if (object.topic != null) {
      yield r'topic';
      yield serializers.serialize(
        object.topic,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.active != null) {
      yield r'active';
      yield serializers.serialize(
        object.active,
        specifiedType: const FullType(bool),
      );
    }
    if (object.variants != null) {
      yield r'variants';
      yield serializers.serialize(
        object.variants,
        specifiedType: const FullType(BuiltList, [FullType(AdminPhrasebookEntryVariantsInner)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminPhrasebookEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminPhrasebookEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'phrase_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.phraseId = valueDes;
          break;
        case r'source_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceText = valueDes;
          break;
        case r'source_lang':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sourceLang = valueDes;
          break;
        case r'topic':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.topic = valueDes;
          break;
        case r'active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.active = valueDes;
          break;
        case r'variants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AdminPhrasebookEntryVariantsInner)]),
          ) as BuiltList<AdminPhrasebookEntryVariantsInner>?;
          if (valueDes == null) continue;
          result.variants.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminPhrasebookEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminPhrasebookEntryBuilder();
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


