//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_reports_report_id_patch_request.g.dart';

/// AdminReportsReportIdPatchRequest
///
/// Properties:
/// * [status] 
/// * [correctedText] 
/// * [correctedRomanization] 
@BuiltValue()
abstract class AdminReportsReportIdPatchRequest implements Built<AdminReportsReportIdPatchRequest, AdminReportsReportIdPatchRequestBuilder> {
  @BuiltValueField(wireName: r'status')
  AdminReportsReportIdPatchRequestStatusEnum get status;
  // enum statusEnum {  fixed,  rejected,  };

  @BuiltValueField(wireName: r'corrected_text')
  String? get correctedText;

  @BuiltValueField(wireName: r'corrected_romanization')
  String? get correctedRomanization;

  AdminReportsReportIdPatchRequest._();

  factory AdminReportsReportIdPatchRequest([void updates(AdminReportsReportIdPatchRequestBuilder b)]) = _$AdminReportsReportIdPatchRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminReportsReportIdPatchRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminReportsReportIdPatchRequest> get serializer => _$AdminReportsReportIdPatchRequestSerializer();
}

class _$AdminReportsReportIdPatchRequestSerializer implements PrimitiveSerializer<AdminReportsReportIdPatchRequest> {
  @override
  final Iterable<Type> types = const [AdminReportsReportIdPatchRequest, _$AdminReportsReportIdPatchRequest];

  @override
  final String wireName = r'AdminReportsReportIdPatchRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminReportsReportIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AdminReportsReportIdPatchRequestStatusEnum),
    );
    if (object.correctedText != null) {
      yield r'corrected_text';
      yield serializers.serialize(
        object.correctedText,
        specifiedType: const FullType(String),
      );
    }
    if (object.correctedRomanization != null) {
      yield r'corrected_romanization';
      yield serializers.serialize(
        object.correctedRomanization,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminReportsReportIdPatchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminReportsReportIdPatchRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AdminReportsReportIdPatchRequestStatusEnum),
          ) as AdminReportsReportIdPatchRequestStatusEnum;
          result.status = valueDes;
          break;
        case r'corrected_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.correctedText = valueDes;
          break;
        case r'corrected_romanization':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.correctedRomanization = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminReportsReportIdPatchRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminReportsReportIdPatchRequestBuilder();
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


class AdminReportsReportIdPatchRequestStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'fixed')
  static const AdminReportsReportIdPatchRequestStatusEnum fixed = _$adminReportsReportIdPatchRequestStatusEnum_fixed;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AdminReportsReportIdPatchRequestStatusEnum rejected = _$adminReportsReportIdPatchRequestStatusEnum_rejected;

  static Serializer<AdminReportsReportIdPatchRequestStatusEnum> get serializer => _$adminReportsReportIdPatchRequestStatusEnumSerializer;

  const AdminReportsReportIdPatchRequestStatusEnum._(String name): super(name);

  static BuiltSet<AdminReportsReportIdPatchRequestStatusEnum> get values => _$adminReportsReportIdPatchRequestStatusEnumValues;
  static AdminReportsReportIdPatchRequestStatusEnum valueOf(String name) => _$adminReportsReportIdPatchRequestStatusEnumValueOf(name);
}

