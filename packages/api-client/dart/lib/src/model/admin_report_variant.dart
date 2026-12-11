//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:nonlyphony_api/src/model/lang_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_report_variant.g.dart';

/// AdminReportVariant
///
/// Properties:
/// * [lang] 
/// * [text] 
/// * [romanization] 
@BuiltValue()
abstract class AdminReportVariant implements Built<AdminReportVariant, AdminReportVariantBuilder> {
  @BuiltValueField(wireName: r'lang')
  LangCode? get lang;
  // enum langEnum {  en,  ja,  ko,  es,  fr,  de,  };

  @BuiltValueField(wireName: r'text')
  String? get text;

  @BuiltValueField(wireName: r'romanization')
  String? get romanization;

  AdminReportVariant._();

  factory AdminReportVariant([void updates(AdminReportVariantBuilder b)]) = _$AdminReportVariant;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminReportVariantBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminReportVariant> get serializer => _$AdminReportVariantSerializer();
}

class _$AdminReportVariantSerializer implements PrimitiveSerializer<AdminReportVariant> {
  @override
  final Iterable<Type> types = const [AdminReportVariant, _$AdminReportVariant];

  @override
  final String wireName = r'AdminReportVariant';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminReportVariant object, {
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
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminReportVariant object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminReportVariantBuilder result,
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
  AdminReportVariant deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminReportVariantBuilder();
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


