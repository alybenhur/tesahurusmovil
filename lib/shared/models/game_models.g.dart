// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Game _$GameFromJson(Map<String, dynamic> json) => Game(
      id: json['_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String,
      adminId: json['adminId'] as String,
      status: $enumDecode(_$GameStatusEnumMap, json['status']),
      playerIds:
          (json['playerIds'] as List<dynamic>).map((e) => e as String).toList(),
      clues:
          (json['clues'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              [],
      startedAt: json['startedAt'] == null
          ? null
          : DateTime.parse(json['startedAt'] as String),
      finishedAt: json['finishedAt'] == null
          ? null
          : DateTime.parse(json['finishedAt'] as String),
      maxPlayers: (json['maxPlayers'] as num).toInt(),
      revealDelayMs: (json['revealDelayMs'] as num).toInt(),
      gameArea: json['gameArea'] == null
          ? null
          : GameArea.fromJson(json['gameArea'] as Map<String, dynamic>),
      metadata: json['metadata'] == null
          ? null
          : GameMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      totalClues: (json['totalClues'] as num?)?.toInt() ?? 0,
      completedClues: (json['completedClues'] as num?)?.toInt() ?? 0,
      discoveredClues: (json['discoveredClues'] as List<dynamic>?)
              ?.map((e) => Clue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      discoveredCluesCount:
          (json['discoveredCluesCount'] as num?)?.toInt() ?? 0,
      difficulty:
          $enumDecodeNullable(_$GameDifficultyEnumMap, json['difficulty']),
      currentPlayers: (json['currentPlayers'] as num).toInt(),
      createdBy: json['createdBy'] as String?,
      auction: json['auction'] == null
          ? null
          : Auction.fromJson(json['auction'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameToJson(Game instance) => <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'adminId': instance.adminId,
      'status': _$GameStatusEnumMap[instance.status]!,
      'playerIds': instance.playerIds,
      'clues': instance.clues,
      'startedAt': instance.startedAt?.toIso8601String(),
      'finishedAt': instance.finishedAt?.toIso8601String(),
      'maxPlayers': instance.maxPlayers,
      'revealDelayMs': instance.revealDelayMs,
      'gameArea': instance.gameArea,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'totalClues': instance.totalClues,
      'completedClues': instance.completedClues,
      'discoveredClues': instance.discoveredClues,
      'discoveredCluesCount': instance.discoveredCluesCount,
      'difficulty': _$GameDifficultyEnumMap[instance.difficulty],
      'currentPlayers': instance.currentPlayers,
      'createdBy': instance.createdBy,
      'auction': instance.auction,
    };

const _$GameStatusEnumMap = {
  GameStatus.waiting: 'waiting',
  GameStatus.active: 'active',
  GameStatus.completed: 'completed',
  GameStatus.paused: 'paused',
  GameStatus.cancelled: 'cancelled',
};

const _$GameDifficultyEnumMap = {
  GameDifficulty.easy: 'easy',
  GameDifficulty.medium: 'medium',
  GameDifficulty.hard: 'hard',
};

PlayerGameProgress _$PlayerGameProgressFromJson(Map<String, dynamic> json) =>
    PlayerGameProgress(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String,
      discoveredClues: (json['discoveredClues'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      completedClues: (json['completedClues'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      totalPoints: (json['totalPoints'] as num).toInt(),
      currentPoints: (json['currentPoints'] as num).toInt(),
      status: $enumDecode(_$GameStatusEnumMap, json['status']),
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      lastActivity: json['lastActivity'] == null
          ? null
          : DateTime.parse(json['lastActivity'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
      progressPercentage: (json['progressPercentage'] as num).toDouble(),
      totalClues: (json['totalClues'] as num).toInt(),
      totalTime: json['totalTime'] == null
          ? null
          : Duration(microseconds: (json['totalTime'] as num).toInt()),
      currentPosition: (json['currentPosition'] as num).toInt(),
    );

Map<String, dynamic> _$PlayerGameProgressToJson(PlayerGameProgress instance) =>
    <String, dynamic>{
      'id': instance.id,
      'gameId': instance.gameId,
      'playerId': instance.playerId,
      'playerName': instance.playerName,
      'discoveredClues': instance.discoveredClues,
      'completedClues': instance.completedClues,
      'totalPoints': instance.totalPoints,
      'currentPoints': instance.currentPoints,
      'status': _$GameStatusEnumMap[instance.status]!,
      'joinedAt': instance.joinedAt.toIso8601String(),
      'lastActivity': instance.lastActivity?.toIso8601String(),
      'metadata': instance.metadata,
      'progressPercentage': instance.progressPercentage,
      'totalClues': instance.totalClues,
      'totalTime': instance.totalTime?.inMicroseconds,
      'currentPosition': instance.currentPosition,
    };

ClueProgress _$ClueProgressFromJson(Map<String, dynamic> json) => ClueProgress(
      clueId: json['clueId'] as String,
      discoveredAt: DateTime.parse(json['discoveredAt'] as String),
      timeToDiscover: (json['timeToDiscover'] as num).toInt(),
      score: (json['score'] as num).toInt(),
    );

Map<String, dynamic> _$ClueProgressToJson(ClueProgress instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'discoveredAt': instance.discoveredAt.toIso8601String(),
      'timeToDiscover': instance.timeToDiscover,
      'score': instance.score,
    };

GameRanking _$GameRankingFromJson(Map<String, dynamic> json) => GameRanking(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      position: (json['position'] as num).toInt(),
      totalScore: (json['totalScore'] as num).toInt(),
      totalTime: Duration(microseconds: (json['totalTime'] as num).toInt()),
      discoveredClues: (json['discoveredClues'] as num).toInt(),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );

Map<String, dynamic> _$GameRankingToJson(GameRanking instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'userName': instance.userName,
      'position': instance.position,
      'totalScore': instance.totalScore,
      'totalTime': instance.totalTime.inMicroseconds,
      'discoveredClues': instance.discoveredClues,
      'completedAt': instance.completedAt?.toIso8601String(),
    };

GameStatistics _$GameStatisticsFromJson(Map<String, dynamic> json) =>
    GameStatistics(
      gameId: json['gameId'] as String,
      totalPlayers: (json['totalPlayers'] as num).toInt(),
      completedPlayers: (json['completedPlayers'] as num).toInt(),
      activeUsers: (json['activeUsers'] as num).toInt(),
      averageCompletionTime: (json['averageCompletionTime'] as num).toDouble(),
      totalClues: (json['totalClues'] as num).toInt(),
      clueDiscoveryStats:
          Map<String, int>.from(json['clueDiscoveryStats'] as Map),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$GameStatisticsToJson(GameStatistics instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'totalPlayers': instance.totalPlayers,
      'completedPlayers': instance.completedPlayers,
      'activeUsers': instance.activeUsers,
      'averageCompletionTime': instance.averageCompletionTime,
      'totalClues': instance.totalClues,
      'clueDiscoveryStats': instance.clueDiscoveryStats,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };

GameArea _$GameAreaFromJson(Map<String, dynamic> json) => GameArea(
      center: GameCoordinate.fromJson(json['center'] as Map<String, dynamic>),
      bounds: GameBounds.fromJson(json['bounds'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameAreaToJson(GameArea instance) => <String, dynamic>{
      'center': instance.center,
      'bounds': instance.bounds,
    };

GameCoordinate _$GameCoordinateFromJson(Map<String, dynamic> json) =>
    GameCoordinate(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );

Map<String, dynamic> _$GameCoordinateToJson(GameCoordinate instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

GameBounds _$GameBoundsFromJson(Map<String, dynamic> json) => GameBounds(
      northEast:
          GameCoordinate.fromJson(json['northEast'] as Map<String, dynamic>),
      southWest:
          GameCoordinate.fromJson(json['southWest'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameBoundsToJson(GameBounds instance) =>
    <String, dynamic>{
      'northEast': instance.northEast,
      'southWest': instance.southWest,
    };

GameMetadata _$GameMetadataFromJson(Map<String, dynamic> json) => GameMetadata(
      totalClues: (json['totalClues'] as num).toInt(),
      completedClues: (json['completedClues'] as num).toInt(),
      lastActivity: DateTime.parse(json['lastActivity'] as String),
    );

Map<String, dynamic> _$GameMetadataToJson(GameMetadata instance) =>
    <String, dynamic>{
      'totalClues': instance.totalClues,
      'completedClues': instance.completedClues,
      'lastActivity': instance.lastActivity.toIso8601String(),
    };

CreateGameRequest _$CreateGameRequestFromJson(Map<String, dynamic> json) =>
    CreateGameRequest(
      name: json['name'] as String,
      description: json['description'] as String,
      adminId: json['adminId'] as String,
      maxPlayers: (json['maxPlayers'] as num).toInt(),
      revealDelayMs: (json['revealDelayMs'] as num).toInt(),
      difficulty:
          $enumDecodeNullable(_$GameDifficultyEnumMap, json['difficulty']),
      clues: (json['clues'] as List<dynamic>?)
          ?.map((e) => CreateClueRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CreateGameRequestToJson(CreateGameRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'adminId': instance.adminId,
      'maxPlayers': instance.maxPlayers,
      'revealDelayMs': instance.revealDelayMs,
      'difficulty': _$GameDifficultyEnumMap[instance.difficulty],
      'clues': instance.clues,
    };

UpdateGameRequest _$UpdateGameRequestFromJson(Map<String, dynamic> json) =>
    UpdateGameRequest(
      name: json['name'] as String?,
      description: json['description'] as String?,
      maxPlayers: (json['maxPlayers'] as num?)?.toInt(),
      revealDelayMs: (json['revealDelayMs'] as num?)?.toInt(),
      difficulty:
          $enumDecodeNullable(_$GameDifficultyEnumMap, json['difficulty']),
    );

Map<String, dynamic> _$UpdateGameRequestToJson(UpdateGameRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'maxPlayers': instance.maxPlayers,
      'revealDelayMs': instance.revealDelayMs,
      'difficulty': _$GameDifficultyEnumMap[instance.difficulty],
    };

JoinGameRequest _$JoinGameRequestFromJson(Map<String, dynamic> json) =>
    JoinGameRequest(
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String,
    );

Map<String, dynamic> _$JoinGameRequestToJson(JoinGameRequest instance) =>
    <String, dynamic>{
      'playerId': instance.playerId,
      'playerName': instance.playerName,
    };

GameStats _$GameStatsFromJson(Map<String, dynamic> json) => GameStats(
      gameId: json['gameId'] as String,
      totalPlayers: (json['totalPlayers'] as num).toInt(),
      maxPlayers: (json['maxPlayers'] as num).toInt(),
      totalClues: (json['totalClues'] as num).toInt(),
      completedClues: (json['completedClues'] as num).toInt(),
      progress: (json['progress'] as num).toDouble(),
      status: $enumDecode(_$GameStatusEnumMap, json['status']),
      duration: (json['duration'] as num).toInt(),
      lastActivity: DateTime.parse(json['lastActivity'] as String),
    );

Map<String, dynamic> _$GameStatsToJson(GameStats instance) => <String, dynamic>{
      'gameId': instance.gameId,
      'totalPlayers': instance.totalPlayers,
      'maxPlayers': instance.maxPlayers,
      'totalClues': instance.totalClues,
      'completedClues': instance.completedClues,
      'progress': instance.progress,
      'status': _$GameStatusEnumMap[instance.status]!,
      'duration': instance.duration,
      'lastActivity': instance.lastActivity.toIso8601String(),
    };

GamePlayer _$GamePlayerFromJson(Map<String, dynamic> json) => GamePlayer(
      id: json['id'] as String,
      name: json['name'] as String,
      isAdmin: json['isAdmin'] as bool,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
    );

Map<String, dynamic> _$GamePlayerToJson(GamePlayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'isAdmin': instance.isAdmin,
      'joinedAt': instance.joinedAt.toIso8601String(),
    };

GamePlayersResponse _$GamePlayersResponseFromJson(Map<String, dynamic> json) =>
    GamePlayersResponse(
      gameId: json['gameId'] as String,
      gameName: json['gameName'] as String,
      totalPlayers: (json['totalPlayers'] as num).toInt(),
      maxPlayers: (json['maxPlayers'] as num).toInt(),
      players: (json['players'] as List<dynamic>)
          .map((e) => GamePlayer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GamePlayersResponseToJson(
        GamePlayersResponse instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'gameName': instance.gameName,
      'totalPlayers': instance.totalPlayers,
      'maxPlayers': instance.maxPlayers,
      'players': instance.players,
    };

Bid _$BidFromJson(Map<String, dynamic> json) => Bid(
      id: json['_id'] as String?,
      auctionId: json['auctionId'] as String,
      clueId: json['clueId'] as String,
      sponsorId: json['sponsorId'] as String,
      sponsorName: json['sponsorName'] as String,
      sponsorEmail: json['sponsorEmail'] as String,
      sponsorNit: json['sponsorNit'] as String,
      sponsorRepresentante: json['sponsorRepresentante'] as String,
      amount: (json['amount'] as num).toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$BidToJson(Bid instance) => <String, dynamic>{
      '_id': instance.id,
      'auctionId': instance.auctionId,
      'clueId': instance.clueId,
      'sponsorId': instance.sponsorId,
      'sponsorName': instance.sponsorName,
      'sponsorEmail': instance.sponsorEmail,
      'sponsorNit': instance.sponsorNit,
      'sponsorRepresentante': instance.sponsorRepresentante,
      'amount': instance.amount,
      'timestamp': instance.timestamp.toIso8601String(),
    };

BiddableClue _$BiddableClueFromJson(Map<String, dynamic> json) => BiddableClue(
      id: json['_id'] as String?,
      clueId: json['clueId'] as String,
      currentBid: (json['currentBid'] as num).toInt(),
      isWon: json['isWon'] as bool,
      currentBidderId: json['currentBidderId'] as String?,
    );

Map<String, dynamic> _$BiddableClueToJson(BiddableClue instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'clueId': instance.clueId,
      'currentBid': instance.currentBid,
      'isWon': instance.isWon,
      'currentBidderId': instance.currentBidderId,
    };

Auction _$AuctionFromJson(Map<String, dynamic> json) => Auction(
      id: json['_id'] as String?,
      gameId: json['gameId'] as String,
      startingAmount: (json['startingAmount'] as num).toInt(),
      incrementValue: (json['incrementValue'] as num).toInt(),
      status: json['status'] as String,
      biddableClues: (json['biddableClues'] as List<dynamic>)
          .map((e) => BiddableClue.fromJson(e as Map<String, dynamic>))
          .toList(),
      closingDate: DateTime.parse(json['closingDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      totalBids: (json['totalBids'] as num?)?.toInt() ?? 0,
      bids: (json['bids'] as List<dynamic>?)
              ?.map((e) => Bid.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AuctionToJson(Auction instance) => <String, dynamic>{
      '_id': instance.id,
      'gameId': instance.gameId,
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
      'status': instance.status,
      'biddableClues': instance.biddableClues,
      'closingDate': instance.closingDate.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'totalBids': instance.totalBids,
      'bids': instance.bids,
    };
