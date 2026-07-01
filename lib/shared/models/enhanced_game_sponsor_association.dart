// lib/shared/models/enhanced_game_sponsor_association.dart
import '../models/game_sponsor_association_models.dart';
import '../models/sponsor_models.dart';

/// Modelo extendido de GameSponsorAssociation que incluye datos completos del sponsor
class EnhancedGameSponsorAssociation {
  final GameSponsorAssociation association;
  final Sponsor? sponsorData;

  const EnhancedGameSponsorAssociation({
    required this.association,
    this.sponsorData,
  });

  /// Crear desde JSON del backend con sponsor data completa
  factory EnhancedGameSponsorAssociation.fromBackendJson(Map<String, dynamic> json) {
    // Extraer datos del sponsor si están presentes
    Sponsor? sponsorData;
    String sponsorId;

    if (json['sponsorId'] is Map<String, dynamic>) {
      final sponsorJson = json['sponsorId'] as Map<String, dynamic>;

      // Manejar logo nulo
      if (sponsorJson['logo'] == null) {
        sponsorJson['logo'] = '';
      }

      sponsorData = Sponsor.fromJson(sponsorJson);
      sponsorId = sponsorJson['_id'] ?? sponsorJson['id'] ?? '';
    } else {
      sponsorId = json['sponsorId']?.toString() ?? '';
    }

    // Crear copia del JSON con sponsorId como string para el modelo base
    final associationJson = Map<String, dynamic>.from(json);
    associationJson['sponsorId'] = sponsorId;

    final association = GameSponsorAssociation.fromJson(associationJson);

    return EnhancedGameSponsorAssociation(
      association: association,
      sponsorData: sponsorData,
    );
  }

  /// Obtener nombre para mostrar (empresa o ID si no hay datos)
  String get displayName {
    return sponsorData?.nombreEmpresa ?? association.sponsorId;
  }

  /// Obtener representante legal o vacío
  String get representanteLegal {
    return sponsorData?.representanteLegal ?? '';
  }

  /// Obtener NIT o vacío
  String get nit {
    return sponsorData?.nit ?? '';
  }

  /// Obtener logo o vacío
  String get logo {
    return sponsorData?.logo ?? '';
  }

  /// Verificar si tiene logo
  bool get hasLogo {
    return sponsorData?.logo?.isNotEmpty == true;
  }

  /// Obtener iniciales para avatar
  String get initials {
    if (sponsorData != null) {
      final words = sponsorData!.nombreEmpresa.split(' ');
      if (words.length >= 2) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      } else if (words.isNotEmpty) {
        return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
      }
    }
    return 'SP';
  }

  /// Verificar si tiene datos completos del sponsor
  bool get hasSponsorData => sponsorData != null;

  /// Acceso directo a propiedades de la asociación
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
    return 'EnhancedGameSponsorAssociation(association: $association, sponsorData: $sponsorData)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnhancedGameSponsorAssociation &&
        other.association == association &&
        other.sponsorData == sponsorData;
  }

  @override
  int get hashCode => Object.hash(association, sponsorData);
}