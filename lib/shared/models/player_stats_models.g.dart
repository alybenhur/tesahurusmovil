// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_stats_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerWinsResponse _$PlayerWinsResponseFromJson(Map<String, dynamic> json) =>
    PlayerWinsResponse(
      totalWins: (json['totalWins'] as num).toInt(),
      allWins: (json['allWins'] as List<dynamic>)
          .map((e) => PlayerWin.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PlayerWinsResponseToJson(PlayerWinsResponse instance) =>
    <String, dynamic>{
      'totalWins': instance.totalWins,
      'allWins': instance.allWins,
    };

PlayerWin _$PlayerWinFromJson(Map<String, dynamic> json) => PlayerWin(
      achievementId: json['achievementId'] as String,
      gameId: GameIdObject.fromJson(json['gameId'] as Map<String, dynamic>),
      completedAt: DateTime.parse(json['completedAt'] as String),
      gameDetails:
          GameWinDetails.fromJson(json['gameDetails'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlayerWinToJson(PlayerWin instance) => <String, dynamic>{
      'achievementId': instance.achievementId,
      'gameId': instance.gameId,
      'completedAt': instance.completedAt.toIso8601String(),
      'gameDetails': instance.gameDetails,
    };

GameIdObject _$GameIdObjectFromJson(Map<String, dynamic> json) => GameIdObject(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$GameIdObjectToJson(GameIdObject instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
    };

GameWinDetails _$GameWinDetailsFromJson(Map<String, dynamic> json) =>
    GameWinDetails(
      name: json['name'] as String,
      description: json['description'] as String,
      totalClues: (json['totalClues'] as num).toInt(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      completionTimeMinutes: (json['completionTimeMinutes'] as num).toInt(),
      completionTimeFormatted: json['completionTimeFormatted'] as String,
    );

Map<String, dynamic> _$GameWinDetailsToJson(GameWinDetails instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'totalClues': instance.totalClues,
      'startedAt': instance.startedAt.toIso8601String(),
      'completionTimeMinutes': instance.completionTimeMinutes,
      'completionTimeFormatted': instance.completionTimeFormatted,
    };

PlayerAchievementsStatsResponse _$PlayerAchievementsStatsResponseFromJson(
        Map<String, dynamic> json) =>
    PlayerAchievementsStatsResponse(
      gameParticipation: json['gameParticipation'] == null
          ? null
          : GameParticipation.fromJson(
              json['gameParticipation'] as Map<String, dynamic>),
      gameWin: json['gameWin'] == null
          ? null
          : GameWin.fromJson(json['gameWin'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlayerAchievementsStatsResponseToJson(
        PlayerAchievementsStatsResponse instance) =>
    <String, dynamic>{
      'gameParticipation': instance.gameParticipation,
      'gameWin': instance.gameWin,
    };

GameParticipation _$GameParticipationFromJson(Map<String, dynamic> json) =>
    GameParticipation(
      count: (json['count'] as num).toInt(),
      lastAchieved: DateTime.parse(json['lastAchieved'] as String),
      allGames: (json['allGames'] as List<dynamic>)
          .map((e) => GameParticipationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GameParticipationToJson(GameParticipation instance) =>
    <String, dynamic>{
      'count': instance.count,
      'lastAchieved': instance.lastAchieved.toIso8601String(),
      'allGames': instance.allGames,
    };

GameParticipationItem _$GameParticipationItemFromJson(
        Map<String, dynamic> json) =>
    GameParticipationItem(
      gameId: json['gameId'] as String,
      achievementId: json['achievementId'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      isWinner: json['isWinner'] as bool,
      gameDetails: GameParticipationDetails.fromJson(
          json['gameDetails'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameParticipationItemToJson(
        GameParticipationItem instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'achievementId': instance.achievementId,
      'completedAt': instance.completedAt.toIso8601String(),
      'isWinner': instance.isWinner,
      'gameDetails': instance.gameDetails,
    };

GameParticipationDetails _$GameParticipationDetailsFromJson(
        Map<String, dynamic> json) =>
    GameParticipationDetails(
      name: json['name'] as String,
      description: json['description'] as String,
      totalClues: (json['totalClues'] as num).toInt(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      completionTimeMinutes: (json['completionTimeMinutes'] as num).toInt(),
      completionTimeFormatted: json['completionTimeFormatted'] as String,
      playerStats:
          PlayerGameStats.fromJson(json['playerStats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameParticipationDetailsToJson(
        GameParticipationDetails instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'totalClues': instance.totalClues,
      'startedAt': instance.startedAt.toIso8601String(),
      'completionTimeMinutes': instance.completionTimeMinutes,
      'completionTimeFormatted': instance.completionTimeFormatted,
      'playerStats': instance.playerStats,
    };

PlayerGameStats _$PlayerGameStatsFromJson(Map<String, dynamic> json) =>
    PlayerGameStats(
      cluesDiscovered: (json['cluesDiscovered'] as num).toInt(),
      collaborativeCluesParticipated:
          (json['collaborativeCluesParticipated'] as num).toInt(),
      totalParticipants: (json['totalParticipants'] as num).toInt(),
    );

Map<String, dynamic> _$PlayerGameStatsToJson(PlayerGameStats instance) =>
    <String, dynamic>{
      'cluesDiscovered': instance.cluesDiscovered,
      'collaborativeCluesParticipated': instance.collaborativeCluesParticipated,
      'totalParticipants': instance.totalParticipants,
    };

GameWin _$GameWinFromJson(Map<String, dynamic> json) => GameWin(
      count: (json['count'] as num).toInt(),
      lastAchieved: DateTime.parse(json['lastAchieved'] as String),
      latestGameDetails: GameParticipationDetails.fromJson(
          json['latestGameDetails'] as Map<String, dynamic>),
      latestGameId: json['latestGameId'] as String,
      latestAchievementId: json['latestAchievementId'] as String,
    );

Map<String, dynamic> _$GameWinToJson(GameWin instance) => <String, dynamic>{
      'count': instance.count,
      'lastAchieved': instance.lastAchieved.toIso8601String(),
      'latestGameDetails': instance.latestGameDetails,
      'latestGameId': instance.latestGameId,
      'latestAchievementId': instance.latestAchievementId,
    };
