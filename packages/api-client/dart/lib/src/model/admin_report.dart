//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:nonlyphony_api/src/model/admin_report_variant.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_report.g.dart';

/// AdminReport
///
/// Properties:
/// * [reportId] 
/// * [variantId] 
/// * [phraseId] 
/// * [sourceText] 
/// * [category] 
/// * [note] 
/// * [status] 
/// * [variant] 
/// * [createdAt] 
@BuiltValue()
abstract class AdminReport implements Built<AdminReport, AdminReportBuilder> {
  @BuiltValueField(wireName: r'report_id')
  String? get reportId;

  @BuiltValueField(wireName: r'variant_id')
  String? get variantId;

  @BuiltValueField(wireName: r'phrase_id')
  String? get phraseId;

  @BuiltValueField(wireName: r'source_text')
  String? get sourceText;

  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'status')
  AdminReportStatusEnum? get status;
  // enum statusEnum {  open,  fixed,  rejected,  };

  @BuiltValueField(wireName: r'variant')
  AdminReportVariant? get variant;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  AdminReport._();

  factory AdminReport([void updates(AdminReportBuilder b)]) = _$AdminReport;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminReportBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminReport> get serializer => _$AdminReportSerializer();
}

class _$AdminReportSerializer implements PrimitiveSerializer<AdminReport> {
  @override
  final Iterable<Type> types = const [AdminReport, _$AdminReport];

  @override
  final String wireName = r'AdminReport';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminReport object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.reportId != null) {
      yield r'report_id';
      yield serializers.serialize(
        object.reportId,
        specifiedType: const FullType(String),
      );
    }
    if (object.variantId != null) {
      yield r'variant_id';
      yield serializers.serialize(
        object.variantId,
        specifiedType: const FullType(String),
      );
    }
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
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType(String),
      );
    }
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(AdminReportStatusEnum),
      );
    }
    if (object.variant != null) {
      yield r'variant';
      yield serializers.serialize(
        object.variant,
        specifiedType: const FullType(AdminReportVariant),
      );
    }
    if (object.createdAt != null) {
      yield r'created_at';
      yield serializers.serialize(
        object.createdAt,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminReport object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminReportBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'report_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reportId = valueDes;
          break;
        case r'variant_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.variantId = valueDes;
          break;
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
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AdminReportStatusEnum),
          ) as AdminReportStatusEnum?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        case r'variant':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AdminReportVariant),
          ) as AdminReportVariant?;
          if (valueDes == null) continue;
          result.variant.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminReport deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminReportBuilder();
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


class AdminReportStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'open')
  static const AdminReportStatusEnum open = _$adminReportStatusEnum_open;
  @BuiltValueEnumConst(wireName: r'fixed')
  static const AdminReportStatusEnum fixed = _$adminReportStatusEnum_fixed;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AdminReportStatusEnum rejected = _$adminReportStatusEnum_rejected;

  static Serializer<AdminReportStatusEnum> get serializer => _$adminReportStatusEnumSerializer;

  const AdminReportStatusEnum._(String name): super(name);

  static BuiltSet<AdminReportStatusEnum> get values => _$adminReportStatusEnumValues;
  static AdminReportStatusEnum valueOf(String name) => _$adminReportStatusEnumValueOf(name);
}

