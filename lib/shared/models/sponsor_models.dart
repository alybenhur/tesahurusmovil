// lib/shared/models/sponsor_models.dart
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sponsor_models.g.dart';

/// Modelo principal de Sponsor
@JsonSerializable()
class Sponsor {
  @JsonKey(name: '_id')
  final String? id;

  final String nit;
  final String nombreEmpresa;
  final String representanteLegal;
  final String celular;
  final String correo;
  final String logo;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? updatedAt;

  const Sponsor({
    this.id,
    required this.nit,
    required this.nombreEmpresa,
    required this.representanteLegal,
    required this.celular,
    required this.correo,
    required this.logo,
    this.createdAt,
    this.updatedAt,
  });

  /// Crear Sponsor desde JSON (response del backend)
  factory Sponsor.fromJson(Map<String, dynamic> json) => _$SponsorFromJson(json);

  /// Convertir Sponsor a JSON (para enviar al backend)
  Map<String, dynamic> toJson() => _$SponsorToJson(this);

  /// Crear copia con modificaciones
  Sponsor copyWith({
    String? id,
    String? nit,
    String? nombreEmpresa,
    String? representanteLegal,
    String? celular,
    String? correo,
    String? logo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Sponsor(
      id: id ?? this.id,
      nit: nit ?? this.nit,
      nombreEmpresa: nombreEmpresa ?? this.nombreEmpresa,
      representanteLegal: representanteLegal ?? this.representanteLegal,
      celular: celular ?? this.celular,
      correo: correo ?? this.correo,
      logo: logo ?? this.logo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Sponsor(id: $id, nit: $nit, nombreEmpresa: $nombreEmpresa, representanteLegal: $representanteLegal, celular: $celular, correo: $correo, logo: $logo)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Sponsor &&
        other.id == id &&
        other.nit == nit &&
        other.nombreEmpresa == nombreEmpresa &&
        other.representanteLegal == representanteLegal &&
        other.celular == celular &&
        other.correo == correo &&
        other.logo == logo;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      nit,
      nombreEmpresa,
      representanteLegal,
      celular,
      correo,
      logo,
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

/// Request para crear un nuevo sponsor
@JsonSerializable()
class CreateSponsorRequest {
  final String nit;
  final String nombreEmpresa;
  final String representanteLegal;
  final String celular;
  final String correo;
  final String logo;

  const CreateSponsorRequest({
    required this.nit,
    required this.nombreEmpresa,
    required this.representanteLegal,
    required this.celular,
    required this.correo,
    required this.logo,
  });

  factory CreateSponsorRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSponsorRequestFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$CreateSponsorRequestToJson(this);

    // Aplicar transformaciones de limpieza
    return {
      'nit': (json['nit'] as String).trim(),
      'nombreEmpresa': (json['nombreEmpresa'] as String).trim(),
      'representanteLegal': (json['representanteLegal'] as String).trim(),
      'celular': (json['celular'] as String).trim(),
      'correo': (json['correo'] as String).trim().toLowerCase(),
      'logo': (json['logo'] as String).trim(),
    };
  }

  /// Crear desde un Sponsor existente
  factory CreateSponsorRequest.fromSponsor(Sponsor sponsor) {
    return CreateSponsorRequest(
      nit: sponsor.nit,
      nombreEmpresa: sponsor.nombreEmpresa,
      representanteLegal: sponsor.representanteLegal,
      celular: sponsor.celular,
      correo: sponsor.correo,
      logo: sponsor.logo,
    );
  }
}

/// Request para actualizar un sponsor existente
@JsonSerializable()
class UpdateSponsorRequest {
  final String? nit;
  final String? nombreEmpresa;
  final String? representanteLegal;
  final String? celular;
  final String? correo;
  final String? logo;

  const UpdateSponsorRequest({
    this.nit,
    this.nombreEmpresa,
    this.representanteLegal,
    this.celular,
    this.correo,
    this.logo,
  });

  factory UpdateSponsorRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateSponsorRequestFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$UpdateSponsorRequestToJson(this);
    final Map<String, dynamic> cleanJson = {};

    // Solo incluir campos no nulos y aplicar transformaciones
    json.forEach((key, value) {
      if (value != null) {
        switch (key) {
          case 'nit':
          case 'nombreEmpresa':
          case 'representanteLegal':
          case 'celular':
          case 'logo':
            cleanJson[key] = (value as String).trim();
            break;
          case 'correo':
            cleanJson[key] = (value as String).trim().toLowerCase();
            break;
          default:
            cleanJson[key] = value;
        }
      }
    });

    return cleanJson;
  }
}

/// Clase para validaciones de Sponsor
class SponsorValidation {
  /// Validar NIT colombiano (formato: 12345678-9)
  static String? validateNit(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El NIT es requerido';
    }

    final nit = value.trim();

    // Regex del backend: /^[0-9]{8,15}-[0-9]$/
    final nitRegex = RegExp(r'^[0-9]{8,15}-[0-9]$');

    if (!nitRegex.hasMatch(nit)) {
      return 'NIT invÃ¡lido. Formato: 12345678-9';
    }

    return null;
  }

  /// Validar nombre de empresa
  static String? validateNombreEmpresa(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre de la empresa es requerido';
    }

    final nombre = value.trim();

    if (nombre.length > 200) {
      return 'El nombre no puede exceder 200 caracteres';
    }

    return null;
  }

  /// Validar representante legal
  static String? validateRepresentanteLegal(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El representante legal es requerido';
    }

    final representante = value.trim();

    if (representante.length > 100) {
      return 'El nombre no puede exceder 100 caracteres';
    }

    return null;
  }

  /// Validar celular colombiano (formato: +57 300 123 4567 o 3001234567)
  static String? validateCelular(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El celular es requerido';
    }

    final celular = value.trim();

    // Regex del backend: /^(\+57|57)?[3][0-9]{9}$/
    final celularRegex = RegExp(r'^(\+57|57)?[3][0-9]{9}$');

    if (!celularRegex.hasMatch(celular)) {
      return 'Celular invÃ¡lido. Formato: +57 300 123 4567';
    }

    return null;
  }

  /// Validar email
  static String? validateCorreo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es requerido';
    }

    final correo = value.trim().toLowerCase();

    // Regex del backend: /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (!emailRegex.hasMatch(correo)) {
      return 'Correo invÃ¡lido';
    }

    return null;
  }

  /// Validar logo URL
  static String? validateLogo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El logo es requerido';
    }

    final logo = value.trim();

    // ValidaciÃ³n bÃ¡sica de URL
    final uri = Uri.tryParse(logo);
    if (uri == null || !uri.hasAbsolutePath) {
      return 'URL del logo invÃ¡lida';
    }

    return null;
  }

  /// Validar todos los campos de un sponsor
  static Map<String, String> validateSponsor({
    required String nit,
    required String nombreEmpresa,
    required String representanteLegal,
    required String celular,
    required String correo,
    required String logo,
  }) {
    final Map<String, String> errors = {};

    final nitError = validateNit(nit);
    if (nitError != null) errors['nit'] = nitError;

    final nombreError = validateNombreEmpresa(nombreEmpresa);
    if (nombreError != null) errors['nombreEmpresa'] = nombreError;

    final representanteError = validateRepresentanteLegal(representanteLegal);
    if (representanteError != null) errors['representanteLegal'] = representanteError;

    final celularError = validateCelular(celular);
    if (celularError != null) errors['celular'] = celularError;

    final correoError = validateCorreo(correo);
    if (correoError != null) errors['correo'] = correoError;

    final logoError = validateLogo(logo);
    if (logoError != null) errors['logo'] = logoError;

    return errors;
  }
}

/// Enum para estados de operaciones de sponsors
enum SponsorOperationStatus {
  idle,
  loading,
  success,
  error,
}

/// Clase para el resultado de operaciones de sponsors
@JsonSerializable()
class SponsorOperationResult {
  final bool success;
  final String? message;
  final Sponsor? sponsor;

  const SponsorOperationResult({
    required this.success,
    this.message,
    this.sponsor,
  });

  factory SponsorOperationResult.fromJson(Map<String, dynamic> json) =>
      _$SponsorOperationResultFromJson(json);

  Map<String, dynamic> toJson() => _$SponsorOperationResultToJson(this);

  factory SponsorOperationResult.success({String? message, Sponsor? sponsor}) {
    return SponsorOperationResult(
      success: true,
      message: message,
      sponsor: sponsor,
    );
  }

  factory SponsorOperationResult.error(String message) {
    return SponsorOperationResult(
      success: false,
      message: message,
    );
  }
}

// ðŸ†• NUEVOS MODELOS PARA PISTAS COLABORATIVAS Y PUJAS

/// InformaciÃ³n de puja para una pista colaborativa especÃ­fica
@JsonSerializable()
class BidInfo {
  final bool hasBid;
  final int currentBid;
  final String? currentBidderId;
  final String? currentBidderName;
  final int minimumNextBid;
  final bool isUserBidding;

  const BidInfo({
    required this.hasBid,
    required this.currentBid,
    this.currentBidderId,
    this.currentBidderName,
    required this.minimumNextBid,
    required this.isUserBidding,
  });

  factory BidInfo.fromJson(Map<String, dynamic> json) => _$BidInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BidInfoToJson(this);

  /// Verificar si el usuario actual es quien tiene la puja mÃ¡s alta
  bool get isCurrentUserWinning => isUserBidding && hasBid;

  /// Obtener texto del estado de la puja
  String get statusText {
    if (!hasBid) return 'Sin pujas';
    if (isCurrentUserWinning) return 'Tu puja estÃ¡ ganando';
    return 'Puja de $currentBidderName';
  }

  /// Obtener el monto formateado de la puja actual
  String get formattedCurrentBid => _formatCurrency(currentBid);

  /// Obtener el monto formateado de la siguiente puja mÃ­nima
  String get formattedMinimumNextBid => _formatCurrency(minimumNextBid);

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

/// Detalles de una pista colaborativa individual
@JsonSerializable()
class CollaborativeClueDetail {
  @JsonKey(name: '_id')
  final String id;
  final String title;
  final int requiredPlayers;
  final BidInfo bidInfo;

  const CollaborativeClueDetail({
    required this.id,
    required this.title,
    required this.requiredPlayers,
    required this.bidInfo,
  });

  factory CollaborativeClueDetail.fromJson(Map<String, dynamic> json) =>
      _$CollaborativeClueDetailFromJson(json);

  Map<String, dynamic> toJson() => _$CollaborativeClueDetailToJson(this);

  /// Verificar si esta pista tiene pujas activas
  bool get hasActiveBids => bidInfo.hasBid;

  /// Verificar si el usuario puede pujar en esta pista
  bool get canUserBid => !bidInfo.isUserBidding;

  /// Obtener descripciÃ³n de jugadores requeridos
  String get playersDescription => '$requiredPlayers ${requiredPlayers == 1 ? 'jugador' : 'jugadores'}';
}

/// InformaciÃ³n de subasta para juegos disponibles (ACTUALIZADA)
@JsonSerializable()
class AuctionInfo {
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime closingDate;
  final int startingAmount;
  final int incrementValue;

  const AuctionInfo({
    required this.closingDate,
    required this.startingAmount,
    required this.incrementValue,
  });

  factory AuctionInfo.fromJson(Map<String, dynamic> json) => _$AuctionInfoFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionInfoToJson(this);

  /// Verificar si la subasta estÃ¡ por cerrar (menos de 24 horas)
  bool get isClosingSoon {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inHours <= 24 && difference.inHours > 0;
  }

  /// Verificar si la subasta ya cerrÃ³
  bool get isClosed => DateTime.now().isAfter(closingDate);

  /// Obtener dÃ­as restantes
  int get daysRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inDays.clamp(0, double.infinity).toInt();
  }

  /// Obtener horas restantes
  int get hoursRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inHours.clamp(0, double.infinity).toInt();
  }

  /// Formatear fecha de cierre
  String get formattedClosingDate => '${closingDate.day}/${closingDate.month}/${closingDate.year} ${closingDate.hour}:${closingDate.minute.toString().padLeft(2, '0')}';

  /// Formatear monto inicial
  String get formattedStartingAmount => '\$${startingAmount.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Formatear incremento
  String get formattedIncrementValue => '\$${incrementValue.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// Juego disponible para patrocinio (ACTUALIZADO)
@JsonSerializable()
class AvailableGame {
  final String id;
  final String name;
  final String description;
  final int maxPlayers;
  final int collaborativeClues;
  final bool hasActiveAuction;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime createdAt;
  final AuctionInfo? auctionInfo;

  // ðŸ†• NUEVO: Detalles de pistas colaborativas
  final List<CollaborativeClueDetail> collaborativeCluesDetails;

  const AvailableGame({
    required this.id,
    required this.name,
    required this.description,
    required this.maxPlayers,
    required this.collaborativeClues,
    required this.hasActiveAuction,
    required this.createdAt,
    this.auctionInfo,
    required this.collaborativeCluesDetails,
  });

  factory AvailableGame.fromJson(Map<String, dynamic> json) => _$AvailableGameFromJson(json);
  Map<String, dynamic> toJson() => _$AvailableGameToJson(this);

  /// Obtener pistas con pujas activas
  List<CollaborativeClueDetail> get cluesWithBids =>
      collaborativeCluesDetails.where((clue) => clue.hasActiveBids).toList();

  /// Obtener pistas sin pujas
  List<CollaborativeClueDetail> get cluesWithoutBids =>
      collaborativeCluesDetails.where((clue) => !clue.hasActiveBids).toList();

  /// Verificar si el usuario ya estÃ¡ pujando en alguna pista
  bool get isUserBiddingOnAnyClue =>
      collaborativeCluesDetails.any((clue) => clue.bidInfo.isUserBidding);

  /// Obtener total de pujas activas en el juego
  int get totalActiveBids =>
      collaborativeCluesDetails.where((clue) => clue.hasActiveBids).length;

  /// Obtener descripciÃ³n de estado de pujas
  String get biddingStatusDescription {
    final activeBids = totalActiveBids;
    final totalClues = collaborativeCluesDetails.length;

    if (activeBids == 0) return 'Sin pujas activas';
    if (activeBids == totalClues) return 'Todas las pistas tienen pujas';
    return '$activeBids de $totalClues pistas con pujas';
  }

  /// Buscar una pista por ID
  CollaborativeClueDetail? getClueById(String clueId) {
    try {
      return collaborativeCluesDetails.firstWhere((clue) => clue.id == clueId);
    } catch (e) {
      return null;
    }
  }

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// InformaciÃ³n bÃ¡sica del sponsor en respuestas
@JsonSerializable()
class SponsorInfo {
  final String id;
  final String name;

  const SponsorInfo({
    required this.id,
    required this.name,
  });

  factory SponsorInfo.fromJson(Map<String, dynamic> json) => _$SponsorInfoFromJson(json);
  Map<String, dynamic> toJson() => _$SponsorInfoToJson(this);
}

/// Respuesta del endpoint sponsor/:sponsorId/available-games (ACTUALIZADA)
@JsonSerializable()
class AvailableGamesResponse {
  final List<AvailableGame> availableGames;
  final int totalAvailable;
  final SponsorInfo sponsorInfo;

  const AvailableGamesResponse({
    required this.availableGames,
    required this.totalAvailable,
    required this.sponsorInfo,
  });

  factory AvailableGamesResponse.fromJson(Map<String, dynamic> json) =>
      _$AvailableGamesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AvailableGamesResponseToJson(this);

  bool get hasGames => availableGames.isNotEmpty;

  List<AvailableGame> get gamesWithAuction =>
      availableGames.where((game) => game.hasActiveAuction).toList();

  List<AvailableGame> get gamesWithoutAuction =>
      availableGames.where((game) => !game.hasActiveAuction).toList();

  /// ðŸ†• NUEVO: Obtener juegos donde ya hay pujas activas
  List<AvailableGame> get gamesWithActiveBids =>
      availableGames.where((game) => game.totalActiveBids > 0).toList();

  /// ðŸ†• NUEVO: Obtener juegos sin ninguna puja
  List<AvailableGame> get gamesWithoutAnyBids =>
      availableGames.where((game) => game.totalActiveBids == 0).toList();

  /// ðŸ†• NUEVO: Obtener total de pistas disponibles para pujar
  int get totalCluesAvailable =>
      availableGames.fold(0, (sum, game) => sum + game.collaborativeCluesDetails.length);

  /// ðŸ†• NUEVO: Obtener total de pujas activas en todos los juegos
  int get totalActiveBids =>
      availableGames.fold(0, (sum, game) => sum + game.totalActiveBids);
}

// ðŸ†• NUEVOS MODELOS PARA REALIZAR PUJAS

/// Request para realizar una puja en una pista especÃ­fica
/// Estructura segÃºn backend: POST /games/:gameId/bid
@JsonSerializable()
class PlaceBidRequest {
  final String clueId;
  final String sponsorId;
  final int amount;

  const PlaceBidRequest({
    required this.clueId,
    required this.sponsorId,
    required this.amount,
  });

  factory PlaceBidRequest.fromJson(Map<String, dynamic> json) =>
      _$PlaceBidRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceBidRequestToJson(this);
}

// ðŸ†• NUEVOS MODELOS PARA RESPUESTA DE PUJA (ESTRUCTURA REAL DEL BACKEND)

/// InformaciÃ³n de una pista en la respuesta de subasta
@JsonSerializable()
class BiddableClue {
  final String clueId;
  final String clueTitle;
  final int currentBid;
  final String? currentBidderId;
  final String? currentBidderName;
  final bool isWon;

  const BiddableClue({
    required this.clueId,
    required this.clueTitle,
    required this.currentBid,
    this.currentBidderId,
    this.currentBidderName,
    required this.isWon,
  });

  factory BiddableClue.fromJson(Map<String, dynamic> json) =>
      _$BiddableClueFromJson(json);

  Map<String, dynamic> toJson() => _$BiddableClueToJson(this);

  /// Verificar si tiene pujador actual
  bool get hasBidder => currentBidderId != null && currentBidderName != null;

  /// Formatear puja actual
  String get formattedCurrentBid => '\$${currentBid.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';
}

/// Respuesta al realizar una puja (ESTRUCTURA REAL DEL BACKEND)
@JsonSerializable()
class PlaceBidResponse {
  final String id;
  final String gameId;
  final String gameName;
  final int startingAmount;
  final int incrementValue;
  final String status;
  final List<BiddableClue> biddableClues;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime closingDate;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime createdAt;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime updatedAt;

  const PlaceBidResponse({
    required this.id,
    required this.gameId,
    required this.gameName,
    required this.startingAmount,
    required this.incrementValue,
    required this.status,
    required this.biddableClues,
    required this.closingDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlaceBidResponse.fromJson(Map<String, dynamic> json) =>
      _$PlaceBidResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceBidResponseToJson(this);

  /// Verificar si la respuesta indica Ã©xito (puja realizada)
  bool get success => status == 'active';

  /// Obtener mensaje basado en el estado
  String get message => success
      ? 'Â¡Puja realizada exitosamente en $gameName!'
      : 'Estado de subasta: $status';

  /// Buscar informaciÃ³n de una pista especÃ­fica
  BiddableClue? getClueById(String clueId) {
    try {
      return biddableClues.firstWhere((clue) => clue.clueId == clueId);
    } catch (e) {
      return null;
    }
  }

  /// Verificar si el usuario tiene pujas ganadoras
  List<BiddableClue> get wonClues =>
      biddableClues.where((clue) => clue.isWon).toList();

  /// Obtener total de pistas con pujas
  int get totalBiddableClues => biddableClues.length;

  /// Verificar si la subasta estÃ¡ activa
  bool get isActive => status == 'active';

  /// Verificar si la subasta estÃ¡ cerrada
  bool get isClosed => DateTime.now().isAfter(closingDate);

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();

  // ðŸ”§ DEPRECATED: MÃ©todos para compatibilidad con cÃ³digo anterior
  factory PlaceBidResponse.success(String message, {BidInfo? bidInfo}) {
    // Este factory ya no se usa con la nueva estructura, pero lo mantenemos por compatibilidad
    throw UnimplementedError('Use PlaceBidResponse.fromJson instead');
  }

  factory PlaceBidResponse.error(String message) {
    // Este factory ya no se usa con la nueva estructura, pero lo mantenemos por compatibilidad
    throw UnimplementedError('Use PlaceBidResponse.fromJson instead');
  }
}

@JsonSerializable()
class ClueInfo {
  final String id;
  final String title;
  final String description;

  const ClueInfo({
    required this.id,
    required this.title,
    required this.description,
  });

  factory ClueInfo.fromJson(Map<String, dynamic> json) => _$ClueInfoFromJson(json);
  Map<String, dynamic> toJson() => _$ClueInfoToJson(this);
}

/// Información de la puja del sponsor actual
@JsonSerializable()
class SponsorBid {
  final int amount;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime timestamp;
  final bool isWinning;

  const SponsorBid({
    required this.amount,
    required this.timestamp,
    required this.isWinning,
  });

  factory SponsorBid.fromJson(Map<String, dynamic> json) => _$SponsorBidFromJson(json);
  Map<String, dynamic> toJson() => _$SponsorBidToJson(this);

  /// Formatear monto de la puja
  String get formattedAmount => '\$${amount.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Obtener tiempo transcurrido desde la puja
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return 'hace ${difference.inDays} día${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'hace ${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'hace ${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'hace un momento';
    }
  }

  /// Obtener estado como texto
  String get statusText => isWinning ? 'Ganando' : 'Superada';

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// Estado actual de la subasta para una pista específica
@JsonSerializable()
class AuctionStatus {
  final int currentHighestBid;
  final String currentWinnerId;
  final String currentWinnerName;
  final int nextMinimumBid;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime closingDate;
  final int incrementValue;

  const AuctionStatus({
    required this.currentHighestBid,
    required this.currentWinnerId,
    required this.currentWinnerName,
    required this.nextMinimumBid,
    required this.closingDate,
    required this.incrementValue,
  });

  factory AuctionStatus.fromJson(Map<String, dynamic> json) => _$AuctionStatusFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionStatusToJson(this);

  /// Formatear puja más alta actual
  String get formattedCurrentHighestBid => '\$${currentHighestBid.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Formatear siguiente puja mínima
  String get formattedNextMinimumBid => '\$${nextMinimumBid.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Formatear incremento
  String get formattedIncrementValue => '\$${incrementValue.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Verificar si la subasta está por cerrar (menos de 24 horas)
  bool get isClosingSoon {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inHours <= 24 && difference.inHours > 0;
  }

  /// Verificar si la subasta está por cerrar muy pronto (menos de 2 horas)
  bool get isClosingVerySoon {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inHours <= 2 && difference.inHours > 0;
  }

  /// Verificar si la subasta ya cerró
  bool get isClosed => DateTime.now().isAfter(closingDate);

  /// Obtener días restantes
  int get daysRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inDays.clamp(0, double.infinity).toInt();
  }

  /// Obtener horas restantes
  int get hoursRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inHours.clamp(0, double.infinity).toInt();
  }

  /// Obtener minutos restantes
  int get minutesRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inMinutes.clamp(0, double.infinity).toInt();
  }

  /// Obtener duración restante
  Duration get timeRemaining {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.isNegative ? Duration.zero : difference;
  }

  /// Formatear tiempo restante como string
  String get formattedTimeRemaining {
    final remaining = timeRemaining;
    if (remaining == Duration.zero) return 'Cerrada';

    if (remaining.inDays > 0) {
      return '${remaining.inDays}d ${remaining.inHours % 24}h';
    } else if (remaining.inHours > 0) {
      return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
    } else {
      return '${remaining.inMinutes}m';
    }
  }

  /// Formatear fecha de cierre
  String get formattedClosingDate => '${closingDate.day}/${closingDate.month}/${closingDate.year} ${closingDate.hour}:${closingDate.minute.toString().padLeft(2, '0')}';

  /// Obtener estado como texto
  String get statusText {
    if (isClosed) return 'Subasta cerrada';
    if (isClosingVerySoon) return 'Cerrando en ${formattedTimeRemaining}';
    if (isClosingSoon) return 'Cierra hoy';
    return 'Activa - ${formattedTimeRemaining} restantes';
  }

  /// Obtener color del estado
  Color get statusColor {
    if (isClosed) return Colors.red;
    if (isClosingVerySoon) return Colors.red;
    if (isClosingSoon) return Colors.orange;
    return Colors.green;
  }

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// Puja activa individual del sponsor
@JsonSerializable()
class ActiveBid {
  final String id;
  final String name;
  final String description;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime createdAt;
  final ClueInfo clueInfo;
  final SponsorBid sponsorBid;
  final AuctionStatus auctionStatus;

  const ActiveBid({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.clueInfo,
    required this.sponsorBid,
    required this.auctionStatus,
  });

  factory ActiveBid.fromJson(Map<String, dynamic> json) => _$ActiveBidFromJson(json);
  Map<String, dynamic> toJson() => _$ActiveBidToJson(this);

  /// Verificar si el sponsor está ganando esta puja
  bool get isWinning => sponsorBid.isWinning;

  /// Verificar si se puede actualizar la puja (no está ganando y no está cerrada)
  bool get canUpdateBid => !isWinning && !auctionStatus.isClosed;

  /// Obtener diferencia entre mi puja y la más alta
  int get bidDifference => auctionStatus.currentHighestBid - sponsorBid.amount;

  /// Formatear diferencia de puja
  String get formattedBidDifference => '\$${bidDifference.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Obtener descripción del estado de la puja
  String get bidStatusDescription {
    if (auctionStatus.isClosed) {
      return isWinning ? 'Ganaste esta puja' : 'Perdiste esta puja';
    }

    if (isWinning) {
      return '¡Estás ganando!';
    } else {
      return 'Superado por $formattedBidDifference';
    }
  }

  /// Obtener prioridad para ordenamiento (pujas perdiendo primero, luego por tiempo)
  int get priority {
    if (auctionStatus.isClosed) return 3; // Menos prioritarias las cerradas
    if (auctionStatus.isClosingVerySoon) return 0; // Más prioritarias las que cierran pronto
    if (!isWinning) return 1; // Prioritarias las que estás perdiendo
    return 2; // Menos prioritarias las que estás ganando
  }

  /// Verificar si requiere atención urgente
  bool get requiresAttention => canUpdateBid && (auctionStatus.isClosingSoon || !isWinning);

  /// Calcular puja sugerida para superar la actual
  int get suggestedBid => auctionStatus.nextMinimumBid + auctionStatus.incrementValue;

  /// Formatear puja sugerida
  String get formattedSuggestedBid => '\$${suggestedBid.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  // Helper methods para DateTime
  static DateTime _dateTimeFromJson(String value) => DateTime.parse(value);
  static String _dateTimeToJson(DateTime value) => value.toIso8601String();
}

/// Respuesta del endpoint /user/:userId/active-bids
@JsonSerializable()
class ActiveBidsResponse {
  final List<ActiveBid> activeBids;
  final int totalActiveBids;
  final SponsorInfo sponsorInfo;

  const ActiveBidsResponse({
    required this.activeBids,
    required this.totalActiveBids,
    required this.sponsorInfo,
  });

  factory ActiveBidsResponse.fromJson(Map<String, dynamic> json) =>
      _$ActiveBidsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveBidsResponseToJson(this);

  /// Verificar si hay pujas activas
  bool get hasActiveBids => activeBids.isNotEmpty;

  /// Obtener pujas que está ganando
  List<ActiveBid> get winningBids => activeBids.where((bid) => bid.isWinning).toList();

  /// Obtener pujas que está perdiendo
  List<ActiveBid> get losingBids => activeBids.where((bid) => !bid.isWinning && !bid.auctionStatus.isClosed).toList();

  /// Obtener pujas cerradas
  List<ActiveBid> get closedBids => activeBids.where((bid) => bid.auctionStatus.isClosed).toList();

  /// Obtener pujas que requieren atención (perdiendo o por cerrar)
  List<ActiveBid> get bidsRequiringAttention => activeBids.where((bid) => bid.requiresAttention).toList();

  /// Obtener pujas que cierran pronto (menos de 24h)
  List<ActiveBid> get bidsClosingSoon => activeBids.where((bid) => bid.auctionStatus.isClosingSoon && !bid.auctionStatus.isClosed).toList();

  /// Obtener estadísticas resumidas
  Map<String, int> get statistics => {
    'total': totalActiveBids,
    'winning': winningBids.length,
    'losing': losingBids.length,
    'closed': closedBids.length,
    'closingSoon': bidsClosingSoon.length,
    'requireAttention': bidsRequiringAttention.length,
  };

  /// Obtener pujas ordenadas por prioridad
  List<ActiveBid> get bidsOrderedByPriority {
    final sorted = List<ActiveBid>.from(activeBids);
    sorted.sort((a, b) {
      // Primero por prioridad, luego por tiempo restante
      final priorityComparison = a.priority.compareTo(b.priority);
      if (priorityComparison != 0) return priorityComparison;

      return a.auctionStatus.closingDate.compareTo(b.auctionStatus.closingDate);
    });
    return sorted;
  }

  /// Calcular monto total invertido en pujas
  int get totalAmountInvested => activeBids.fold(0, (sum, bid) => sum + bid.sponsorBid.amount);

  /// Formatear monto total invertido
  String get formattedTotalInvested => '\$${totalAmountInvested.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
  )}';

  /// Buscar una puja por ID
  ActiveBid? getBidById(String bidId) {
    try {
      return activeBids.firstWhere((bid) => bid.id == bidId);
    } catch (e) {
      return null;
    }
  }
}

/// Request para actualizar una puja existente
@JsonSerializable()
class UpdateBidRequest {
  final String clueId;
  final String sponsorId;
  final int newAmount;

  const UpdateBidRequest({
    required this.clueId,
    required this.sponsorId,
    required this.newAmount,
  });

  factory UpdateBidRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateBidRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBidRequestToJson(this);
}

/// Enum para filtros de pujas activas
enum ActiveBidFilter {
  all,
  winning,
  losing,
  closingSoon,
  closed,
  requireAttention,
}

/// Extensión para obtener información de los filtros
extension ActiveBidFilterExtension on ActiveBidFilter {
  String get displayName {
    switch (this) {
      case ActiveBidFilter.all:
        return 'Todas';
      case ActiveBidFilter.winning:
        return 'Ganando';
      case ActiveBidFilter.losing:
        return 'Perdiendo';
      case ActiveBidFilter.closingSoon:
        return 'Por cerrar';
      case ActiveBidFilter.closed:
        return 'Cerradas';
      case ActiveBidFilter.requireAttention:
        return 'Requieren atención';
    }
  }

  IconData get icon {
    switch (this) {
      case ActiveBidFilter.all:
        return Icons.list;
      case ActiveBidFilter.winning:
        return Icons.emoji_events;
      case ActiveBidFilter.losing:
        return Icons.trending_down;
      case ActiveBidFilter.closingSoon:
        return Icons.access_time;
      case ActiveBidFilter.closed:
        return Icons.lock;
      case ActiveBidFilter.requireAttention:
        return Icons.warning;
    }
  }

  Color get color {
    switch (this) {
      case ActiveBidFilter.all:
        return Colors.blue;
      case ActiveBidFilter.winning:
        return Colors.green;
      case ActiveBidFilter.losing:
        return Colors.red;
      case ActiveBidFilter.closingSoon:
        return Colors.orange;
      case ActiveBidFilter.closed:
        return Colors.grey;
      case ActiveBidFilter.requireAttention:
        return Colors.amber;
    }
  }
}