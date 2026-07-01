import 'package:json_annotation/json_annotation.dart';

part 'auction_models.g.dart';

@JsonSerializable()
class CreateAuctionDto {
  final String gameId;
  final double startingAmount;
  final double incrementValue;
  final String closingDate;

  const CreateAuctionDto({
    required this.gameId,
    required this.startingAmount,
    required this.incrementValue,
    required this.closingDate,
  });

  factory CreateAuctionDto.fromJson(Map<String, dynamic> json) => _$CreateAuctionDtoFromJson(json);
  Map<String, dynamic> toJson() => _$CreateAuctionDtoToJson(this);

  List<String> validate() {
    final errors = <String>[];

    if (gameId.trim().isEmpty) {
      errors.add('El ID del juego es requerido');
    }

    if (startingAmount < 0) {
      errors.add('El monto inicial debe ser mayor o igual a 0');
    }

    if (incrementValue < 1) {
      errors.add('El valor de incremento debe ser mayor o igual a 1');
    }

    try {
      final date = DateTime.parse(closingDate);
      if (date.isBefore(DateTime.now())) {
        errors.add('La fecha de cierre debe ser futura');
      }
    } catch (e) {
      errors.add('Formato de fecha invÃ¡lido');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;
}

@JsonSerializable()
class BiddableClue {
  final String clueId;
  final String clueTitle;
  final double currentBid;
  final bool isWon;

  const BiddableClue({
    required this.clueId,
    required this.clueTitle,
    required this.currentBid,
    required this.isWon,
  });

  factory BiddableClue.fromJson(Map<String, dynamic> json) => _$BiddableClueFromJson(json);
  Map<String, dynamic> toJson() => _$BiddableClueToJson(this);
}

enum AuctionStatus {
  @JsonValue('active')
  active,
  @JsonValue('closed')
  closed,
  @JsonValue('cancelled')
  cancelled,
}

@JsonSerializable()
class AuctionResponse {
  final String id;
  final String gameId;
  final String gameName;
  final double startingAmount;
  final double incrementValue;
  final AuctionStatus status;
  final List<BiddableClue> biddableClues;
  final DateTime closingDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AuctionResponse({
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

  factory AuctionResponse.fromJson(Map<String, dynamic> json) => _$AuctionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionResponseToJson(this);

  String get statusText {
    switch (status) {
      case AuctionStatus.active:
        return 'Activa';
      case AuctionStatus.closed:
        return 'Cerrada';
      case AuctionStatus.cancelled:
        return 'Cancelada';
    }
  }

  bool get isActive => status == AuctionStatus.active;
  bool get isClosed => status == AuctionStatus.closed;
  bool get isCancelled => status == AuctionStatus.cancelled;
}

@JsonSerializable()
class AuctionError {
  final String message;
  final String error;
  final int statusCode;

  const AuctionError({
    required this.message,
    required this.error,
    required this.statusCode,
  });

  factory AuctionError.fromJson(Map<String, dynamic> json) => _$AuctionErrorFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionErrorToJson(this);
}

@JsonSerializable()
class AuctionResultInfo {
  final String gameId;
  final String status; // "finished", "active", "pending"
  final DateTime? closingDate;
  final double startingAmount;
  final double incrementValue;
  final int totalClues;
  final int wonClues;

  const AuctionResultInfo({
    required this.gameId,
    required this.status,
    this.closingDate,
    required this.startingAmount,
    required this.incrementValue,
    required this.totalClues,
    required this.wonClues,
  });

  factory AuctionResultInfo.fromJson(Map<String, dynamic> json) => _$AuctionResultInfoFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionResultInfoToJson(this);

  // Métodos de conveniencia
  String get statusInSpanish {
    switch (status.toLowerCase()) {
      case 'finished':
        return 'Finalizada';
      case 'active':
        return 'Activa';
      case 'pending':
        return 'Pendiente';
      default:
        return 'Desconocido';
    }
  }

  bool get isActive => status.toLowerCase() == 'active';
  bool get isFinished => status.toLowerCase() == 'finished';

  double get winPercentage {
    if (totalClues == 0) return 0.0;
    return (wonClues / totalClues) * 100;
  }
}

@JsonSerializable()
class BidderInfo {
  final String sponsorId;
  final String nombreEmpresa;
  final String representanteLegal;
  final String celular;
  final String correo;
  final String nit;

  const BidderInfo({
    required this.sponsorId,
    required this.nombreEmpresa,
    required this.representanteLegal,
    required this.celular,
    required this.correo,
    required this.nit,
  });

  factory BidderInfo.fromJson(Map<String, dynamic> json) => _$BidderInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BidderInfoToJson(this);
}

@JsonSerializable()
class BiddingResultInfo {
  final bool isWon;
  final double currentBid;
  final BidderInfo? currentBidder;

  const BiddingResultInfo({
    required this.isWon,
    required this.currentBid,
    this.currentBidder,
  });

  factory BiddingResultInfo.fromJson(Map<String, dynamic> json) => _$BiddingResultInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BiddingResultInfoToJson(this);

  // Método para formatear el monto de la puja
  String get formattedBid {
    return '\$${currentBid.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match match) => '${match[1]}.',
    )}';
  }
}

@JsonSerializable()
class ClueResultInfo {
  final String id;
  final String title;
  final String description;
  final String type;

  const ClueResultInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
  });

  factory ClueResultInfo.fromJson(Map<String, dynamic> json) => _$ClueResultInfoFromJson(json);
  Map<String, dynamic> toJson() => _$ClueResultInfoToJson(this);
}

@JsonSerializable()
class AuctionClueResult {
  final ClueResultInfo clue;
  final BiddingResultInfo bidding;

  const AuctionClueResult({
    required this.clue,
    required this.bidding,
  });

  factory AuctionClueResult.fromJson(Map<String, dynamic> json) => _$AuctionClueResultFromJson(json);
  Map<String, dynamic> toJson() => _$AuctionClueResultToJson(this);
}

@JsonSerializable()
class GameAuctionResults {
  final AuctionResultInfo? auction;
  final List<AuctionClueResult> results;

  const GameAuctionResults({
    this.auction,
    required this.results,
  });

  factory GameAuctionResults.fromJson(Map<String, dynamic> json) => _$GameAuctionResultsFromJson(json);
  Map<String, dynamic> toJson() => _$GameAuctionResultsToJson(this);

  // Métodos de conveniencia
  bool get hasAuction => auction != null;
  int get totalClues => results.length;
  int get wonClues => results.where((result) => result.bidding.isWon).length;
  int get lostClues => totalClues - wonClues;

  List<AuctionClueResult> get wonResults =>
      results.where((result) => result.bidding.isWon).toList();

  List<AuctionClueResult> get lostResults =>
      results.where((result) => !result.bidding.isWon).toList();

  double get totalInvestment => results
      .where((result) => result.bidding.isWon)
      .fold(0.0, (sum, result) => sum + result.bidding.currentBid);
}

// Wrapper para manejar tanto respuesta exitosa como error 404
class GameAuctionResponse {
  final GameAuctionResults? data;
  final AuctionError? error;
  final bool hasAuction;

  const GameAuctionResponse({
    this.data,
    this.error,
    required this.hasAuction,
  });

  factory GameAuctionResponse.success(GameAuctionResults data) {
    return GameAuctionResponse(
      data: data,
      hasAuction: true,
    );
  }

  factory GameAuctionResponse.noAuction(AuctionError error) {
    return GameAuctionResponse(
      error: error,
      hasAuction: false,
    );
  }

  bool get isSuccess => data != null && error == null;
}