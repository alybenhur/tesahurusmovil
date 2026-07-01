// lib/shared/models/player_progress_models.dart - CORREGIDO
import 'package:json_annotation/json_annotation.dart';
import 'clue_models.dart';

part 'player_progress_models.g.dart';

// ✅ DEFINIR EL ENUM AQUÍ (si no existe en otro archivo)
enum CollaborativeClueStatus {
  @JsonValue('not_participated')
  notParticipated,

  @JsonValue('participating')
  participating,

  @JsonValue('completed')
  completed,

  @JsonValue('expired')
  expired,
}

@JsonSerializable()
class PlayerClueProgress {
  final String clueId;
  final ClueStatus status;
  final DateTime? discoveredAt;

  // Campos para pistas colaborativas
  final CollaborativeClueStatus collaborativeStatus;
  final DateTime? participatedAt;
  final DateTime? completedAt;

  const PlayerClueProgress({
    required this.clueId,
    this.status = ClueStatus.hidden,
    this.discoveredAt,
    this.collaborativeStatus = CollaborativeClueStatus.notParticipated,
    this.participatedAt,
    this.completedAt,
  });

  factory PlayerClueProgress.fromJson(Map<String, dynamic> json) =>
      _$PlayerClueProgressFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerClueProgressToJson(this);

  // Métodos de utilidad para pistas colaborativas
  bool get isParticipating => collaborativeStatus == CollaborativeClueStatus.participating;
  bool get isCollaborativeCompleted => collaborativeStatus == CollaborativeClueStatus.completed;
  bool get isCollaborativeExpired => collaborativeStatus == CollaborativeClueStatus.expired;
  bool get hasParticipated => collaborativeStatus != CollaborativeClueStatus.notParticipated;

  PlayerClueProgress copyWith({
    String? clueId,
    ClueStatus? status,
    DateTime? discoveredAt,
    CollaborativeClueStatus? collaborativeStatus,
    DateTime? participatedAt,
    DateTime? completedAt,
  }) {
    return PlayerClueProgress(
      clueId: clueId ?? this.clueId,
      status: status ?? this.status,
      discoveredAt: discoveredAt ?? this.discoveredAt,
      collaborativeStatus: collaborativeStatus ?? this.collaborativeStatus,
      participatedAt: participatedAt ?? this.participatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

@JsonSerializable()
class PlayerProgress {
  final String id;
  final String gameId;
  final String playerId;
  final List<PlayerClueProgress> clues;
  final int totalPoints;
  final DateTime lastActivity;

  const PlayerProgress({
    required this.id,
    required this.gameId,
    required this.playerId,
    this.clues = const [],
    this.totalPoints = 0,
    required this.lastActivity,
  });

  factory PlayerProgress.fromJson(Map<String, dynamic> json) =>
      _$PlayerProgressFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerProgressToJson(this);

  /// Obtiene el progreso de una pista específica
  PlayerClueProgress? getClueProgress(String clueId) {
    try {
      return clues.firstWhere((clue) => clue.clueId == clueId);
    } catch (e) {
      return null;
    }
  }

  /// Verifica si el jugador está participando en una pista colaborativa
  bool isParticipatingInCollaborative(String clueId) {
    final progress = getClueProgress(clueId);
    return progress?.isParticipating ?? false;
  }

  /// Verifica si el jugador ha completado una pista colaborativa
  bool hasCompletedCollaborative(String clueId) {
    final progress = getClueProgress(clueId);
    return progress?.isCollaborativeCompleted ?? false;
  }

  /// Obtiene todas las pistas colaborativas en las que está participando
  List<PlayerClueProgress> get participatingCollaborativeClues {
    return clues.where((clue) => clue.isParticipating).toList();
  }

  /// Obtiene todas las pistas colaborativas completadas
  List<PlayerClueProgress> get completedCollaborativeClues {
    return clues.where((clue) => clue.isCollaborativeCompleted).toList();
  }

  /// Obtiene todas las pistas colaborativas expiradas
  List<PlayerClueProgress> get expiredCollaborativeClues {
    return clues.where((clue) => clue.isCollaborativeExpired).toList();
  }

  /// Número de pistas descubiertas (regulares + colaborativas completadas)
  int get discoveredCluesCount {
    return clues.where((clue) =>
    clue.status == ClueStatus.discovered ||
        clue.isCollaborativeCompleted
    ).length;
  }

  /// Número de pistas colaborativas en progreso
  int get collaborativeInProgressCount {
    return clues.where((clue) => clue.isParticipating).length;
  }

  PlayerProgress copyWith({
    String? id,
    String? gameId,
    String? playerId,
    List<PlayerClueProgress>? clues,
    int? totalPoints,
    DateTime? lastActivity,
  }) {
    return PlayerProgress(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      playerId: playerId ?? this.playerId,
      clues: clues ?? this.clues,
      totalPoints: totalPoints ?? this.totalPoints,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }

  /// Actualiza el progreso de una pista específica
  PlayerProgress updateClueProgress(String clueId, PlayerClueProgress newProgress) {
    final updatedClues = clues.map((clue) {
      if (clue.clueId == clueId) {
        return newProgress;
      }
      return clue;
    }).toList();

    // Si la pista no existía, la agregamos
    if (!updatedClues.any((clue) => clue.clueId == clueId)) {
      updatedClues.add(newProgress);
    }

    return copyWith(
      clues: updatedClues,
      lastActivity: DateTime.now(),
    );
  }

  /// Marca una pista como participando en colaboración
  PlayerProgress markAsParticipating(String clueId) {
    final currentProgress = getClueProgress(clueId);
    final newProgress = (currentProgress ?? PlayerClueProgress(clueId: clueId))
        .copyWith(
      collaborativeStatus: CollaborativeClueStatus.participating,
      participatedAt: DateTime.now(),
    );

    return updateClueProgress(clueId, newProgress);
  }

  /// Marca una pista colaborativa como completada
  PlayerProgress markCollaborativeAsCompleted(String clueId) {
    final currentProgress = getClueProgress(clueId);
    final newProgress = (currentProgress ?? PlayerClueProgress(clueId: clueId))
        .copyWith(
      status: ClueStatus.discovered,
      collaborativeStatus: CollaborativeClueStatus.completed,
      discoveredAt: DateTime.now(),
      completedAt: DateTime.now(),
    );

    return updateClueProgress(clueId, newProgress);
  }

  /// Marca una pista colaborativa como expirada
  PlayerProgress markCollaborativeAsExpired(String clueId) {
    final currentProgress = getClueProgress(clueId);
    final newProgress = (currentProgress ?? PlayerClueProgress(clueId: clueId))
        .copyWith(
      collaborativeStatus: CollaborativeClueStatus.expired,
    );

    return updateClueProgress(clueId, newProgress);
  }
}