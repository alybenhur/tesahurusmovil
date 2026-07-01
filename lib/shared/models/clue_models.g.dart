// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clue_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateClueRequest _$CreateClueRequestFromJson(Map<String, dynamic> json) =>
    CreateClueRequest(
      title: json['title'] as String,
      description: json['description'] as String,
      idPista: json['idPista'] as String,
      type: $enumDecode(_$ClueTypeEnumMap, json['type']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      answer: json['answer'] as String?,
      imageUrl: json['imageUrl'] as String?,
      content: json['content'] as Map<String, dynamic>?,
      order: (json['order'] as num?)?.toInt() ?? 0,
      hints:
          (json['hints'] as List<dynamic>?)?.map((e) => e as String).toList(),
      pointsValue: (json['pointsValue'] as num?)?.toInt(),
      timeLimit: json['timeLimit'] == null
          ? null
          : Duration(microseconds: (json['timeLimit'] as num).toInt()),
      range: (json['range'] as num?)?.toDouble(),
      gameId: json['gameId'] as String?,
      hint: json['hint'] as String?,
      qrCode: json['qrCode'] as String?,
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      points: (json['points'] as num?)?.toInt(),
      maxTimeMinutes: (json['maxTimeMinutes'] as num?)?.toInt(),
      isRequired: json['isRequired'] as bool?,
    );

Map<String, dynamic> _$CreateClueRequestToJson(CreateClueRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'idPista': instance.idPista,
      'type': _$ClueTypeEnumMap[instance.type]!,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'answer': instance.answer,
      'imageUrl': instance.imageUrl,
      'content': instance.content,
      'order': instance.order,
      'hints': instance.hints,
      'pointsValue': instance.pointsValue,
      'timeLimit': instance.timeLimit?.inMicroseconds,
      'range': instance.range,
      'gameId': instance.gameId,
      'hint': instance.hint,
      'qrCode': instance.qrCode,
      'location': instance.location,
      'points': instance.points,
      'maxTimeMinutes': instance.maxTimeMinutes,
      'isRequired': instance.isRequired,
    };

const _$ClueTypeEnumMap = {
  ClueType.location: 'location',
  ClueType.qr: 'qr',
  ClueType.riddle: 'riddle',
  ClueType.photo: 'photo',
  ClueType.text: 'text',
  ClueType.multiple_choice: 'multiple_choice',
};

UpdateClueRequest _$UpdateClueRequestFromJson(Map<String, dynamic> json) =>
    UpdateClueRequest(
      title: json['title'] as String?,
      description: json['description'] as String?,
      type: $enumDecodeNullable(_$ClueTypeEnumMap, json['type']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      answer: json['answer'] as String?,
      imageUrl: json['imageUrl'] as String?,
      content: json['content'] as Map<String, dynamic>?,
      order: (json['order'] as num?)?.toInt(),
      hints:
          (json['hints'] as List<dynamic>?)?.map((e) => e as String).toList(),
      pointsValue: (json['pointsValue'] as num?)?.toInt(),
      timeLimit: json['timeLimit'] == null
          ? null
          : Duration(microseconds: (json['timeLimit'] as num).toInt()),
      status: $enumDecodeNullable(_$ClueStatusEnumMap, json['status']),
      range: (json['range'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$UpdateClueRequestToJson(UpdateClueRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'type': _$ClueTypeEnumMap[instance.type],
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'answer': instance.answer,
      'imageUrl': instance.imageUrl,
      'content': instance.content,
      'order': instance.order,
      'hints': instance.hints,
      'pointsValue': instance.pointsValue,
      'timeLimit': instance.timeLimit?.inMicroseconds,
      'status': _$ClueStatusEnumMap[instance.status],
      'range': instance.range,
    };

const _$ClueStatusEnumMap = {
  ClueStatus.hidden: 'hidden',
  ClueStatus.discovered: 'discovered',
  ClueStatus.revealed: 'revealed',
  ClueStatus.active: 'active',
  ClueStatus.inactive: 'inactive',
  ClueStatus.draft: 'draft',
};

CompleteClueRequest _$CompleteClueRequestFromJson(Map<String, dynamic> json) =>
    CompleteClueRequest(
      playerId: json['playerId'] as String,
      answer: json['answer'] as String?,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$CompleteClueRequestToJson(
        CompleteClueRequest instance) =>
    <String, dynamic>{
      'playerId': instance.playerId,
      'answer': instance.answer,
      'additionalData': instance.additionalData,
    };

ClueLocation _$ClueLocationFromJson(Map<String, dynamic> json) => ClueLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      description: json['description'] as String?,
      range: (json['range'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ClueLocationToJson(ClueLocation instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
      'description': instance.description,
      'range': instance.range,
    };

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      radius: (json['radius'] as num?)?.toDouble() ?? 50.0,
      address: json['address'] as String?,
      placeName: json['placeName'] as String?,
    );

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'radius': instance.radius,
      'address': instance.address,
      'placeName': instance.placeName,
    };

DiscoverClueRequest _$DiscoverClueRequestFromJson(Map<String, dynamic> json) =>
    DiscoverClueRequest(
      gameId: json['gameId'] as String,
      clueId: json['clueId'] as String,
      playerId: json['playerId'] as String,
      discoveredAt: json['discoveredAt'] == null
          ? null
          : DateTime.parse(json['discoveredAt'] as String),
    );

Map<String, dynamic> _$DiscoverClueRequestToJson(
        DiscoverClueRequest instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'clueId': instance.clueId,
      'playerId': instance.playerId,
      'discoveredAt': instance.discoveredAt?.toIso8601String(),
    };

ClueFilters _$ClueFiltersFromJson(Map<String, dynamic> json) => ClueFilters(
      gameId: json['gameId'] as String?,
      status: $enumDecodeNullable(_$ClueStatusEnumMap, json['status']),
      createdBy: json['createdBy'] as String?,
      createdAfter: json['createdAfter'] == null
          ? null
          : DateTime.parse(json['createdAfter'] as String),
      createdBefore: json['createdBefore'] == null
          ? null
          : DateTime.parse(json['createdBefore'] as String),
    );

Map<String, dynamic> _$ClueFiltersToJson(ClueFilters instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'status': _$ClueStatusEnumMap[instance.status],
      'createdBy': instance.createdBy,
      'createdAfter': instance.createdAfter?.toIso8601String(),
      'createdBefore': instance.createdBefore?.toIso8601String(),
    };

ClueCompletionResult _$ClueCompletionResultFromJson(
        Map<String, dynamic> json) =>
    ClueCompletionResult(
      clueId: json['clueId'] as String,
      playerId: json['playerId'] as String,
      completed: json['completed'] as bool,
      pointsEarned: (json['pointsEarned'] as num).toInt(),
      completedAt: DateTime.parse(json['completedAt'] as String),
    );

Map<String, dynamic> _$ClueCompletionResultToJson(
        ClueCompletionResult instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'playerId': instance.playerId,
      'completed': instance.completed,
      'pointsEarned': instance.pointsEarned,
      'completedAt': instance.completedAt.toIso8601String(),
    };

ClueProgress _$ClueProgressFromJson(Map<String, dynamic> json) => ClueProgress(
      gameId: json['gameId'] as String,
      playerId: json['playerId'] as String,
      totalClues: (json['totalClues'] as num).toInt(),
      discoveredClues: (json['discoveredClues'] as num).toInt(),
      completedClues: (json['completedClues'] as num).toInt(),
      progressPercentage: (json['progressPercentage'] as num).toDouble(),
    );

Map<String, dynamic> _$ClueProgressToJson(ClueProgress instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'playerId': instance.playerId,
      'totalClues': instance.totalClues,
      'discoveredClues': instance.discoveredClues,
      'completedClues': instance.completedClues,
      'progressPercentage': instance.progressPercentage,
    };

ClueStats _$ClueStatsFromJson(Map<String, dynamic> json) => ClueStats(
      clueId: json['clueId'] as String,
      totalAttempts: (json['totalAttempts'] as num).toInt(),
      successfulAttempts: (json['successfulAttempts'] as num).toInt(),
      successRate: (json['successRate'] as num).toDouble(),
      averageCompletionTime: Duration(
          microseconds: (json['averageCompletionTime'] as num).toInt()),
    );

Map<String, dynamic> _$ClueStatsToJson(ClueStats instance) => <String, dynamic>{
      'clueId': instance.clueId,
      'totalAttempts': instance.totalAttempts,
      'successfulAttempts': instance.successfulAttempts,
      'successRate': instance.successRate,
      'averageCompletionTime': instance.averageCompletionTime.inMicroseconds,
    };

ClueValidation _$ClueValidationFromJson(Map<String, dynamic> json) =>
    ClueValidation(
      clueId: json['clueId'] as String,
      userId: json['userId'] as String,
      isValid: json['isValid'] as bool,
      errorMessage: json['errorMessage'] as String?,
      validatedAt: DateTime.parse(json['validatedAt'] as String),
      validationData: json['validationData'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ClueValidationToJson(ClueValidation instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'userId': instance.userId,
      'isValid': instance.isValid,
      'errorMessage': instance.errorMessage,
      'validatedAt': instance.validatedAt.toIso8601String(),
      'validationData': instance.validationData,
    };

ClueDiscovery _$ClueDiscoveryFromJson(Map<String, dynamic> json) =>
    ClueDiscovery(
      id: json['id'] as String,
      clueId: json['clueId'] as String,
      userId: json['userId'] as String,
      gameId: json['gameId'] as String,
      discoveredAt: DateTime.parse(json['discoveredAt'] as String),
      timeSpent: (json['timeSpent'] as num).toInt(),
      pointsEarned: (json['pointsEarned'] as num).toInt(),
      discoveryLocation: json['discoveryLocation'] == null
          ? null
          : Location.fromJson(
              json['discoveryLocation'] as Map<String, dynamic>),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ClueDiscoveryToJson(ClueDiscovery instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clueId': instance.clueId,
      'userId': instance.userId,
      'gameId': instance.gameId,
      'discoveredAt': instance.discoveredAt.toIso8601String(),
      'timeSpent': instance.timeSpent,
      'pointsEarned': instance.pointsEarned,
      'discoveryLocation': instance.discoveryLocation,
      'metadata': instance.metadata,
    };

Clue _$ClueFromJson(Map<String, dynamic> json) => Clue(
      id: json['_id'] as String?,
      gameId: json['gameId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      idPista: json['idPista'] as String,
      hint: json['hint'] as String?,
      location: json['location'] == null
          ? null
          : ClueLocation.fromJson(json['location'] as Map<String, dynamic>),
      qrCode: json['qrCode'] as String?,
      order: (json['order'] as num).toInt(),
      isCompleted: json['isCompleted'] as bool? ?? false,
      status: $enumDecode(_$ClueStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      discoveredBy: json['discoveredBy'] as String?,
      discoveredAt: json['discoveredAt'] == null
          ? null
          : DateTime.parse(json['discoveredAt'] as String),
      radius: (json['radius'] as num?)?.toDouble(),
      answer: json['answer'] as String?,
      imageUrl: json['imageUrl'] as String?,
      content: json['content'] as Map<String, dynamic>?,
      hints:
          (json['hints'] as List<dynamic>?)?.map((e) => e as String).toList(),
      pointsValue: (json['pointsValue'] as num?)?.toInt(),
      timeLimit: (json['timeLimit'] as num?)?.toInt(),
      type: $enumDecode(_$ClueTypeEnumMap, json['type']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      range: (json['range'] as num?)?.toDouble(),
      createdBy: json['createdBy'] as String?,
      points: (json['points'] as num?)?.toInt(),
      maxTimeMinutes: (json['maxTimeMinutes'] as num?)?.toInt(),
      isRequired: json['isRequired'] as bool?,
      isCollaborative: json['isCollaborative'] as bool?,
    );

Map<String, dynamic> _$ClueToJson(Clue instance) => <String, dynamic>{
      '_id': instance.id,
      'gameId': instance.gameId,
      'title': instance.title,
      'description': instance.description,
      'idPista': instance.idPista,
      'hint': instance.hint,
      'location': instance.location,
      'qrCode': instance.qrCode,
      'order': instance.order,
      'isCompleted': instance.isCompleted,
      'status': _$ClueStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'discoveredBy': instance.discoveredBy,
      'discoveredAt': instance.discoveredAt?.toIso8601String(),
      'radius': instance.radius,
      'answer': instance.answer,
      'imageUrl': instance.imageUrl,
      'content': instance.content,
      'isCollaborative': instance.isCollaborative,
      'hints': instance.hints,
      'pointsValue': instance.pointsValue,
      'timeLimit': instance.timeLimit,
      'type': _$ClueTypeEnumMap[instance.type]!,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'range': instance.range,
      'createdBy': instance.createdBy,
      'points': instance.points,
      'maxTimeMinutes': instance.maxTimeMinutes,
      'isRequired': instance.isRequired,
    };

CollaborativeStatus _$CollaborativeStatusFromJson(Map<String, dynamic> json) =>
    CollaborativeStatus(
      status: json['status'] as String,
      currentParticipants: (json['currentParticipants'] as num).toInt(),
      requiredParticipants: (json['requiredParticipants'] as num).toInt(),
      timeRemainingMinutes: (json['timeRemainingMinutes'] as num).toInt(),
      playersNeeded: (json['playersNeeded'] as num).toInt(),
      message: json['message'] as String,
      clueId: json['clueId'] as String?,
      gameId: json['gameId'] as String?,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$CollaborativeStatusToJson(
        CollaborativeStatus instance) =>
    <String, dynamic>{
      'status': instance.status,
      'currentParticipants': instance.currentParticipants,
      'requiredParticipants': instance.requiredParticipants,
      'timeRemainingMinutes': instance.timeRemainingMinutes,
      'playersNeeded': instance.playersNeeded,
      'message': instance.message,
      'clueId': instance.clueId,
      'gameId': instance.gameId,
      'expiresAt': instance.expiresAt?.toIso8601String(),
    };

CollaborativeClueStatus _$CollaborativeClueStatusFromJson(
        Map<String, dynamic> json) =>
    CollaborativeClueStatus(
      clueId: json['clueId'] as String,
      state: $enumDecode(_$CollaborativeClueStateEnumMap, json['state']),
      currentReadings: (json['currentReadings'] as num).toInt(),
      requiredReadings: (json['requiredReadings'] as num).toInt(),
      timeRemainingMs: (json['timeRemainingMs'] as num?)?.toInt(),
      readingPlayerIds: (json['readingPlayerIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      canStartNewAttempt: json['canStartNewAttempt'] as bool? ?? false,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CollaborativeClueStatusToJson(
        CollaborativeClueStatus instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'state': _$CollaborativeClueStateEnumMap[instance.state]!,
      'currentReadings': instance.currentReadings,
      'requiredReadings': instance.requiredReadings,
      'timeRemainingMs': instance.timeRemainingMs,
      'readingPlayerIds': instance.readingPlayerIds,
      'canStartNewAttempt': instance.canStartNewAttempt,
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$CollaborativeClueStateEnumMap = {
  CollaborativeClueState.waiting: 'waiting',
  CollaborativeClueState.active: 'active',
  CollaborativeClueState.completed: 'completed',
  CollaborativeClueState.expired: 'expired',
};

ReadCollaborativeClueResponse _$ReadCollaborativeClueResponseFromJson(
        Map<String, dynamic> json) =>
    ReadCollaborativeClueResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      wasCompleted: json['wasCompleted'] as bool? ?? false,
      status: json['status'] == null
          ? null
          : CollaborativeClueStatus.fromJson(
              json['status'] as Map<String, dynamic>),
      pointsEarned: (json['pointsEarned'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ReadCollaborativeClueResponseToJson(
        ReadCollaborativeClueResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'wasCompleted': instance.wasCompleted,
      'status': instance.status,
      'pointsEarned': instance.pointsEarned,
    };

ReadCollaborativeClueRequest _$ReadCollaborativeClueRequestFromJson(
        Map<String, dynamic> json) =>
    ReadCollaborativeClueRequest(
      gameId: json['gameId'] as String,
      clueId: json['clueId'] as String,
      playerId: json['playerId'] as String,
    );

Map<String, dynamic> _$ReadCollaborativeClueRequestToJson(
        ReadCollaborativeClueRequest instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'clueId': instance.clueId,
      'playerId': instance.playerId,
    };

CollaborativeStatusInfo _$CollaborativeStatusInfoFromJson(
        Map<String, dynamic> json) =>
    CollaborativeStatusInfo(
      status: json['status'] as String,
      currentParticipants: (json['currentParticipants'] as num).toInt(),
      requiredParticipants: (json['requiredParticipants'] as num).toInt(),
      timeRemainingSeconds: (json['timeRemainingSeconds'] as num).toInt(),
      message: json['message'] as String,
      isWaiting: json['isWaiting'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isExpired: json['isExpired'] as bool? ?? false,
      playersNeeded: (json['playersNeeded'] as num).toInt(),
      canJoin: json['canJoin'] as bool? ?? true,
    );

Map<String, dynamic> _$CollaborativeStatusInfoToJson(
        CollaborativeStatusInfo instance) =>
    <String, dynamic>{
      'status': instance.status,
      'currentParticipants': instance.currentParticipants,
      'requiredParticipants': instance.requiredParticipants,
      'timeRemainingSeconds': instance.timeRemainingSeconds,
      'message': instance.message,
      'isWaiting': instance.isWaiting,
      'isCompleted': instance.isCompleted,
      'isExpired': instance.isExpired,
      'playersNeeded': instance.playersNeeded,
      'canJoin': instance.canJoin,
    };

UpdateClueResponse _$UpdateClueResponseFromJson(Map<String, dynamic> json) =>
    UpdateClueResponse(
      clue: Clue.fromJson(json['clue'] as Map<String, dynamic>),
      gameId: json['gameId'] as String,
      updatedFields: (json['updatedFields'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$UpdateClueResponseToJson(UpdateClueResponse instance) =>
    <String, dynamic>{
      'clue': instance.clue,
      'gameId': instance.gameId,
      'updatedFields': instance.updatedFields,
    };
