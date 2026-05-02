// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suspect_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SuspectResponseImpl _$$SuspectResponseImplFromJson(
  Map<String, dynamic> json,
) => _$SuspectResponseImpl(
  message: json['message'] as String,
  expression: json['expression'] as String,
  topic: json['topic'] as String? ?? 'general',
  confidence: (json['confidence'] as num?)?.toDouble() ?? 0.5,
);

Map<String, dynamic> _$$SuspectResponseImplToJson(
  _$SuspectResponseImpl instance,
) => <String, dynamic>{
  'message': instance.message,
  'expression': instance.expression,
  'topic': instance.topic,
  'confidence': instance.confidence,
};
