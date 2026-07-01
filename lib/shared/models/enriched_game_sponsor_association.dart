// lib/shared/models/enriched_game_sponsor_association.dart
import 'game_sponsor_association_models.dart';
import 'sponsor_models.dart';

/// Clase enriquecida que combina GameSponsorAssociation con datos completos del Sponsor
class EnrichedGameSponsorAssociation {
  final GameSponsorAssociation association;
  final Sponsor? sponsor;

  const EnrichedGameSponsorAssociation({
    required this.association,
    this.sponsor,
  });

  /// Factory para crear desde respuesta del backend que incluye datos del sponsor
  factory EnrichedGameSponsorAssociation.fromBackendResponse(Map<String, dynamic> json) {
    // Extraer datos del sponsor si están presentes
    Sponsor? sponsor;
    String sponsorId;

    if (json['sponsorId'] is Map<String, dynamic>) {
      final sponsorData = json['sponsorId'] as Map<String, dynamic>;

      // Crear sponsor desde los datos anidados
      sponsor = Sponsor.fromJson(sponsorData);
      sponsorId = sponsorData['_id'] ?? sponsorData['id'] ?? '';

      // Modificar el json para que GameSponsorAssociation.fromJson funcione
      json['sponsorId'] = sponsorId;
    } else {
      sponsorId = json['sponsorId'] ?? '';
    }

    // Crear la asociación con el sponsorId limpio
    final association = GameSponsorAssociation.fromJson(json);

    return EnrichedGameSponsorAssociation(
      association: association,
      sponsor: sponsor,
    );
  }

  // Getters de conveniencia que usan datos del sponsor si están disponibles

  /// Nombre del sponsor para mostrar
  String get sponsorDisplayName {
    return sponsor?.nombreEmpresa ?? association.sponsorId;
  }

  /// NIT del sponsor
  String? get sponsorNit {
    return sponsor?.nit;
  }

  /// Logo del sponsor
  String? get sponsorLogo {
    return sponsor?.logo;
  }

  /// Representante legal del sponsor
  String? get sponsorRepresentanteLegal {
    return sponsor?.representanteLegal;
  }

  /// Correo del sponsor
  String? get sponsorCorreo {
    return sponsor?.correo;
  }

  /// Celular del sponsor
  String? get sponsorCelular {
    return sponsor?.celular;
  }

  /// Iniciales del sponsor para avatar
  String get sponsorInitials {
    if (sponsor != null) {
      final words = sponsor!.nombreEmpresa.split(' ');
      if (words.length >= 2) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      } else if (words.isNotEmpty) {
        return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    // Fallback usando sponsorId
    final words = association.sponsorId.split(' ');
    if (words.isNotEmpty) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }

    return 'SP';
  }

  /// Verificar si tiene logo
  bool get hasSponsorLogo {
    return sponsor?.logo != null && sponsor!.logo!.isNotEmpty;
  }

  /// Verificar si tiene datos completos del sponsor
  bool get hasCompleteData {
    return sponsor != null;
  }

  // Delegación de propiedades de la asociación
  String? get id => association.id;
  String get gameId => association.gameId;
  String get sponsorId => association.sponsorId;
  String? get clueId => association.clueId;
  SponsorshipType get sponsorshipType => association.sponsorshipType;
  double? get sponsorshipAmount => association.sponsorshipAmount;
  String? get sponsorshipDescription => association.sponsorshipDescription;
  int get totalUnlocks => association.totalUnlocks;
  List<UnlockRecord> get unlockedFor => association.unlockedFor;
  bool get isActive => association.isActive;
  DateTime? get createdAt => association.createdAt;
  DateTime? get updatedAt => association.updatedAt;
  bool get isGeneralSponsorship => association.isGeneralSponsorship;
  bool get isClueSponsorship => association.isClueSponsorship;
  int get uniqueUnlockCount => association.uniqueUnlockCount;

  @override
  String toString() {
    return 'EnrichedGameSponsorAssociation(association: $association, sponsor: ${sponsor?.nombreEmpresa ?? 'null'})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnrichedGameSponsorAssociation &&
        other.association == association &&
        other.sponsor == sponsor;
  }

  @override
  int get hashCode => Object.hash(association, sponsor);
}