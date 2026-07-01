// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_progress_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerClueProgress _$PlayerClueProgressFromJson(Map<String, dynamic> json) =>
    PlayerClueProgress(
      clueId: json['clueId'] as String,
      status: $enumDecodeNullable(_$ClueStatusEnumMap, json['status']) ??
          ClueStatus.hidden,
      discoveredAt: json['discoveredAt'] == null
          ? null
          : DateTime.parse(json['discoveredAt'] as String),
      collaborativeStatus: $enumDecodeNullable(
              _$CollaborativeClueStatusEnumMap, json['collaborativeStatus']) ??
          CollaborativeClueStatus.notParticipated,
      participatedAt: json['participatedAt'] == null
          ? null
          : DateTime.parse(json['participatedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );

Map<String, dynamic> _$PlayerClueProgressToJson(PlayerClueProgress instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'status': _$ClueStatusEnumMap[instance.status]!,
      'discoveredAt': instance.discoveredAt?.toIso8601String(),
      'collaborativeStatus':
          _$CollaborativeClueStatusEnumMap[instance.collaborativeStatus]!,
      'participatedAt': instance.participatedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
    };

const _$ClueStatusEnumMap = {
  ClueStatus.hidden: 'hidden',
  ClueStatus.discovered: 'discovered',
  ClueStatus.revealed: 'revealed',
  ClueStatus.active: 'active',
  ClueStatus.inactive: 'inactive',
  ClueStatus.draft: 'draft',
};

const _$CollaborativeClueStatusEnumMap = {
  CollaborativeClueStatus.notParticipated: 'not_participated',
  CollaborativeClueStatus.participating: 'participating',
  CollaborativeClueStatus.completed: 'completed',
  CollaborativeClueStatus.expired: 'expired',
};

PlayerProgress _$PlayerProgressFromJson(Map<String, dynamic> json) =>
    PlayerProgress(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      playerId: json['playerId'] as String,
      clues: (json['clues'] as List<dynamic>?)
              ?.map(
                  (e) => PlayerClueProgress.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
      lastActivity: DateTime.parse(json['lastActivity'] as String),
    );

Map<String, dynamic> _$PlayerProgressToJson(PlayerProgress instance) =>
    <String, dynamic>{
      'id': instance.id,
      'gameId': instance.gameId,
      'playerId': instance.playerId,
      'clues': instance.clues,
      'totalPoints': instance.totalPoints,
      'lastActivity': instance.lastActivity.toIso8601String(),
    };
