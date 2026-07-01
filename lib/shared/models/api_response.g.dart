// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponse<T> _$ApiResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    ApiResponse<T>(
      success: json['success'] as bool,
      data: _$nullableGenericFromJson(json['data'], fromJsonT),
      message: json['message'] as String?,
      statusCode: (json['statusCode'] as num?)?.toInt(),
      errors: json['errors'] as String?,
      rawResponse: json['rawResponse'],
      firstClue: json['firstClue'] == null
          ? null
          : Clue.fromJson(json['firstClue'] as Map<String, dynamic>),
      isCollaborative: json['isCollaborative'] as bool? ?? false,
      collaborativeStatus: json['collaborativeStatus'] == null
          ? null
          : CollaborativeStatusInfo.fromJson(
              json['collaborativeStatus'] as Map<String, dynamic>),
      gameProgress: json['gameProgress'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ApiResponseToJson<T>(
  ApiResponse<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'success': instance.success,
      'data': _$nullableGenericToJson(instance.data, toJsonT),
      'message': instance.message,
      'statusCode': instance.statusCode,
      'errors': instance.errors,
      'rawResponse': instance.rawResponse,
      'firstClue': instance.firstClue,
      'isCollaborative': instance.isCollaborative,
      'collaborativeStatus': instance.collaborativeStatus,
      'gameProgress': instance.gameProgress,
    };

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) =>
    input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) =>
    input == null ? null : toJson(input);
