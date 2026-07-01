import 'package:json_annotation/json_annotation.dart';
import 'clue_models.dart';

part 'game_models.g.dart';

enum GameStatus {
  @JsonValue('waiting')
  waiting,
  @JsonValue('active')
  active,
  @JsonValue('completed')
  completed,
  @JsonValue('paused')
  paused,
  @JsonValue('cancelled')
  cancelled,
}

enum GameDifficulty {
  @JsonValue('easy')
  easy,
  @JsonValue('medium')
  medium,
  @JsonValue('hard')
  hard,
}

enum PlayerGameStatus {
  @JsonValue('active')
  active,
  @JsonValue('completed')
  completed,
  @JsonValue('abandoned')
  abandoned,
}

enum AuctionStatus {
  @JsonValue('active')
  active,
  @JsonValue('finished')
  finished,
  @JsonValue('cancelled')
  cancelled,
}


@JsonSerializable()
class Game {
  @JsonKey(name: '_id')
  final String? id;
  final String name;
  final String description;
  final String adminId;
  final GameStatus status;
  final List<String> playerIds;


  @JsonKey(defaultValue: <String>[])
  final List<String>? clues;

  final DateTime? startedAt;
  final DateTime? finishedAt;
  final int maxPlayers;
  final int revealDelayMs;

  // Campos adicionales del archivo original
  final GameArea? gameArea;
  final GameMetadata? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int totalClues;
  final int completedClues;
  final List<Clue> discoveredClues;
  final int discoveredCluesCount;

  // Nuevos campos del segundo archivo
  final GameDifficulty? difficulty;
  final int currentPlayers;
  final String? createdBy;
  final Auction? auction;

  const Game({
    this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.status,
    required this.playerIds,
    this.clues,
    this.startedAt,
    this.finishedAt,
    required this.maxPlayers,
    required this.revealDelayMs,
    this.gameArea,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.totalClues = 0,
    this.completedClues = 0,
    this.discoveredClues = const [],
    this.discoveredCluesCount = 0,
    this.difficulty,
    required this.currentPlayers,
    this.createdBy,
    this.auction,
  });


  factory Game.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parsing Game JSON: ${json.keys}');

      return Game(
        id: json['gameId'] as String? ?? json['_id'] as String? ?? json['id'] as String?,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        adminId: json['adminId'] as String? ?? json['createdBy'] as String? ?? '',
        status: GameStatus.values.firstWhere(
              (e) => e.toString().split('.').last == (json['status'] ?? 'waiting'),
          orElse: () => GameStatus.waiting,
        ),
        playerIds: (json['playerIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
            [],
        clues: (json['clues'] as List<dynamic>?)?.map((clue) {
          if (clue is String) {
            return clue;
          } else if (clue is Map<String, dynamic>) {
            return clue['_id'] as String? ?? clue['id'] as String? ?? '';
          }
          return '';
        }).toList() ?? (json['clueIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        startedAt: json['startedAt'] != null
            ? DateTime.parse(json['startedAt'] as String)
            : json['startDate'] != null
            ? DateTime.parse(json['startDate'] as String)
            : null,
        finishedAt: json['finishedAt'] != null
            ? DateTime.parse(json['finishedAt'] as String)
            : json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        maxPlayers: json['maxPlayers'] as int? ?? 0,
        revealDelayMs: json['revealDelayMs'] as int? ?? 0,
        gameArea: json['gameArea'] != null
            ? GameArea.fromJson(json['gameArea'] as Map<String, dynamic>)
            : null,
        metadata: json['metadata'] != null
            ? GameMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
            : GameMetadata(
          totalClues: json['totalClues'] as int? ?? 0,
          completedClues: json['completedClues'] as int? ?? 0,
          lastActivity: json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'] as String)
              : DateTime.now(),
        ),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        totalClues: json['totalClues'] as int? ?? json['metadata']?['totalClues'] as int? ?? 0,
        completedClues: json['completedClues'] as int? ?? json['metadata']?['completedClues'] as int? ?? 0,
        discoveredClues: (json['discoveredClues'] as List<dynamic>?)
            ?.map((clueJson) => Clue.fromJson(clueJson as Map<String, dynamic>))
            .toList() ??
            [],
        discoveredCluesCount: json['discoveredCluesCount'] as int? ?? 0,
        difficulty: json['difficulty'] != null
            ? GameDifficulty.values.firstWhere(
              (e) => e.toString().split('.').last == json['difficulty'],
          orElse: () => GameDifficulty.medium,
        )
            : null,
        currentPlayers: json['currentPlayers'] as int? ?? json['playerIds']?.length ?? 0,
        createdBy: json['createdBy'] as String?,
        // NUEVA LÍNEA - Parsing de auction
        auction: json['auction'] != null
            ? Auction.fromJson(json['auction'] as Map<String, dynamic>)
            : null,
      );
    } catch (e) {
      print('❌ Error parsing Game from JSON: $e');
      print('📄 JSON: $json');
      rethrow;
    }
  }


  Map<String, dynamic> toJson() => _$GameToJson(this);

  // Getters del archivo original
  bool get isWaiting => status == GameStatus.waiting;
  bool get isActive => status == GameStatus.active;
  bool get isCompleted => status == GameStatus.completed;
  bool get isCancelled => status == GameStatus.cancelled;

  bool get canJoin => isWaiting && playerIds.length < maxPlayers;
  bool get canStart => isWaiting && safeClues.isNotEmpty;
  int get availableSlots => maxPlayers - playerIds.length;


  // Getters relacionados con auction
  bool get hasAuction => auction != null;

  bool get isAuctionActive => hasAuction && auction!.isActive;

  bool get isAuctionFinished => hasAuction && auction!.isFinished;

  bool get isAuctionCancelled => hasAuction && auction!.isCancelled;

  bool get isAuctionOpen => hasAuction && auction!.isOpen;

  bool get isAuctionClosed => hasAuction && auction!.isClosed;

  int get totalAuctionBids => hasAuction ? auction!.totalBids : 0;

  int get auctionBiddableClues => hasAuction ? auction!.totalBiddableClues : 0;

  int get auctionCluesWithBids => hasAuction ? auction!.cluesWithBids : 0;

  int get auctionWonClues => hasAuction ? auction!.wonClues : 0;

  int get totalAuctionValue => hasAuction ? auction!.totalAuctionValue : 0;

  String get auctionStatusText => hasAuction ? auction!.statusText : 'Sin subasta';

  String get auctionTimeRemaining => hasAuction ? auction!.timeRemainingFormatted : 'N/A';

  String get formattedAuctionValue {
    if (!hasAuction) return '\$0';
    return '\$${totalAuctionValue.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

// Métodos de utilidad para auction
  BiddableClue? getBiddableClueById(String clueId) {
    return hasAuction ? auction!.getBiddableClueById(clueId) : null;
  }

  List<Bid> getBidsForClue(String clueId) {
    return hasAuction ? auction!.getBidsForClue(clueId) : [];
  }

  bool isClueInAuction(String clueId) {
    return getBiddableClueById(clueId) != null;
  }

  bool hasClueBeenWon(String clueId) {
    final biddableClue = getBiddableClueById(clueId);
    return biddableClue?.isWon ?? false;
  }

  int getCurrentBidForClue(String clueId) {
    final biddableClue = getBiddableClueById(clueId);
    return biddableClue?.currentBid ?? 0;
  }

  String? getCurrentBidderForClue(String clueId) {
    final biddableClue = getBiddableClueById(clueId);
    return biddableClue?.currentBidderId;
  }


  String get statusText {
    switch (status) {
      case GameStatus.waiting:
        return 'Esperando';
      case GameStatus.active:
        return 'Activo';
      case GameStatus.completed:
        return 'Completado';
      case GameStatus.paused:  // ✅ AGREGADO
        return 'Pausado';
      case GameStatus.cancelled:
        return 'Cancelado';
    }
  }

  Duration? get duration {
    if (startedAt == null) return null;
    final endTime = finishedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  List<String> get safeClues => clues ?? [];
  bool get hasClues => clues != null && clues!.isNotEmpty;
  int get clueCount => safeClues.length;

  // Nuevos getters del segundo archivo
  bool get isFull => playerIds.length >= maxPlayers;

  String get difficultyText {
    if (difficulty == null) return 'No especificada';
    switch (difficulty!) {
      case GameDifficulty.easy:
        return 'Fácil';
      case GameDifficulty.medium:
        return 'Medio';
      case GameDifficulty.hard:
        return 'Difícil';
    }
  }

  // Método copyWith del segundo archivo
  Game copyWith({
    String? id,
    String? name,
    String? description,
    String? adminId,
    GameStatus? status,
    List<String>? playerIds,
    List<String>? clues,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? maxPlayers,
    int? revealDelayMs,
    GameArea? gameArea,
    GameMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalClues,
    int? completedClues,
    List<Clue>? discoveredClues,
    int? discoveredCluesCount,
    GameDifficulty? difficulty,
    int? currentPlayers,
    String? createdBy,
    Auction? auction,
  }) {
    return Game(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      adminId: adminId ?? this.adminId,
      status: status ?? this.status,
      playerIds: playerIds ?? this.playerIds,
      clues: clues ?? this.clues,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      revealDelayMs: revealDelayMs ?? this.revealDelayMs,
      gameArea: gameArea ?? this.gameArea,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalClues: totalClues ?? this.totalClues,
      completedClues: completedClues ?? this.completedClues,
      discoveredClues: discoveredClues ?? this.discoveredClues,
      discoveredCluesCount: discoveredCluesCount ?? this.discoveredCluesCount,
      difficulty: difficulty ?? this.difficulty,
      currentPlayers: currentPlayers ?? this.currentPlayers,
      createdBy: createdBy ?? this.createdBy,
      auction: auction ?? this.auction,
    );
  }
}

// Nuevas clases del segundo archivo
@JsonSerializable()
class PlayerGameProgress {
  final String id;
  final String gameId;
  final String playerId;
  final String playerName;
  final List<String> discoveredClues;
  final List<String> completedClues;
  final int totalPoints;
  final int currentPoints;
  final GameStatus status;
  final DateTime joinedAt;
  final DateTime? lastActivity;
  final Map<String, dynamic>? metadata;
  final double progressPercentage;
  final int totalClues;
  final Duration? totalTime;
  final int currentPosition;

  const PlayerGameProgress({
    required this.id,
    required this.gameId,
    required this.playerId,
    required this.playerName,
    required this.discoveredClues,
    required this.completedClues,
    required this.totalPoints,
    required this.currentPoints,
    required this.status,
    required this.joinedAt,
    this.lastActivity,
    this.metadata,
    required this.progressPercentage,
    required this.totalClues,
    this.totalTime,
    required this.currentPosition,
  });

  factory PlayerGameProgress.fromJson(Map<String, dynamic> json) => _$PlayerGameProgressFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerGameProgressToJson(this);

  PlayerGameProgress copyWith({
    String? id,
    String? gameId,
    String? playerId,
    String? playerName,
    List<String>? discoveredClues,
    List<String>? completedClues,
    int? totalPoints,
    int? currentPoints,
    GameStatus? status,
    DateTime? joinedAt,
    DateTime? lastActivity,
    Map<String, dynamic>? metadata,
    double? progressPercentage,
    int? totalClues,
    Duration? totalTime,
    int? currentPosition,
  }) {
    return PlayerGameProgress(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      playerId: playerId ?? this.playerId,
      playerName: playerName ?? this.playerName,
      discoveredClues: discoveredClues ?? this.discoveredClues,
      completedClues: completedClues ?? this.completedClues,
      totalPoints: totalPoints ?? this.totalPoints,
      currentPoints: currentPoints ?? this.currentPoints,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      lastActivity: lastActivity ?? this.lastActivity,
      metadata: metadata ?? this.metadata,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      totalClues: totalClues ?? this.totalClues,
      totalTime: totalTime ?? this.totalTime,
      currentPosition: currentPosition ?? this.currentPosition,
    );
  }

  // Métodos útiles
  bool get isActive => status == GameStatus.active;
  bool get isCompleted => status == GameStatus.completed;
  bool get hasStarted => discoveredClues.isNotEmpty;

  int get discoveredCount => discoveredClues.length;
  int get completedCount => completedClues.length;
  int get remainingClues => totalClues - completedCount;

  bool isClueDiscovered(String clueId) => discoveredClues.contains(clueId);
  bool isClueCompleted(String clueId) => completedClues.contains(clueId);

  String get statusText {
    switch (status) {
      case GameStatus.waiting:
        return 'Esperando';
      case GameStatus.active:
        return 'Activo';
      case GameStatus.completed:
        return 'Completado';
      case GameStatus.paused:
        return 'Pausado';
      case GameStatus.cancelled:
        return 'Cancelado';
    }
  }

  String get formattedProgress {
    return '${completedCount}/${totalClues} pistas';
  }

  String get formattedPercentage {
    return '${progressPercentage.toStringAsFixed(1)}%';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlayerGameProgress && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'PlayerGameProgress(id: $id, gameId: $gameId, playerId: $playerId, progress: $progressPercentage%)';
  }
}


@JsonSerializable()
class ClueProgress {
  final String clueId;
  final DateTime discoveredAt;
  final int timeToDiscover; // en segundos
  final int score;

  const ClueProgress({
    required this.clueId,
    required this.discoveredAt,
    required this.timeToDiscover,
    required this.score,
  });

  factory ClueProgress.fromJson(Map<String, dynamic> json) => _$ClueProgressFromJson(json);
  Map<String, dynamic> toJson() => _$ClueProgressToJson(this);
}

@JsonSerializable()
class GameRanking {
  final String userId;
  final String userName;
  final int position;
  final int totalScore;
  final Duration totalTime;
  final int discoveredClues;
  final DateTime? completedAt;

  const GameRanking({
    required this.userId,
    required this.userName,
    required this.position,
    required this.totalScore,
    required this.totalTime,
    required this.discoveredClues,
    this.completedAt,
  });

  factory GameRanking.fromJson(Map<String, dynamic> json) => _$GameRankingFromJson(json);
  Map<String, dynamic> toJson() => _$GameRankingToJson(this);

  bool get isCompleted => completedAt != null;

  String get formattedTime {
    final hours = totalTime.inHours;
    final minutes = totalTime.inMinutes.remainder(60);
    final seconds = totalTime.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

@JsonSerializable()
class GameStatistics {
  final String gameId;
  final int totalPlayers;
  final int completedPlayers;
  final int activeUsers;
  final double averageCompletionTime;
  final int totalClues;
  final Map<String, int> clueDiscoveryStats;
  final DateTime lastUpdated;

  const GameStatistics({
    required this.gameId,
    required this.totalPlayers,
    required this.completedPlayers,
    required this.activeUsers,
    required this.averageCompletionTime,
    required this.totalClues,
    required this.clueDiscoveryStats,
    required this.lastUpdated,
  });

  factory GameStatistics.fromJson(Map<String, dynamic> json) => _$GameStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$GameStatisticsToJson(this);

  double get completionRate {
    if (totalPlayers == 0) return 0.0;
    return (completedPlayers / totalPlayers) * 100;
  }
}

// Clases originales que se mantienen
@JsonSerializable()
class GameArea {
  final GameCoordinate center;
  final GameBounds bounds;

  const GameArea({
    required this.center,
    required this.bounds,
  });

  factory GameArea.fromJson(Map<String, dynamic> json) => _$GameAreaFromJson(json);
  Map<String, dynamic> toJson() => _$GameAreaToJson(this);
}

@JsonSerializable()
class GameCoordinate {
  final double latitude;
  final double longitude;

  const GameCoordinate({
    required this.latitude,
    required this.longitude,
  });

  factory GameCoordinate.fromJson(Map<String, dynamic> json) => _$GameCoordinateFromJson(json);
  Map<String, dynamic> toJson() => _$GameCoordinateToJson(this);
}

@JsonSerializable()
class GameBounds {
  final GameCoordinate northEast;
  final GameCoordinate southWest;

  const GameBounds({
    required this.northEast,
    required this.southWest,
  });

  factory GameBounds.fromJson(Map<String, dynamic> json) => _$GameBoundsFromJson(json);
  Map<String, dynamic> toJson() => _$GameBoundsToJson(this);
}

@JsonSerializable()
class GameMetadata {
  final int totalClues;
  final int completedClues;
  final DateTime lastActivity;

  const GameMetadata({
    required this.totalClues,
    required this.completedClues,
    required this.lastActivity,
  });

  factory GameMetadata.fromJson(Map<String, dynamic> json) => _$GameMetadataFromJson(json);
  Map<String, dynamic> toJson() => _$GameMetadataToJson(this);

  double get progress {
    if (totalClues == 0) return 0.0;
    return (completedClues / totalClues) * 100;
  }
}

@JsonSerializable()
class CreateGameRequest {
  final String name;
  final String description;
  final String adminId;
  final int maxPlayers;
  final int revealDelayMs;
  final GameDifficulty? difficulty; // Nuevo campo opcional

  final List<CreateClueRequest>? clues;

  CreateGameRequest({
    required this.name,
    required this.description,
    required this.adminId,
    required this.maxPlayers,
    required this.revealDelayMs,
    this.difficulty,
    this.clues,
  });

  factory CreateGameRequest.fromJson(Map<String, dynamic> json) => _$CreateGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateGameRequestToJson(this);

  List<String> validate() {
    final errors = <String>[];

    if (name.trim().length < 3) {
      errors.add('El nombre debe tener al menos 3 caracteres');
    }
    if (name.trim().length > 100) {
      errors.add('El nombre no puede exceder 100 caracteres');
    }

    if (description.trim().length < 10) {
      errors.add('La descripción debe tener al menos 10 caracteres');
    }
    if (description.trim().length > 500) {
      errors.add('La descripción no puede exceder 500 caracteres');
    }

    if (adminId.trim().isEmpty) {
      errors.add('El ID del administrador es requerido');
    }

    if (maxPlayers < 2 || maxPlayers > 20) {
      errors.add('El número máximo de jugadores debe estar entre 2 y 20');
    }

    if (revealDelayMs < 60000 || revealDelayMs > 1800000) {
      errors.add('El retraso de revelación debe estar entre 1 y 30 minutos');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;
}

@JsonSerializable()
class UpdateGameRequest {
  final String? name;
  final String? description;
  final int? maxPlayers;
  final int? revealDelayMs;
  final GameDifficulty? difficulty; // Nuevo campo opcional

  const UpdateGameRequest({
    this.name,
    this.description,
    this.maxPlayers,
    this.revealDelayMs,
    this.difficulty,
  });

  factory UpdateGameRequest.fromJson(Map<String, dynamic> json) => _$UpdateGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateGameRequestToJson(this);
}

@JsonSerializable()
class JoinGameRequest {
  final String playerId;
  final String playerName;

  const JoinGameRequest({
    required this.playerId,
    required this.playerName,
  });

  factory JoinGameRequest.fromJson(Map<String, dynamic> json) => _$JoinGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$JoinGameRequestToJson(this);
}

@JsonSerializable()
class GameStats {
  final String gameId;
  final int totalPlayers;
  final int maxPlayers;
  final int totalClues;
  final int completedClues;
  final double progress;
  final GameStatus status;
  final int duration;
  final DateTime lastActivity;

  const GameStats({
    required this.gameId,
    required this.totalPlayers,
    required this.maxPlayers,
    required this.totalClues,
    required this.completedClues,
    required this.progress,
    required this.status,
    required this.duration,
    required this.lastActivity,
  });

  factory GameStats.fromJson(Map<String, dynamic> json) => _$GameStatsFromJson(json);
  Map<String, dynamic> toJson() => _$GameStatsToJson(this);

  String get formattedDuration {
    final dur = Duration(milliseconds: duration);
    final hours = dur.inHours;
    final minutes = dur.inMinutes.remainder(60);
    final seconds = dur.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}

@JsonSerializable()
class GamePlayer {
  final String id;
  final String name;
  final bool isAdmin;
  final DateTime joinedAt;

  const GamePlayer({
    required this.id,
    required this.name,
    required this.isAdmin,
    required this.joinedAt,
  });

  factory GamePlayer.fromJson(Map<String, dynamic> json) => _$GamePlayerFromJson(json);
  Map<String, dynamic> toJson() => _$GamePlayerToJson(this);
}

@JsonSerializable()
class GamePlayersResponse {
  final String gameId;
  final String gameName;
  final int totalPlayers;
  final int maxPlayers;
  final List<GamePlayer> players;

  const GamePlayersResponse({
    required this.gameId,
    required this.gameName,
    required this.totalPlayers,
    required this.maxPlayers,
    required this.players,
  });

  factory GamePlayersResponse.fromJson(Map<String, dynamic> json) => _$GamePlayersResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GamePlayersResponseToJson(this);
}

/*import 'package:json_annotation/json_annotation.dart';
import 'clue_models.dart';

part 'game_models.g.dart';

enum GameStatus {
  @JsonValue('waiting')
  waiting,
  @JsonValue('active')
  active,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
}

@JsonSerializable()
class Game {
  @JsonKey(name: '_id')
  final String? id;
  final String name;
  final String description;
  final String adminId;
  final GameStatus status;
  final List<String> playerIds;

  @JsonKey(defaultValue: <String>[])
  final List<String>? clues;

  final DateTime? startedAt;
  final DateTime? finishedAt;
  final int maxPlayers;
  final int revealDelayMs;

  final GameArea? gameArea;
  final GameMetadata? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int totalClues; // Nuevo campo
  final int completedClues; // Nuevo campo
  final List<Clue> discoveredClues; // Nuevo campo
  final int discoveredCluesCount; // Nuevo campo


  const Game({
    this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.status,
    required this.playerIds,
    this.clues,
    this.startedAt,
    this.finishedAt,
    required this.maxPlayers,
    required this.revealDelayMs,
    this.gameArea,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.totalClues = 0,
    this.completedClues = 0,
    this.discoveredClues = const [],
    this.discoveredCluesCount = 0,
  });
/*
  factory Game.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parsing Game JSON: ${json.keys}');

      return Game(
        id: json['_id'] as String? ?? json['id'] as String?,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        adminId: json['adminId'] as String? ?? '',
        status: GameStatus.values.firstWhere(
              (e) => e.toString().split('.').last == (json['status'] ?? 'waiting'),
          orElse: () => GameStatus.waiting,
        ),
        playerIds: (json['playerIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ?? [],
        clues: (json['clues'] as List<dynamic>?)?.map((clue) {
          if (clue is String) {
            return clue; // Si es un String (ID), devolverlo directamente
          } else if (clue is Map<String, dynamic>) {
            // Si es un objeto Clue, extraer el _id
            return clue['_id'] as String? ?? clue['id'] as String? ?? '';
          }
          return ''; // Valor por defecto si no es ni String ni Map
        }).toList(),
        startedAt: json['startedAt'] != null
            ? DateTime.parse(json['startedAt'] as String)
            : null,
        finishedAt: json['finishedAt'] != null
            ? DateTime.parse(json['finishedAt'] as String)
            : null,
        maxPlayers: json['maxPlayers'] as int? ?? 0,
        revealDelayMs: json['revealDelayMs'] as int? ?? 0,
        gameArea: json['gameArea'] != null
            ? GameArea.fromJson(json['gameArea'] as Map<String, dynamic>)
            : null,
        metadata: json['metadata'] != null
            ? GameMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );
    } catch (e) {
      print('❌ Error parsing Game from JSON: $e');
      print('📄 JSON: $json');
      rethrow;
    }
  }*/

  factory Game.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parsing Game JSON: ${json.keys}');

      return Game(
        id: json['gameId'] as String? ?? json['_id'] as String? ?? json['id'] as String?,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        adminId: json['adminId'] as String? ?? '',
        status: GameStatus.values.firstWhere(
              (e) => e.toString().split('.').last == (json['status'] ?? 'waiting'),
          orElse: () => GameStatus.waiting,
        ),
        playerIds: (json['playerIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
            [],
        clues: (json['clues'] as List<dynamic>?)?.map((clue) {
          if (clue is String) {
            return clue;
          } else if (clue is Map<String, dynamic>) {
            return clue['_id'] as String? ?? clue['id'] as String? ?? '';
          }
          return '';
        }).toList() ?? [],
        startedAt: json['startedAt'] != null
            ? DateTime.parse(json['startedAt'] as String)
            : null,
        finishedAt: json['finishedAt'] != null
            ? DateTime.parse(json['finishedAt'] as String)
            : null,
        maxPlayers: json['maxPlayers'] as int? ?? 0,
        revealDelayMs: json['revealDelayMs'] as int? ?? 0,
        gameArea: json['gameArea'] != null
            ? GameArea.fromJson(json['gameArea'] as Map<String, dynamic>)
            : null,
        metadata: json['metadata'] != null
            ? GameMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
            : GameMetadata(
          totalClues: json['totalClues'] as int? ?? 0,
          completedClues: json['completedClues'] as int? ?? 0,
          lastActivity: json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'] as String)
              : DateTime.now(),
        ),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        totalClues: json['totalClues'] as int? ?? json['metadata']?['totalClues'] as int? ?? 0,
        completedClues: json['completedClues'] as int? ?? json['metadata']?['completedClues'] as int? ?? 0,
        discoveredClues: (json['discoveredClues'] as List<dynamic>?)
            ?.map((clueJson) => Clue.fromJson(clueJson as Map<String, dynamic>))
            .toList() ??
            [],
        discoveredCluesCount: json['discoveredCluesCount'] as int? ?? 0,
      );
    } catch (e) {
      print('❌ Error parsing Game from JSON: $e');
      print('📄 JSON: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => _$GameToJson(this);

  bool get isWaiting => status == GameStatus.waiting;
  bool get isActive => status == GameStatus.active;
  bool get isCompleted => status == GameStatus.completed;
  bool get isCancelled => status == GameStatus.cancelled;

  bool get canJoin => isWaiting && playerIds.length < maxPlayers;

  bool get canStart => isWaiting && safeClues.isNotEmpty;

  int get availableSlots => maxPlayers - playerIds.length;

  String get statusText {
    switch (status) {
      case GameStatus.waiting:
        return 'Esperando';
      case GameStatus.active:
        return 'Activo';
      case GameStatus.completed:
        return 'Completado';
      case GameStatus.cancelled:
        return 'Cancelado';
    }
  }

  Duration? get duration {
    if (startedAt == null) return null;
    final endTime = finishedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  List<String> get safeClues => clues ?? [];
  bool get hasClues => clues != null && clues!.isNotEmpty;
  int get clueCount => safeClues.length;
}




@JsonSerializable()
class GameArea {
  final GameCoordinate center;
  final GameBounds bounds;

  const GameArea({
    required this.center,
    required this.bounds,
  });

  factory GameArea.fromJson(Map<String, dynamic> json) => _$GameAreaFromJson(json);
  Map<String, dynamic> toJson() => _$GameAreaToJson(this);
}

@JsonSerializable()
class GameCoordinate {
  final double latitude;
  final double longitude;

  const GameCoordinate({
    required this.latitude,
    required this.longitude,
  });

  factory GameCoordinate.fromJson(Map<String, dynamic> json) => _$GameCoordinateFromJson(json);
  Map<String, dynamic> toJson() => _$GameCoordinateToJson(this);
}

@JsonSerializable()
class GameBounds {
  final GameCoordinate northEast;
  final GameCoordinate southWest;

  const GameBounds({
    required this.northEast,
    required this.southWest,
  });

  factory GameBounds.fromJson(Map<String, dynamic> json) => _$GameBoundsFromJson(json);
  Map<String, dynamic> toJson() => _$GameBoundsToJson(this);
}

@JsonSerializable()
class GameMetadata {
  final int totalClues;
  final int completedClues;
  final DateTime lastActivity;

  const GameMetadata({
    required this.totalClues,
    required this.completedClues,
    required this.lastActivity,
  });

  factory GameMetadata.fromJson(Map<String, dynamic> json) => _$GameMetadataFromJson(json);
  Map<String, dynamic> toJson() => _$GameMetadataToJson(this);

  double get progress {
    if (totalClues == 0) return 0.0;
    return (completedClues / totalClues) * 100;
  }
}

@JsonSerializable()
class CreateGameRequest {
  final String name;
  final String description;
  final String adminId;
  final int maxPlayers;
  final int revealDelayMs;

  final List<CreateClueRequest>? clues;

  CreateGameRequest({
    required this.name,
    required this.description,
    required this.adminId,
    required this.maxPlayers,
    required this.revealDelayMs,
    this.clues,
  });

  factory CreateGameRequest.fromJson(Map<String, dynamic> json) => _$CreateGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateGameRequestToJson(this);

  List<String> validate() {
    final errors = <String>[];

    if (name.trim().length < 3) {
      errors.add('El nombre debe tener al menos 3 caracteres');
    }
    if (name.trim().length > 100) {
      errors.add('El nombre no puede exceder 100 caracteres');
    }

    if (description.trim().length < 10) {
      errors.add('La descripción debe tener al menos 10 caracteres');
    }
    if (description.trim().length > 500) {
      errors.add('La descripción no puede exceder 500 caracteres');
    }

    if (adminId.trim().isEmpty) {
      errors.add('El ID del administrador es requerido');
    }

    if (maxPlayers < 2 || maxPlayers > 20) {
      errors.add('El número máximo de jugadores debe estar entre 2 y 20');
    }

    if (revealDelayMs < 60000 || revealDelayMs > 1800000) {
      errors.add('El retraso de revelación debe estar entre 1 y 30 minutos');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;
}

@JsonSerializable()
class UpdateGameRequest {
  final String? name;
  final String? description;
  final int? maxPlayers;
  final int? revealDelayMs;

  const UpdateGameRequest({
    this.name,
    this.description,
    this.maxPlayers,
    this.revealDelayMs,
  });

  factory UpdateGameRequest.fromJson(Map<String, dynamic> json) => _$UpdateGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateGameRequestToJson(this);
}

@JsonSerializable()
class JoinGameRequest {
  final String playerId;
  final String playerName;

  const JoinGameRequest({
    required this.playerId,
    required this.playerName,
  });

  factory JoinGameRequest.fromJson(Map<String, dynamic> json) => _$JoinGameRequestFromJson(json);
  Map<String, dynamic> toJson() => _$JoinGameRequestToJson(this);
}

@JsonSerializable()
class GameStats {
  final String gameId;
  final int totalPlayers;
  final int maxPlayers;
  final int totalClues;
  final int completedClues;
  final double progress;
  final GameStatus status;
  final int duration;
  final DateTime lastActivity;

  const GameStats({
    required this.gameId,
    required this.totalPlayers,
    required this.maxPlayers,
    required this.totalClues,
    required this.completedClues,
    required this.progress,
    required this.status,
    required this.duration,
    required this.lastActivity,
  });

  factory GameStats.fromJson(Map<String, dynamic> json) => _$GameStatsFromJson(json);
  Map<String, dynamic> toJson() => _$GameStatsToJson(this);

  String get formattedDuration {
    final dur = Duration(milliseconds: duration);
    final hours = dur.inHours;
    final minutes = dur.inMinutes.remainder(60);
    final seconds = dur.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}

@JsonSerializable()
class GamePlayer {
  final String id;
  final String name;
  final bool isAdmin;
  final DateTime joinedAt;

  const GamePlayer({
    required this.id,
    required this.name,
    required this.isAdmin,
    required this.joinedAt,
  });

  factory GamePlayer.fromJson(Map<String, dynamic> json) => _$GamePlayerFromJson(json);
  Map<String, dynamic> toJson() => _$GamePlayerToJson(this);
}

@JsonSerializable()
class GamePlayersResponse {
  final String gameId;
  final String gameName;
  final int totalPlayers;
  final int maxPlayers;
  final List<GamePlayer> players;

  const GamePlayersResponse({
    required this.gameId,
    required this.gameName,
    required this.totalPlayers,
    required this.maxPlayers,
    required this.players,
  });

  factory GamePlayersResponse.fromJson(Map<String, dynamic> json) => _$GamePlayersResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GamePlayersResponseToJson(this);
}*/



@JsonSerializable()
class Bid {
  @JsonKey(name: '_id')
  final String? id;
  final String auctionId;
  final String clueId;
  final String sponsorId;
  final String sponsorName;
  final String sponsorEmail;
  final String sponsorNit;
  final String sponsorRepresentante;
  final int amount;
  final DateTime timestamp;

  const Bid({
    this.id,
    required this.auctionId,
    required this.clueId,
    required this.sponsorId,
    required this.sponsorName,
    required this.sponsorEmail,
    required this.sponsorNit,
    required this.sponsorRepresentante,
    required this.amount,
    required this.timestamp,
  });

  factory Bid.fromJson(Map<String, dynamic> json) => _$BidFromJson(json);
  Map<String, dynamic> toJson() => _$BidToJson(this);

  Bid copyWith({
    String? id,
    String? auctionId,
    String? clueId,
    String? sponsorId,
    String? sponsorName,
    String? sponsorEmail,
    String? sponsorNit,
    String? sponsorRepresentante,
    int? amount,
    DateTime? timestamp,
  }) {
    return Bid(
      id: id ?? this.id,
      auctionId: auctionId ?? this.auctionId,
      clueId: clueId ?? this.clueId,
      sponsorId: sponsorId ?? this.sponsorId,
      sponsorName: sponsorName ?? this.sponsorName,
      sponsorEmail: sponsorEmail ?? this.sponsorEmail,
      sponsorNit: sponsorNit ?? this.sponsorNit,
      sponsorRepresentante: sponsorRepresentante ?? this.sponsorRepresentante,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  String get formattedAmount {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

@JsonSerializable()
class BiddableClue {
  @JsonKey(name: '_id')
  final String? id;
  final String clueId;
  final int currentBid;
  final bool isWon;
  final String? currentBidderId;

  const BiddableClue({
    this.id,
    required this.clueId,
    required this.currentBid,
    required this.isWon,
    this.currentBidderId,
  });

  factory BiddableClue.fromJson(Map<String, dynamic> json) => _$BiddableClueFromJson(json);
  Map<String, dynamic> toJson() => _$BiddableClueToJson(this);

  BiddableClue copyWith({
    String? id,
    String? clueId,
    int? currentBid,
    bool? isWon,
    String? currentBidderId,
  }) {
    return BiddableClue(
      id: id ?? this.id,
      clueId: clueId ?? this.clueId,
      currentBid: currentBid ?? this.currentBid,
      isWon: isWon ?? this.isWon,
      currentBidderId: currentBidderId ?? this.currentBidderId,
    );
  }

  bool get hasBids => currentBid > 0;
  bool get hasCurrentBidder => currentBidderId != null && currentBidderId!.isNotEmpty;

  String get formattedCurrentBid {
    return '\$${currentBid.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

@JsonSerializable()
class Auction {
  @JsonKey(name: '_id')
  final String? id;
  final String gameId;
  final int startingAmount;
  final int incrementValue;
  final String status;
  final List<BiddableClue> biddableClues;
  final DateTime closingDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int totalBids;
  final List<Bid> bids;

  const Auction({
    this.id,
    required this.gameId,
    required this.startingAmount,
    required this.incrementValue,
    required this.status,
    required this.biddableClues,
    required this.closingDate,
    this.createdAt,
    this.updatedAt,
    this.totalBids = 0,
    this.bids = const [],
  });

  factory Auction.fromJson(Map<String, dynamic> json) {
    try {
      return Auction(
        id: json['_id'] as String?,
        gameId: json['gameId'] as String? ?? '',
        startingAmount: json['startingAmount'] as int? ?? 0,
        incrementValue: json['incrementValue'] as int? ?? 0,
        status: json['status'] as String? ?? 'active',
        biddableClues: (json['biddableClues'] as List<dynamic>?)
            ?.map((clue) => BiddableClue.fromJson(clue as Map<String, dynamic>))
            .toList() ?? [],
        closingDate: json['closingDate'] != null
            ? DateTime.parse(json['closingDate'] as String)
            : DateTime.now(),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        totalBids: json['totalBids'] as int? ?? 0,
        bids: (json['bids'] as List<dynamic>?)
            ?.map((bid) => Bid.fromJson(bid as Map<String, dynamic>))
            .toList() ?? [],
      );
    } catch (e) {
      print('Error parsing Auction from JSON: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => _$AuctionToJson(this);

  Auction copyWith({
    String? id,
    String? gameId,
    int? startingAmount,
    int? incrementValue,
    String? status,
    List<BiddableClue>? biddableClues,
    DateTime? closingDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalBids,
    List<Bid>? bids,
  }) {
    return Auction(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      startingAmount: startingAmount ?? this.startingAmount,
      incrementValue: incrementValue ?? this.incrementValue,
      status: status ?? this.status,
      biddableClues: biddableClues ?? this.biddableClues,
      closingDate: closingDate ?? this.closingDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalBids: totalBids ?? this.totalBids,
      bids: bids ?? this.bids,
    );
  }

  // Getters útiles
  bool get isActive => status == 'active';
  bool get isFinished => status == 'finished';
  bool get isCancelled => status == 'cancelled';

  bool get isOpen => isActive && DateTime.now().isBefore(closingDate);
  bool get isClosed => !isOpen;

  int get totalBiddableClues => biddableClues.length;
  int get cluesWithBids => biddableClues.where((clue) => clue.hasBids).length;
  int get wonClues => biddableClues.where((clue) => clue.isWon).length;

  int get totalAuctionValue => biddableClues.fold(0, (sum, clue) => sum + clue.currentBid);

  Duration get timeRemaining {
    if (isClosed) return Duration.zero;
    return closingDate.difference(DateTime.now());
  }

  String get timeRemainingFormatted {
    final remaining = timeRemaining;
    if (remaining.isNegative || remaining == Duration.zero) {
      return 'Cerrada';
    }

    final days = remaining.inDays;
    final hours = remaining.inHours.remainder(24);
    final minutes = remaining.inMinutes.remainder(60);

    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  String get statusText {
    switch (status) {
      case 'active':
        return 'Activa';
      case 'finished':
        return 'Finalizada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return 'Desconocido';
    }
  }

  String get formattedStartingAmount {
    return '\$${startingAmount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  String get formattedIncrementValue {
    return '\$${incrementValue.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  BiddableClue? getBiddableClueById(String clueId) {
    try {
      return biddableClues.firstWhere((clue) => clue.clueId == clueId);
    } catch (e) {
      return null;
    }
  }

  List<Bid> getBidsForClue(String clueId) {
    return bids.where((bid) => bid.clueId == clueId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}