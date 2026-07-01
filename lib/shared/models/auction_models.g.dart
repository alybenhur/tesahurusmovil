// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auction_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAuctionDto _$CreateAuctionDtoFromJson(Map<String, dynamic> json) =>
    CreateAuctionDto(
      gameId: json['gameId'] as String,
      startingAmount: (json['startingAmount'] as num).toDouble(),
      incrementValue: (json['incrementValue'] as num).toDouble(),
      closingDate: json['closingDate'] as String,
    );

Map<String, dynamic> _$CreateAuctionDtoToJson(CreateAuctionDto instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
      'closingDate': instance.closingDate,
    };

BiddableClue _$BiddableClueFromJson(Map<String, dynamic> json) => BiddableClue(
      clueId: json['clueId'] as String,
      clueTitle: json['clueTitle'] as String,
      currentBid: (json['currentBid'] as num).toDouble(),
      isWon: json['isWon'] as bool,
    );

Map<String, dynamic> _$BiddableClueToJson(BiddableClue instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'clueTitle': instance.clueTitle,
      'currentBid': instance.currentBid,
      'isWon': instance.isWon,
    };

AuctionResponse _$AuctionResponseFromJson(Map<String, dynamic> json) =>
    AuctionResponse(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      gameName: json['gameName'] as String,
      startingAmount: (json['startingAmount'] as num).toDouble(),
      incrementValue: (json['incrementValue'] as num).toDouble(),
      status: $enumDecode(_$AuctionStatusEnumMap, json['status']),
      biddableClues: (json['biddableClues'] as List<dynamic>)
          .map((e) => BiddableClue.fromJson(e as Map<String, dynamic>))
          .toList(),
      closingDate: DateTime.parse(json['closingDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$AuctionResponseToJson(AuctionResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'gameId': instance.gameId,
      'gameName': instance.gameName,
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
      'status': _$AuctionStatusEnumMap[instance.status]!,
      'biddableClues': instance.biddableClues,
      'closingDate': instance.closingDate.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$AuctionStatusEnumMap = {
  AuctionStatus.active: 'active',
  AuctionStatus.closed: 'closed',
  AuctionStatus.cancelled: 'cancelled',
};

AuctionError _$AuctionErrorFromJson(Map<String, dynamic> json) => AuctionError(
      message: json['message'] as String,
      error: json['error'] as String,
      statusCode: (json['statusCode'] as num).toInt(),
    );

Map<String, dynamic> _$AuctionErrorToJson(AuctionError instance) =>
    <String, dynamic>{
      'message': instance.message,
      'error': instance.error,
      'statusCode': instance.statusCode,
    };

AuctionResultInfo _$AuctionResultInfoFromJson(Map<String, dynamic> json) =>
    AuctionResultInfo(
      gameId: json['gameId'] as String,
      status: json['status'] as String,
      closingDate: json['closingDate'] == null
          ? null
          : DateTime.parse(json['closingDate'] as String),
      startingAmount: (json['startingAmount'] as num).toDouble(),
      incrementValue: (json['incrementValue'] as num).toDouble(),
      totalClues: (json['totalClues'] as num).toInt(),
      wonClues: (json['wonClues'] as num).toInt(),
    );

Map<String, dynamic> _$AuctionResultInfoToJson(AuctionResultInfo instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'status': instance.status,
      'closingDate': instance.closingDate?.toIso8601String(),
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
      'totalClues': instance.totalClues,
      'wonClues': instance.wonClues,
    };

BidderInfo _$BidderInfoFromJson(Map<String, dynamic> json) => BidderInfo(
      sponsorId: json['sponsorId'] as String,
      nombreEmpresa: json['nombreEmpresa'] as String,
      representanteLegal: json['representanteLegal'] as String,
      celular: json['celular'] as String,
      correo: json['correo'] as String,
      nit: json['nit'] as String,
    );

Map<String, dynamic> _$BidderInfoToJson(BidderInfo instance) =>
    <String, dynamic>{
      'sponsorId': instance.sponsorId,
      'nombreEmpresa': instance.nombreEmpresa,
      'representanteLegal': instance.representanteLegal,
      'celular': instance.celular,
      'correo': instance.correo,
      'nit': instance.nit,
    };

BiddingResultInfo _$BiddingResultInfoFromJson(Map<String, dynamic> json) =>
    BiddingResultInfo(
      isWon: json['isWon'] as bool,
      currentBid: (json['currentBid'] as num).toDouble(),
      currentBidder: json['currentBidder'] == null
          ? null
          : BidderInfo.fromJson(json['currentBidder'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BiddingResultInfoToJson(BiddingResultInfo instance) =>
    <String, dynamic>{
      'isWon': instance.isWon,
      'currentBid': instance.currentBid,
      'currentBidder': instance.currentBidder,
    };

ClueResultInfo _$ClueResultInfoFromJson(Map<String, dynamic> json) =>
    ClueResultInfo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
    );

Map<String, dynamic> _$ClueResultInfoToJson(ClueResultInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'type': instance.type,
    };

AuctionClueResult _$AuctionClueResultFromJson(Map<String, dynamic> json) =>
    AuctionClueResult(
      clue: ClueResultInfo.fromJson(json['clue'] as Map<String, dynamic>),
      bidding:
          BiddingResultInfo.fromJson(json['bidding'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AuctionClueResultToJson(AuctionClueResult instance) =>
    <String, dynamic>{
      'clue': instance.clue,
      'bidding': instance.bidding,
    };

GameAuctionResults _$GameAuctionResultsFromJson(Map<String, dynamic> json) =>
    GameAuctionResults(
      auction: json['auction'] == null
          ? null
          : AuctionResultInfo.fromJson(json['auction'] as Map<String, dynamic>),
      results: (json['results'] as List<dynamic>)
          .map((e) => AuctionClueResult.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GameAuctionResultsToJson(GameAuctionResults instance) =>
    <String, dynamic>{
      'auction': instance.auction,
      'results': instance.results,
    };
