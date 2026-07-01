// lib/shared/models/game_clue_stats_models.dart
import 'package:json_annotation/json_annotation.dart';

part 'game_clue_stats_models.g.dart';

/// Modelo para las estadísticas de patrocinio por tipo
@JsonSerializable()
class SponsorshipTypeStat {
  final int count;
  final double totalAmount;

  const SponsorshipTypeStat({
    required this.count,
    required this.totalAmount,
  });

  factory SponsorshipTypeStat.fromJson(Map<String, dynamic> json) =>
      _$SponsorshipTypeStatFromJson(json);
  Map<String, dynamic> toJson() => _$SponsorshipTypeStatToJson(this);

  @override
  String toString() => 'SponsorshipTypeStat(count: $count, totalAmount: $totalAmount)';
}

/// Modelo para el resumen de estadísticas del juego
@JsonSerializable()
class GameStatsSummary {
  final int totalClues;
  final double totalSponsorshipAmount;
  final int normalClues;
  final int collaborativeClues;
  final int sponsoredClues;
  final int unSponsoredClues;
  final Map<String, SponsorshipTypeStat> sponsorshipByType;
  final int totalUnlocks;

  const GameStatsSummary({
    required this.totalClues,
    required this.totalSponsorshipAmount,
    required this.normalClues,
    required this.collaborativeClues,
    required this.sponsoredClues,
    required this.unSponsoredClues,
    required this.sponsorshipByType,
    required this.totalUnlocks,
  });

  factory GameStatsSummary.fromJson(Map<String, dynamic> json) =>
      _$GameStatsSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$GameStatsSummaryToJson(this);

  /// Obtener estadística por tipo de patrocinio
  SponsorshipTypeStat getSponsorshipStat(String type) {
    return sponsorshipByType[type] ?? const SponsorshipTypeStat(count: 0, totalAmount: 0);
  }

  /// Porcentaje de pistas patrocinadas
  double get sponsorshipPercentage {
    return totalClues > 0 ? (sponsoredClues / totalClues) * 100 : 0;
  }

  @override
  String toString() => 'GameStatsSummary(totalClues: $totalClues, sponsoredClues: $sponsoredClues)';
}

/// Modelo para información del sponsor en una pista
@JsonSerializable()
class ClueStatsSponsor {
  final String sponsorId;
  final String nit;
  final String nombreEmpresa;
  final String? logo;
  final double sponsorshipAmount;
  final String sponsorshipType;
  final int totalUnlocks;
  final bool isActive;

  const ClueStatsSponsor({
    required this.sponsorId,
    required this.nit,
    required this.nombreEmpresa,
    this.logo,
    required this.sponsorshipAmount,
    required this.sponsorshipType,
    required this.totalUnlocks,
    required this.isActive,
  });

  factory ClueStatsSponsor.fromJson(Map<String, dynamic> json) =>
      _$ClueStatsSponsorFromJson(json);
  Map<String, dynamic> toJson() => _$ClueStatsSponsorToJson(this);

  /// Texto del tipo de patrocinio
  String get sponsorshipTypeDisplay {
    switch (sponsorshipType) {
      case 'main':
        return 'Principal';
      case 'secondary':
        return 'Secundario';
      case 'media':
        return 'Medios';
      case 'prize':
        return 'Premio';
      default:
        return 'Desconocido';
    }
  }

  /// Formato del monto
  String get formattedAmount {
    return '\$${sponsorshipAmount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},'
    )}';
  }

  @override
  String toString() => 'ClueStatsSponsor(sponsorId: $sponsorId, nombreEmpresa: $nombreEmpresa)';
}

/// Modelo para detalle de una pista en las estadísticas
@JsonSerializable()
class ClueStatsDetail {
  final String clueId;
  final String idPista;
  final String title;
  final String description;
  final int order;
  final String type;
  final bool isCollaborative;
  final int? requiredPlayers;
  final int? collaborativeTimeLimit;
  final String status;
  final int pointsValue;
  final ClueStatsSponsor? sponsor;
  final bool hasSponsor;

  const ClueStatsDetail({
    required this.clueId,
    required this.idPista,
    required this.title,
    required this.description,
    required this.order,
    required this.type,
    required this.isCollaborative,
    this.requiredPlayers,
    this.collaborativeTimeLimit,
    required this.status,
    required this.pointsValue,
    this.sponsor,
    required this.hasSponsor,
  });

  factory ClueStatsDetail.fromJson(Map<String, dynamic> json) =>
      _$ClueStatsDetailFromJson(json);
  Map<String, dynamic> toJson() => _$ClueStatsDetailToJson(this);

  /// Descripción del tipo de pista
  String get clueTypeDisplay {
    if (isCollaborative) {
      return 'Colaborativa (${requiredPlayers ?? 0} jugadores)';
    }
    return 'Normal';
  }

  /// Descripción del tipo de actividad
  String get activityTypeDisplay {
    switch (type.toLowerCase()) {
      case 'qr':
        return 'Código QR';
      case 'location':
        return 'Ubicación';
      case 'riddle':
        return 'Adivinanza';
      case 'photo':
        return 'Fotografía';
      default:
        return type.toUpperCase();
    }
  }

  /// Información completa del patrocinio
  String get sponsorshipInfo {
    if (!hasSponsor || sponsor == null) {
      return 'Sin patrocinio';
    }
    return '${sponsor!.nombreEmpresa} - ${sponsor!.formattedAmount} (${sponsor!.sponsorshipTypeDisplay})';
  }

  /// Color del estado del patrocinio
  int get sponsorshipStatusColor {
    if (hasSponsor && sponsor != null) {
      return 0xFF4CAF50; // Verde - Patrocinada
    }
    return 0xFF9E9E9E; // Gris - Sin patrocinio
  }

  @override
  String toString() => 'ClueStatsDetail(clueId: $clueId, title: $title, hasSponsor: $hasSponsor)';
}

/// Modelo principal para las estadísticas del juego
@JsonSerializable()
class GameClueStats {
  final String gameId;
  final GameStatsSummary summary;
  final List<ClueStatsDetail> clues;
  final DateTime generatedAt;

  const GameClueStats({
    required this.gameId,
    required this.summary,
    required this.clues,
    required this.generatedAt,
  });

  factory GameClueStats.fromJson(Map<String, dynamic> json) {
    return GameClueStats(
      gameId: json['gameId'] as String,
      summary: GameStatsSummary.fromJson(json['summary'] as Map<String, dynamic>),
      clues: (json['clues'] as List<dynamic>)
          .map((clue) => ClueStatsDetail.fromJson(clue as Map<String, dynamic>))
          .toList(),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => _$GameClueStatsToJson(this);

  /// Obtener pistas por tipo
  List<ClueStatsDetail> get collaborativeClues =>
      clues.where((clue) => clue.isCollaborative).toList();

  List<ClueStatsDetail> get normalClues =>
      clues.where((clue) => !clue.isCollaborative).toList();

  List<ClueStatsDetail> get sponsoredClues =>
      clues.where((clue) => clue.hasSponsor).toList();

  List<ClueStatsDetail> get unSponsoredClues =>
      clues.where((clue) => !clue.hasSponsor).toList();

  /// Obtener pistas ordenadas
  List<ClueStatsDetail> get orderedClues {
    final sortedClues = List<ClueStatsDetail>.from(clues);
    sortedClues.sort((a, b) => a.order.compareTo(b.order));
    return sortedClues;
  }

  /// Sponsors únicos en el juego
  List<ClueStatsSponsor> get uniqueSponsors {
    final sponsors = <String, ClueStatsSponsor>{};
    for (final clue in clues) {
      if (clue.hasSponsor && clue.sponsor != null) {
        sponsors[clue.sponsor!.sponsorId] = clue.sponsor!;
      }
    }
    return sponsors.values.toList();
  }

  /// Resumen estadístico rápido
  Map<String, dynamic> get quickStats => {
    'totalClues': summary.totalClues,
    'collaborativeClues': summary.collaborativeClues,
    'sponsoredClues': summary.sponsoredClues,
    'totalAmount': summary.totalSponsorshipAmount,
    'sponsorshipPercentage': summary.sponsorshipPercentage,
    'uniqueSponsors': uniqueSponsors.length,
  };

  @override
  String toString() => 'GameClueStats(gameId: $gameId, totalClues: ${summary.totalClues})';
}

/// Enum para filtros de la vista de resumen
enum ClueStatsFilter {
  all,
  collaborative,
  normal,
  sponsored,
  unsponsored,
}

extension ClueStatsFilterExtension on ClueStatsFilter {
  String get displayName {
    switch (this) {
      case ClueStatsFilter.all:
        return 'Todas';
      case ClueStatsFilter.collaborative:
        return 'Colaborativas';
      case ClueStatsFilter.normal:
        return 'Normales';
      case ClueStatsFilter.sponsored:
        return 'Patrocinadas';
      case ClueStatsFilter.unsponsored:
        return 'Sin patrocinio';
    }
  }

  List<ClueStatsDetail> filterClues(List<ClueStatsDetail> clues) {
    switch (this) {
      case ClueStatsFilter.all:
        return clues;
      case ClueStatsFilter.collaborative:
        return clues.where((clue) => clue.isCollaborative).toList();
      case ClueStatsFilter.normal:
        return clues.where((clue) => !clue.isCollaborative).toList();
      case ClueStatsFilter.sponsored:
        return clues.where((clue) => clue.hasSponsor).toList();
      case ClueStatsFilter.unsponsored:
        return clues.where((clue) => !clue.hasSponsor).toList();
    }
  }
}