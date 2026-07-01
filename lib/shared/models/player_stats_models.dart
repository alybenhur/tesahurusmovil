// lib/shared/models/player_stats_models.dart

import 'package:json_annotation/json_annotation.dart';

part 'player_stats_models.g.dart';

@JsonSerializable()
class PlayerWinsResponse {
  final int totalWins;
  final List<PlayerWin> allWins;

  const PlayerWinsResponse({
    required this.totalWins,
    required this.allWins,
  });

  factory PlayerWinsResponse.fromJson(Map<String, dynamic> json) => _$PlayerWinsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerWinsResponseToJson(this);
}

@JsonSerializable()
class PlayerWin {
  final String achievementId;
  final GameIdObject gameId; // ✅ CAMBIO PRINCIPAL: De String a GameIdObject
  final DateTime completedAt;
  final GameWinDetails gameDetails;

  const PlayerWin({
    required this.achievementId,
    required this.gameId,
    required this.completedAt,
    required this.gameDetails,
  });

  factory PlayerWin.fromJson(Map<String, dynamic> json) => _$PlayerWinFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerWinToJson(this);
}

// ✅ CLASE NUEVA: Para manejar el objeto gameId del backend
@JsonSerializable()
class GameIdObject {
  @JsonKey(name: '_id')
  final String id;
  final String name;
  final String description;
  final String status;
  final DateTime createdAt;

  const GameIdObject({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory GameIdObject.fromJson(Map<String, dynamic> json) => _$GameIdObjectFromJson(json);
  Map<String, dynamic> toJson() => _$GameIdObjectToJson(this);
}

@JsonSerializable()
class GameWinDetails {
  final String name;
  final String description;
  final int totalClues;
  final DateTime startedAt;
  final int completionTimeMinutes;
  final String completionTimeFormatted;

  const GameWinDetails({
    required this.name,
    required this.description,
    required this.totalClues,
    required this.startedAt,
    required this.completionTimeMinutes,
    required this.completionTimeFormatted,
  });

  factory GameWinDetails.fromJson(Map<String, dynamic> json) => _$GameWinDetailsFromJson(json);
  Map<String, dynamic> toJson() => _$GameWinDetailsToJson(this);
}

@JsonSerializable()
class PlayerAchievementsStatsResponse {
  // ✅ CAMBIO: Hacer gameParticipation nullable si el backend puede devolver null
  final GameParticipation? gameParticipation; // Cambio de required a nullable
  final GameWin? gameWin; // Puede ser null si el jugador no ha ganado

  const PlayerAchievementsStatsResponse({
    this.gameParticipation, // Cambio de required a opcional
    this.gameWin,
  });

  factory PlayerAchievementsStatsResponse.fromJson(Map<String, dynamic> json) => _$PlayerAchievementsStatsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerAchievementsStatsResponseToJson(this);
}

@JsonSerializable()
class GameParticipation {
  final int count;
  final DateTime lastAchieved;
  final List<GameParticipationItem> allGames;

  const GameParticipation({
    required this.count,
    required this.lastAchieved,
    required this.allGames,
  });

  factory GameParticipation.fromJson(Map<String, dynamic> json) => _$GameParticipationFromJson(json);
  Map<String, dynamic> toJson() => _$GameParticipationToJson(this);
}

@JsonSerializable()
class GameParticipationItem {
  final String gameId;
  final String achievementId;
  final DateTime completedAt;
  final bool isWinner;
  final GameParticipationDetails gameDetails;

  const GameParticipationItem({
    required this.gameId,
    required this.achievementId,
    required this.completedAt,
    required this.isWinner,
    required this.gameDetails,
  });

  factory GameParticipationItem.fromJson(Map<String, dynamic> json) => _$GameParticipationItemFromJson(json);
  Map<String, dynamic> toJson() => _$GameParticipationItemToJson(this);
}

@JsonSerializable()
class GameParticipationDetails {
  final String name;
  final String description;
  final int totalClues;
  final DateTime startedAt;
  final int completionTimeMinutes;
  final String completionTimeFormatted;
  final PlayerGameStats playerStats;

  const GameParticipationDetails({
    required this.name,
    required this.description,
    required this.totalClues,
    required this.startedAt,
    required this.completionTimeMinutes,
    required this.completionTimeFormatted,
    required this.playerStats,
  });

  factory GameParticipationDetails.fromJson(Map<String, dynamic> json) => _$GameParticipationDetailsFromJson(json);
  Map<String, dynamic> toJson() => _$GameParticipationDetailsToJson(this);
}

@JsonSerializable()
class PlayerGameStats {
  final int cluesDiscovered;
  final int collaborativeCluesParticipated;
  final int totalParticipants;

  const PlayerGameStats({
    required this.cluesDiscovered,
    required this.collaborativeCluesParticipated,
    required this.totalParticipants,
  });

  factory PlayerGameStats.fromJson(Map<String, dynamic> json) => _$PlayerGameStatsFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerGameStatsToJson(this);
}

@JsonSerializable()
class GameWin {
  final int count;
  final DateTime lastAchieved;
  final GameParticipationDetails latestGameDetails;
  final String latestGameId;
  final String latestAchievementId;

  const GameWin({
    required this.count,
    required this.lastAchieved,
    required this.latestGameDetails,
    required this.latestGameId,
    required this.latestAchievementId,
  });

  factory GameWin.fromJson(Map<String, dynamic> json) => _$GameWinFromJson(json);
  Map<String, dynamic> toJson() => _$GameWinToJson(this);
}