//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pronunciation_result_pitch.g.dart';

/// FR-16（P2）音高曲線（評分當下提取；數值為 Hz，null＝無聲段）
///
/// Properties:
/// * [frameMs] 
/// * [user] 
/// * [standard] 
@BuiltValue()
abstract class PronunciationResultPitch implements Built<PronunciationResultPitch, PronunciationResultPitchBuilder> {
  @BuiltValueField(wireName: r'frame_ms')
  int? get frameMs;

  @BuiltValueField(wireName: r'user')
  BuiltList<num?>? get user;

  @BuiltValueField(wireName: r'standard')
  BuiltList<num?>? get standard;

  PronunciationResultPitch._();

  factory PronunciationResultPitch([void updates(PronunciationResultPitchBuilder b)]) = _$PronunciationResultPitch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PronunciationResultPitchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PronunciationResultPitch> get serializer => _$PronunciationResultPitchSerializer();
}

class _$PronunciationResultPitchSerializer implements PrimitiveSerializer<PronunciationResultPitch> {
  @override
  final Iterable<Type> types = const [PronunciationResultPitch, _$PronunciationResultPitch];

  @override
  final String wireName = r'PronunciationResultPitch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PronunciationResultPitch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.frameMs != null) {
      yield r'frame_ms';
      yield serializers.serialize(
        object.frameMs,
        specifiedType: const FullType(int),
      );
    }
    if (object.user != null) {
      yield r'user';
      yield serializers.serialize(
        object.user,
        specifiedType: const FullType(BuiltList, [FullType.nullable(num)]),
      );
    }
    if (object.standard != null) {
      yield r'standard';
      yield serializers.serialize(
        object.standard,
        specifiedType: const FullType(BuiltList, [FullType.nullable(num)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PronunciationResultPitch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PronunciationResultPitchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'frame_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.frameMs = valueDes;
          break;
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType.nullable(num)]),
          ) as BuiltList<num?>?;
          if (valueDes == null) continue;
          result.user.replace(valueDes);
          break;
        case r'standard':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType.nullable(num)]),
          ) as BuiltList<num?>?;
          if (valueDes == null) continue;
          result.standard.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PronunciationResultPitch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PronunciationResultPitchBuilder();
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


