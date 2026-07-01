// lib/shared/models/game_sponsor_association_models.dart
import 'package:json_annotation/json_annotation.dart';

part 'game_sponsor_association_models.g.dart';

/// Enum para tipos de patrocinio
enum SponsorshipType {
  @JsonValue('main')
  main,
  @JsonValue('secondary')
  secondary,
  @JsonValue('media')
  media,
  @JsonValue('prize')
  prize,
}

/// Modelo para registros de desbloqueo por jugador
@JsonSerializable()
class UnlockRecord {
  @JsonKey(name: 'playerId')
  final String playerId;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime unlockedAt;

  const UnlockRecord({
    required this.playerId,
    required this.unlockedAt,
  });

  factory UnlockRecord.fromJson(Map<String, dynamic> json) => _$UnlockRecordFromJson(json);
  Map<String, dynamic> toJson() => _$UnlockRecordToJson(this);

  @override
  String toString() {
    return 'UnlockRecord(playerId: $playerId, unlockedAt: $unlockedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UnlockRecord &&
        other.playerId == playerId &&
        other.unlockedAt == unlockedAt;
  }

  @override
  int get hashCode => Object.hash(playerId, unlockedAt);

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// Modelo principal de GameSponsorAssociation
@JsonSerializable()
class GameSponsorAssociation {
  @JsonKey(name: '_id')
  final String? id;

  final String gameId;
  final String sponsorId;
  final String? clueId; // null = sponsor general, valor = sponsor de pista específica
  final SponsorshipType sponsorshipType;
  final double? sponsorshipAmount;
  final String? sponsorshipDescription;
  final int totalUnlocks;
  final List<UnlockRecord> unlockedFor;
  final bool isActive;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? updatedAt;

  const GameSponsorAssociation({
    this.id,
    required this.gameId,
    required this.sponsorId,
    this.clueId,
    required this.sponsorshipType,
    this.sponsorshipAmount,
    this.sponsorshipDescription,
    required this.totalUnlocks,
    required this.unlockedFor,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  /// Crear GameSponsorAssociation desde JSON (response del backend)
  factory GameSponsorAssociation.fromJson(Map<String, dynamic> json) => _$GameSponsorAssociationFromJson(json);

  /// Convertir GameSponsorAssociation a JSON (para enviar al backend)
  Map<String, dynamic> toJson() => _$GameSponsorAssociationToJson(this);

  /// Crear copia con modificaciones
  GameSponsorAssociation copyWith({
    String? id,
    String? gameId,
    String? sponsorId,
    String? clueId,
    SponsorshipType? sponsorshipType,
    double? sponsorshipAmount,
    String? sponsorshipDescription,
    int? totalUnlocks,
    List<UnlockRecord>? unlockedFor,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GameSponsorAssociation(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      sponsorId: sponsorId ?? this.sponsorId,
      clueId: clueId ?? this.clueId,
      sponsorshipType: sponsorshipType ?? this.sponsorshipType,
      sponsorshipAmount: sponsorshipAmount ?? this.sponsorshipAmount,
      sponsorshipDescription: sponsorshipDescription ?? this.sponsorshipDescription,
      totalUnlocks: totalUnlocks ?? this.totalUnlocks,
      unlockedFor: unlockedFor ?? this.unlockedFor,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Verificar si es una asociación general (sin pista específica)
  bool get isGeneralSponsorship => clueId == null;

  /// Verificar si es una asociación de pista específica
  bool get isClueSponsorship => clueId != null;

  /// Obtener número de jugadores únicos que han desbloqueado
  int get uniqueUnlockCount => unlockedFor.length;

  @override
  String toString() {
    return 'GameSponsorAssociation(id: $id, gameId: $gameId, sponsorId: $sponsorId, clueId: $clueId, sponsorshipType: $sponsorshipType, totalUnlocks: $totalUnlocks, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameSponsorAssociation &&
        other.id == id &&
        other.gameId == gameId &&
        other.sponsorId == sponsorId &&
        other.clueId == clueId &&
        other.sponsorshipType == sponsorshipType &&
        other.isActive == isActive;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      gameId,
      sponsorId,
      clueId,
      sponsorshipType,
      isActive,
    );
  }

  // Helper methods para DateTime
  static DateTime? _dateTimeFromJson(String? value) {
    return value != null ? DateTime.parse(value) : null;
  }

  static String? _dateTimeToJson(DateTime? value) {
    return value?.toIso8601String();
  }
}

/// Request para crear una nueva asociación
@JsonSerializable()
class CreateGameSponsorAssociationRequest {
  final String gameId;
  final String sponsorId;
  final String? clueId; // null = sponsor general
  final SponsorshipType sponsorshipType;
  final double? sponsorshipAmount;
  final String? sponsorshipDescription;
  final bool isActive;

  const CreateGameSponsorAssociationRequest({
    required this.gameId,
    required this.sponsorId,
    this.clueId,
    this.sponsorshipType = SponsorshipType.secondary,
    this.sponsorshipAmount,
    this.sponsorshipDescription,
    this.isActive = true,
  });

  factory CreateGameSponsorAssociationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateGameSponsorAssociationRequestFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$CreateGameSponsorAssociationRequestToJson(this);

    // Aplicar transformaciones de limpieza
    final Map<String, dynamic> cleanJson = {};

    json.forEach((key, value) {
      switch (key) {
        case 'sponsorshipDescription':
          if (value != null) cleanJson[key] = (value as String).trim();
          break;
        default:
          if (value != null) cleanJson[key] = value;
      }
    });

    return cleanJson;
  }

  /// Crear desde una asociación existente
  factory CreateGameSponsorAssociationRequest.fromAssociation(GameSponsorAssociation association) {
    return CreateGameSponsorAssociationRequest(
      gameId: association.gameId,
      sponsorId: association.sponsorId,
      clueId: association.clueId,
      sponsorshipType: association.sponsorshipType,
      sponsorshipAmount: association.sponsorshipAmount,
      sponsorshipDescription: association.sponsorshipDescription,
      isActive: association.isActive,
    );
  }
}

/// Request para actualizar una asociación existente
@JsonSerializable()
class UpdateGameSponsorAssociationRequest {
  final String? clueId;
  final SponsorshipType? sponsorshipType;
  final double? sponsorshipAmount;
  final String? sponsorshipDescription;
  final bool? isActive;

  const UpdateGameSponsorAssociationRequest({
    this.clueId,
    this.sponsorshipType,
    this.sponsorshipAmount,
    this.sponsorshipDescription,
    this.isActive,
  });

  factory UpdateGameSponsorAssociationRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateGameSponsorAssociationRequestFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$UpdateGameSponsorAssociationRequestToJson(this);
    final Map<String, dynamic> cleanJson = {};

    // Solo incluir campos no nulos y aplicar transformaciones
    json.forEach((key, value) {
      if (value != null) {
        switch (key) {
          case 'sponsorshipDescription':
            cleanJson[key] = (value as String).trim();
            break;
          default:
            cleanJson[key] = value;
        }
      }
    });

    return cleanJson;
  }
}

/// Clase para validaciones de GameSponsorAssociation
class GameSponsorAssociationValidation {
  /// Validar monto de patrocinio
  static String? validateSponsorshipAmount(double? value) {
    if (value != null && value < 0) {
      return 'El monto debe ser mayor o igual a 0';
    }
    return null;
  }

  /// Validar descripción de patrocinio
  static String? validateSponsorshipDescription(String? value) {
    if (value != null && value.trim().length > 500) {
      return 'La descripción no puede exceder 500 caracteres';
    }
    return null;
  }

  /// Validar IDs requeridos
  static String? validateGameId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El ID del juego es requerido';
    }
    return null;
  }

  static String? validateSponsorId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El ID del sponsor es requerido';
    }
    return null;
  }

  /// Validar todos los campos de una asociación
  static Map<String, String> validateAssociation({
    required String gameId,
    required String sponsorId,
    String? clueId,
    required SponsorshipType sponsorshipType,
    double? sponsorshipAmount,
    String? sponsorshipDescription,
  }) {
    final Map<String, String> errors = {};

    final gameIdError = validateGameId(gameId);
    if (gameIdError != null) errors['gameId'] = gameIdError;

    final sponsorIdError = validateSponsorId(sponsorId);
    if (sponsorIdError != null) errors['sponsorId'] = sponsorIdError;

    final amountError = validateSponsorshipAmount(sponsorshipAmount);
    if (amountError != null) errors['sponsorshipAmount'] = amountError;

    final descriptionError = validateSponsorshipDescription(sponsorshipDescription);
    if (descriptionError != null) errors['sponsorshipDescription'] = descriptionError;

    return errors;
  }
}

/// Enum para estados de operaciones de asociaciones
enum GameSponsorAssociationOperationStatus {
  idle,
  loading,
  success,
  error,
}

/// Clase para el resultado de operaciones de asociaciones
@JsonSerializable()
class GameSponsorAssociationOperationResult {
  final bool success;
  final String? message;
  final GameSponsorAssociation? association;

  const GameSponsorAssociationOperationResult({
    required this.success,
    this.message,
    this.association,
  });

  factory GameSponsorAssociationOperationResult.fromJson(Map<String, dynamic> json) =>
      _$GameSponsorAssociationOperationResultFromJson(json);

  Map<String, dynamic> toJson() => _$GameSponsorAssociationOperationResultToJson(this);

  factory GameSponsorAssociationOperationResult.success({
    String? message,
    GameSponsorAssociation? association,
  }) {
    return GameSponsorAssociationOperationResult(
      success: true,
      message: message,
      association: association,
    );
  }

  factory GameSponsorAssociationOperationResult.error(String message) {
    return GameSponsorAssociationOperationResult(
      success: false,
      message: message,
    );
  }
}

/// Extensiones para SponsorshipType
extension SponsorshipTypeExtension on SponsorshipType {
  /// Obtener texto legible del tipo de patrocinio
  String get displayName {
    switch (this) {
      case SponsorshipType.main:
        return 'Principal';
      case SponsorshipType.secondary:
        return 'Secundario';
      case SponsorshipType.media:
        return 'Medios';
      case SponsorshipType.prize:
        return 'Premio';
    }
  }

  /// Obtener color asociado al tipo
  int get colorValue {
    switch (this) {
      case SponsorshipType.main:
        return 0xFF4CAF50; // Verde
      case SponsorshipType.secondary:
        return 0xFF2196F3; // Azul
      case SponsorshipType.media:
        return 0xFF9C27B0; // Púrpura
      case SponsorshipType.prize:
        return 0xFFFF9800; // Naranja
    }
  }

  /// Obtener ícono asociado al tipo
  int get iconCodePoint {
    switch (this) {
      case SponsorshipType.main:
        return 0xe80e; // Icons.star
      case SponsorshipType.secondary:
        return 0xe87c; // Icons.business
      case SponsorshipType.media:
        return 0xe3f4; // Icons.campaign
      case SponsorshipType.prize:
        return 0xe8bb; // Icons.emoji_events
    }
  }
}

/// Clase helper para información enriquecida de asociaciones
class GameSponsorAssociationInfo {
  final GameSponsorAssociation association;
  final String? gameName;
  final String? sponsorName;
  final String? clueName;

  const GameSponsorAssociationInfo({
    required this.association,
    this.gameName,
    this.sponsorName,
    this.clueName,
  });

  /// Obtener descripción completa de la asociación
  String get fullDescription {
    final buffer = StringBuffer();

    if (sponsorName != null) {
      buffer.write(sponsorName);
    } else {
      buffer.write('Sponsor ${association.sponsorId}');
    }

    buffer.write(' - ');

    if (association.isGeneralSponsorship) {
      buffer.write('Sponsor general');
    } else {
      if (clueName != null) {
        buffer.write('Pista: $clueName');
      } else {
        buffer.write('Pista específica');
      }
    }

    return buffer.toString();
  }

  /// Obtener tipo de asociación como texto
  String get associationType {
    return association.isGeneralSponsorship ? 'General' : 'Pista Específica';
  }
}