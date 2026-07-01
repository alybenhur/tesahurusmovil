// lib/shared/models/sponsor_history_models.dart
class SponsorGameHistory {
  final String userId;
  final String sponsorId;
  final SponsorHistoryInfo sponsorInfo;
  final int totalGames;
  final int totalSponsorshipAmount;
  final int totalUnlocks;
  final List<GameParticipation> gameParticipations;
  final Map<String, SponsorshipTypeStats> statisticsByType;
  final AcquisitionStats acquisitionStats;
  final DateTime generatedAt;

  const SponsorGameHistory({
    required this.userId,
    required this.sponsorId,
    required this.sponsorInfo,
    required this.totalGames,
    required this.totalSponsorshipAmount,
    required this.totalUnlocks,
    required this.gameParticipations,
    required this.statisticsByType,
    required this.acquisitionStats,
    required this.generatedAt,
  });

  factory SponsorGameHistory.fromJson(Map<String, dynamic> json) {
    return SponsorGameHistory(
      userId: json['userId'] ?? '',
      sponsorId: json['sponsorId'] ?? '',
      sponsorInfo: SponsorHistoryInfo.fromJson(json['sponsorInfo'] ?? {}),
      totalGames: json['totalGames'] ?? 0,
      totalSponsorshipAmount: json['totalSponsorshipAmount'] ?? 0,
      totalUnlocks: json['totalUnlocks'] ?? 0,
      gameParticipations: (json['gameParticipations'] as List<dynamic>?)
          ?.map((item) => GameParticipation.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      statisticsByType: _parseStatisticsByType(json['statisticsByType'] ?? {}),
      acquisitionStats: AcquisitionStats.fromJson(json['acquisitionStats'] ?? {}),
      generatedAt: DateTime.tryParse(json['generatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  static Map<String, SponsorshipTypeStats> _parseStatisticsByType(Map<String, dynamic> json) {
    final Map<String, SponsorshipTypeStats> result = {};
    json.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        result[key] = SponsorshipTypeStats.fromJson(value);
      }
    });
    return result;
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'sponsorId': sponsorId,
      'sponsorInfo': sponsorInfo.toJson(),
      'totalGames': totalGames,
      'totalSponsorshipAmount': totalSponsorshipAmount,
      'totalUnlocks': totalUnlocks,
      'gameParticipations': gameParticipations.map((item) => item.toJson()).toList(),
      'statisticsByType': statisticsByType.map((key, value) => MapEntry(key, value.toJson())),
      'acquisitionStats': acquisitionStats.toJson(),
      'generatedAt': generatedAt.toIso8601String(),
    };
  }

  // Getters útiles
  String get formattedTotalAmount => _formatCurrency(totalSponsorshipAmount);

  List<GameParticipation> get activeParticipations =>
      gameParticipations.where((p) => p.isActive).toList();

  List<GameParticipation> get inactiveParticipations =>
      gameParticipations.where((p) => !p.isActive).toList();

  List<GameParticipation> get collaborativeParticipations =>
      gameParticipations.where((p) => p.isCollaborative).toList();

  List<GameParticipation> get mainSponsorships =>
      gameParticipations.where((p) => p.sponsorshipType == 'main').toList();

  double get averageSponsorshipAmount =>
      totalGames > 0 ? totalSponsorshipAmount / totalGames : 0.0;

  bool get hasParticipations => gameParticipations.isNotEmpty;

  // Getters para métodos de adquisición
  List<GameParticipation> get directAssignmentParticipations =>
      gameParticipations.where((p) => p.hasDirectAssignment).toList();

  List<GameParticipation> get auctionWinParticipations =>
      gameParticipations.where((p) => p.hasAuctionWin).toList();

  List<GameParticipation> get hybridParticipations =>
      gameParticipations.where((p) => p.isHybridAcquisition).toList();

  // Filtrar por estado del juego
  List<GameParticipation> getParticipationsByGameStatus(String status) =>
      gameParticipations.where((p) => p.gameStatus == status).toList();

  // Filtrar por tipo de patrocinio
  List<GameParticipation> getParticipationsBySponsorshipType(String type) =>
      gameParticipations.where((p) => p.sponsorshipType == type).toList();

  // Filtrar por método de adquisición
  List<GameParticipation> getParticipationsByAcquisitionMethod(String method) {
    switch (method.toLowerCase()) {
      case 'direct':
      case 'direct_assignment':
        return directAssignmentParticipations;
      case 'auction':
      case 'auction_won':
        return auctionWinParticipations;
      case 'hybrid':
        return hybridParticipations;
      default:
        return gameParticipations;
    }
  }

  // Agrupar por mes/año
  Map<String, List<GameParticipation>> getParticipationsGroupedByMonth() {
    final Map<String, List<GameParticipation>> grouped = {};
    for (final participation in gameParticipations) {
      final monthKey = '${participation.gameCreatedAt.year}-${participation.gameCreatedAt.month.toString().padLeft(2, '0')}';
      grouped[monthKey] = (grouped[monthKey] ?? [])..add(participation);
    }
    return grouped;
  }

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

class SponsorHistoryInfo {
  final String nit;
  final String nombreEmpresa;
  final String representanteLegal;
  final String? logo;

  const SponsorHistoryInfo({
    required this.nit,
    required this.nombreEmpresa,
    required this.representanteLegal,
    this.logo,
  });

  factory SponsorHistoryInfo.fromJson(Map<String, dynamic> json) {
    return SponsorHistoryInfo(
      nit: json['nit'] ?? '',
      nombreEmpresa: json['nombreEmpresa'] ?? '',
      representanteLegal: json['representanteLegal'] ?? '',
      logo: json['logo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nit': nit,
      'nombreEmpresa': nombreEmpresa,
      'representanteLegal': representanteLegal,
      'logo': logo,
    };
  }

  String get displayName => nombreEmpresa.isNotEmpty ? nombreEmpresa : 'Empresa';
  bool get hasLogo => logo != null && logo!.isNotEmpty;
}

class GameParticipation {
  final String gameId;
  final String gameName;
  final DateTime gameCreatedAt;
  final String gameStatus;
  final String clueId;
  final String clueTitle;
  final String clueType;
  final int clueOrder;
  final bool isCollaborative;
  final String sponsorshipType;
  final int totalSponsorshipAmount;
  final String? sponsorshipDescription;
  final int totalUnlocks;
  final bool isActive;
  final List<String> acquisitionMethods;
  final DirectAssignment? directAssignment;
  final AuctionWin? auctionWin;

  const GameParticipation({
    required this.gameId,
    required this.gameName,
    required this.gameCreatedAt,
    required this.gameStatus,
    required this.clueId,
    required this.clueTitle,
    required this.clueType,
    required this.clueOrder,
    required this.isCollaborative,
    required this.sponsorshipType,
    required this.totalSponsorshipAmount,
    this.sponsorshipDescription,
    required this.totalUnlocks,
    required this.isActive,
    required this.acquisitionMethods,
    this.directAssignment,
    this.auctionWin,
  });

  factory GameParticipation.fromJson(Map<String, dynamic> json) {
    return GameParticipation(
      gameId: json['gameId'] ?? '',
      gameName: json['gameName'] ?? '',
      gameCreatedAt: DateTime.tryParse(json['gameCreatedAt'] ?? '') ?? DateTime.now(),
      gameStatus: json['gameStatus'] ?? '',
      clueId: json['clueId'] ?? '',
      clueTitle: json['clueTitle'] ?? '',
      clueType: json['clueType'] ?? '',
      clueOrder: json['clueOrder'] ?? 0,
      isCollaborative: json['isCollaborative'] ?? false,
      sponsorshipType: json['sponsorshipType'] ?? '',
      totalSponsorshipAmount: json['totalSponsorshipAmount'] ?? 0,
      sponsorshipDescription: json['sponsorshipDescription'],
      totalUnlocks: json['totalUnlocks'] ?? 0,
      isActive: json['isActive'] ?? false,
      acquisitionMethods: (json['acquisitionMethods'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      directAssignment: json['directAssignment'] != null
          ? DirectAssignment.fromJson(json['directAssignment'])
          : null,
      auctionWin: json['auctionWin'] != null
          ? AuctionWin.fromJson(json['auctionWin'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gameId': gameId,
      'gameName': gameName,
      'gameCreatedAt': gameCreatedAt.toIso8601String(),
      'gameStatus': gameStatus,
      'clueId': clueId,
      'clueTitle': clueTitle,
      'clueType': clueType,
      'clueOrder': clueOrder,
      'isCollaborative': isCollaborative,
      'sponsorshipType': sponsorshipType,
      'totalSponsorshipAmount': totalSponsorshipAmount,
      'sponsorshipDescription': sponsorshipDescription,
      'totalUnlocks': totalUnlocks,
      'isActive': isActive,
      'acquisitionMethods': acquisitionMethods,
      'directAssignment': directAssignment?.toJson(),
      'auctionWin': auctionWin?.toJson(),
    };
  }

  // Getters útiles
  String get formattedAmount => _formatCurrency(totalSponsorshipAmount);
  String get formattedDate => _formatDate(gameCreatedAt);
  String get gameStatusDisplay => _getGameStatusDisplay(gameStatus);
  String get sponsorshipTypeDisplay => _getSponsorshipTypeDisplay(sponsorshipType);
  String get clueTypeDisplay => isCollaborative ? '$clueType (Colaborativa)' : clueType;

  // Estados del juego
  bool get isGameActive => gameStatus == 'active' || gameStatus == 'in_progress';
  bool get isGameWaiting => gameStatus == 'waiting';
  bool get isGameCompleted => gameStatus == 'completed' || gameStatus == 'finished';

  // Métodos de adquisición
  bool get hasDirectAssignment => directAssignment != null;
  bool get hasAuctionWin => auctionWin != null;
  bool get isHybridAcquisition => hasDirectAssignment && hasAuctionWin;
  bool get isDirectOnly => hasDirectAssignment && !hasAuctionWin;
  bool get isAuctionOnly => !hasDirectAssignment && hasAuctionWin;

  String get acquisitionMethodsDisplay {
    if (isHybridAcquisition) return 'Directo + Subasta';
    if (isDirectOnly) return 'Asignación Directa';
    if (isAuctionOnly) return 'Subasta Ganada';
    return 'No especificado';
  }

  // ROI calculado sobre el total
  double get roi => totalSponsorshipAmount > 0 ? (totalUnlocks / totalSponsorshipAmount) * 100 : 0.0;
  String get formattedRoi => '${roi.toStringAsFixed(2)}%';

  // ROI específico por método
  double get directAssignmentRoi {
    if (directAssignment == null || directAssignment!.amount == 0) return 0.0;
    return (directAssignment!.totalUnlocks / directAssignment!.amount) * 100;
  }

  double get auctionWinRoi {
    if (auctionWin == null || auctionWin!.amount == 0) return 0.0;
    // Usar los unlocks totales si no están separados por método
    final auctionUnlocks = totalUnlocks - (directAssignment?.totalUnlocks ?? 0);
    return (auctionUnlocks / auctionWin!.amount) * 100;
  }

  // Eficiencia del patrocinio
  String get efficiencyStatus {
    if (totalUnlocks == 0) return 'Sin desbloqueos';
    if (roi >= 0.1) return 'Alta eficiencia';
    if (roi >= 0.05) return 'Eficiencia media';
    return 'Baja eficiencia';
  }

  // Información detallada de montos
  String get detailedAmountInfo {
    if (sponsorshipDescription != null) {
      return sponsorshipDescription!;
    }

    final parts = <String>[];
    if (hasDirectAssignment) {
      parts.add('Directo: ${_formatCurrency(directAssignment!.amount)}');
    }
    if (hasAuctionWin) {
      parts.add('Subasta: ${_formatCurrency(auctionWin!.amount)}');
    }

    return parts.join(', ');
  }

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  static String _formatDate(DateTime date) {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _getGameStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'in_progress':
        return 'Activo';
      case 'waiting':
        return 'En espera';
      case 'completed':
      case 'finished':
        return 'Completado';
      case 'paused':
        return 'Pausado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  static String _getSponsorshipTypeDisplay(String type) {
    switch (type.toLowerCase()) {
      case 'main':
        return 'Principal';
      case 'secondary':
        return 'Secundario';
      case 'media':
        return 'Multimedia';
      case 'prize':
        return 'Premio';
      default:
        return type;
    }
  }
}

class DirectAssignment {
  final int amount;
  final String sponsorshipType;
  final int totalUnlocks;
  final bool isActive;

  const DirectAssignment({
    required this.amount,
    required this.sponsorshipType,
    required this.totalUnlocks,
    required this.isActive,
  });

  factory DirectAssignment.fromJson(Map<String, dynamic> json) {
    return DirectAssignment(
      amount: json['amount'] ?? 0,
      sponsorshipType: json['sponsorshipType'] ?? '',
      totalUnlocks: json['totalUnlocks'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'sponsorshipType': sponsorshipType,
      'totalUnlocks': totalUnlocks,
      'isActive': isActive,
    };
  }

  String get formattedAmount => _formatCurrency(amount);
  String get sponsorshipTypeDisplay => _getSponsorshipTypeDisplay(sponsorshipType);
  double get roi => amount > 0 ? (totalUnlocks / amount) * 100 : 0.0;
  String get formattedRoi => '${roi.toStringAsFixed(2)}%';

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  static String _getSponsorshipTypeDisplay(String type) {
    switch (type.toLowerCase()) {
      case 'main':
        return 'Principal';
      case 'secondary':
        return 'Secundario';
      case 'media':
        return 'Multimedia';
      case 'prize':
        return 'Premio';
      default:
        return type;
    }
  }
}

class AuctionWin {
  final int amount;
  final String auctionId;
  final DateTime auctionClosingDate;
  final String auctionStatus;

  const AuctionWin({
    required this.amount,
    required this.auctionId,
    required this.auctionClosingDate,
    required this.auctionStatus,
  });

  factory AuctionWin.fromJson(Map<String, dynamic> json) {
    return AuctionWin(
      amount: json['amount'] ?? 0,
      auctionId: json['auctionId'] ?? '',
      auctionClosingDate: DateTime.tryParse(json['auctionClosingDate'] ?? '') ?? DateTime.now(),
      auctionStatus: json['auctionStatus'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'auctionId': auctionId,
      'auctionClosingDate': auctionClosingDate.toIso8601String(),
      'auctionStatus': auctionStatus,
    };
  }

  String get formattedAmount => _formatCurrency(amount);
  String get formattedClosingDate => _formatDate(auctionClosingDate);
  String get auctionStatusDisplay => _getAuctionStatusDisplay(auctionStatus);

  bool get isAuctionFinished => auctionStatus.toLowerCase() == 'finished';
  bool get isAuctionActive => auctionStatus.toLowerCase() == 'active';
  bool get isAuctionClosed => auctionStatus.toLowerCase() == 'closed';

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  static String _formatDate(DateTime date) {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _getAuctionStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'finished':
        return 'Finalizada';
      case 'active':
        return 'Activa';
      case 'closed':
        return 'Cerrada';
      case 'cancelled':
        return 'Cancelada';
      default:
        return status;
    }
  }
}

class AcquisitionStats {
  final AcquisitionMethodStats directAssignments;
  final AcquisitionMethodStats auctionWins;

  const AcquisitionStats({
    required this.directAssignments,
    required this.auctionWins,
  });

  factory AcquisitionStats.fromJson(Map<String, dynamic> json) {
    return AcquisitionStats(
      directAssignments: AcquisitionMethodStats.fromJson(json['directAssignments'] ?? {}),
      auctionWins: AcquisitionMethodStats.fromJson(json['auctionWins'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'directAssignments': directAssignments.toJson(),
      'auctionWins': auctionWins.toJson(),
    };
  }

  // Getters útiles
  int get totalCount => directAssignments.count + auctionWins.count;
  int get totalAmount => directAssignments.totalAmount + auctionWins.totalAmount;
  String get formattedTotalAmount => _formatCurrency(totalAmount);

  double get directAssignmentPercentage =>
      totalCount > 0 ? (directAssignments.count / totalCount) * 100 : 0.0;

  double get auctionWinPercentage =>
      totalCount > 0 ? (auctionWins.count / totalCount) * 100 : 0.0;

  double get directAmountPercentage =>
      totalAmount > 0 ? (directAssignments.totalAmount / totalAmount) * 100 : 0.0;

  double get auctionAmountPercentage =>
      totalAmount > 0 ? (auctionWins.totalAmount / totalAmount) * 100 : 0.0;

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

class AcquisitionMethodStats {
  final int count;
  final int totalAmount;

  const AcquisitionMethodStats({
    required this.count,
    required this.totalAmount,
  });

  factory AcquisitionMethodStats.fromJson(Map<String, dynamic> json) {
    return AcquisitionMethodStats(
      count: json['count'] ?? 0,
      totalAmount: json['totalAmount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'totalAmount': totalAmount,
    };
  }

  String get formattedTotalAmount => _formatCurrency(totalAmount);
  double get averageAmount => count > 0 ? totalAmount / count : 0.0;
  String get formattedAverageAmount => _formatCurrency(averageAmount.round());

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

class SponsorshipTypeStats {
  final int count;
  final int totalAmount;

  const SponsorshipTypeStats({
    required this.count,
    required this.totalAmount,
  });

  factory SponsorshipTypeStats.fromJson(Map<String, dynamic> json) {
    return SponsorshipTypeStats(
      count: json['count'] ?? 0,
      totalAmount: json['totalAmount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'totalAmount': totalAmount,
    };
  }

  String get formattedTotalAmount => _formatCurrency(totalAmount);
  double get averageAmount => count > 0 ? totalAmount / count : 0.0;
  String get formattedAverageAmount => _formatCurrency(averageAmount.round());

  static String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }
}

// Enums para filtros
enum SponsorshipHistoryFilter {
  all,
  active,
  inactive,
  collaborative,
  main,
  secondary,
  media,
  prize,
  directOnly,
  auctionOnly,
  hybrid,
}

enum GameStatusFilter {
  all,
  active,
  waiting,
  completed,
  paused,
  cancelled,
}

enum SponsorshipHistorySort {
  dateDesc,
  dateAsc,
  amountDesc,
  amountAsc,
  gameNameAsc,
  gameNameDesc,
  unlocksDesc,
  unlocksAsc,
  acquisitionMethodAsc,
  acquisitionMethodDesc,
}

enum AcquisitionMethodFilter {
  all,
  directAssignment,
  auctionWin,
  hybrid,
}