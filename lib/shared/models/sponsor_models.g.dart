// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sponsor_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sponsor _$SponsorFromJson(Map<String, dynamic> json) => Sponsor(
      id: json['_id'] as String?,
      nit: json['nit'] as String,
      nombreEmpresa: json['nombreEmpresa'] as String,
      representanteLegal: json['representanteLegal'] as String,
      celular: json['celular'] as String,
      correo: json['correo'] as String,
      logo: json['logo'] as String,
      createdAt: Sponsor._dateTimeFromJson(json['createdAt'] as String?),
      updatedAt: Sponsor._dateTimeFromJson(json['updatedAt'] as String?),
    );

Map<String, dynamic> _$SponsorToJson(Sponsor instance) => <String, dynamic>{
      '_id': instance.id,
      'nit': instance.nit,
      'nombreEmpresa': instance.nombreEmpresa,
      'representanteLegal': instance.representanteLegal,
      'celular': instance.celular,
      'correo': instance.correo,
      'logo': instance.logo,
      'createdAt': Sponsor._dateTimeToJson(instance.createdAt),
      'updatedAt': Sponsor._dateTimeToJson(instance.updatedAt),
    };

CreateSponsorRequest _$CreateSponsorRequestFromJson(
        Map<String, dynamic> json) =>
    CreateSponsorRequest(
      nit: json['nit'] as String,
      nombreEmpresa: json['nombreEmpresa'] as String,
      representanteLegal: json['representanteLegal'] as String,
      celular: json['celular'] as String,
      correo: json['correo'] as String,
      logo: json['logo'] as String,
    );

Map<String, dynamic> _$CreateSponsorRequestToJson(
        CreateSponsorRequest instance) =>
    <String, dynamic>{
      'nit': instance.nit,
      'nombreEmpresa': instance.nombreEmpresa,
      'representanteLegal': instance.representanteLegal,
      'celular': instance.celular,
      'correo': instance.correo,
      'logo': instance.logo,
    };

UpdateSponsorRequest _$UpdateSponsorRequestFromJson(
        Map<String, dynamic> json) =>
    UpdateSponsorRequest(
      nit: json['nit'] as String?,
      nombreEmpresa: json['nombreEmpresa'] as String?,
      representanteLegal: json['representanteLegal'] as String?,
      celular: json['celular'] as String?,
      correo: json['correo'] as String?,
      logo: json['logo'] as String?,
    );

Map<String, dynamic> _$UpdateSponsorRequestToJson(
        UpdateSponsorRequest instance) =>
    <String, dynamic>{
      'nit': instance.nit,
      'nombreEmpresa': instance.nombreEmpresa,
      'representanteLegal': instance.representanteLegal,
      'celular': instance.celular,
      'correo': instance.correo,
      'logo': instance.logo,
    };

SponsorOperationResult _$SponsorOperationResultFromJson(
        Map<String, dynamic> json) =>
    SponsorOperationResult(
      success: json['success'] as bool,
      message: json['message'] as String?,
      sponsor: json['sponsor'] == null
          ? null
          : Sponsor.fromJson(json['sponsor'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SponsorOperationResultToJson(
        SponsorOperationResult instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'sponsor': instance.sponsor,
    };

BidInfo _$BidInfoFromJson(Map<String, dynamic> json) => BidInfo(
      hasBid: json['hasBid'] as bool,
      currentBid: (json['currentBid'] as num).toInt(),
      currentBidderId: json['currentBidderId'] as String?,
      currentBidderName: json['currentBidderName'] as String?,
      minimumNextBid: (json['minimumNextBid'] as num).toInt(),
      isUserBidding: json['isUserBidding'] as bool,
    );

Map<String, dynamic> _$BidInfoToJson(BidInfo instance) => <String, dynamic>{
      'hasBid': instance.hasBid,
      'currentBid': instance.currentBid,
      'currentBidderId': instance.currentBidderId,
      'currentBidderName': instance.currentBidderName,
      'minimumNextBid': instance.minimumNextBid,
      'isUserBidding': instance.isUserBidding,
    };

CollaborativeClueDetail _$CollaborativeClueDetailFromJson(
        Map<String, dynamic> json) =>
    CollaborativeClueDetail(
      id: json['_id'] as String,
      title: json['title'] as String,
      requiredPlayers: (json['requiredPlayers'] as num).toInt(),
      bidInfo: BidInfo.fromJson(json['bidInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CollaborativeClueDetailToJson(
        CollaborativeClueDetail instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'title': instance.title,
      'requiredPlayers': instance.requiredPlayers,
      'bidInfo': instance.bidInfo,
    };

AuctionInfo _$AuctionInfoFromJson(Map<String, dynamic> json) => AuctionInfo(
      closingDate: AuctionInfo._dateTimeFromJson(json['closingDate'] as String),
      startingAmount: (json['startingAmount'] as num).toInt(),
      incrementValue: (json['incrementValue'] as num).toInt(),
    );

Map<String, dynamic> _$AuctionInfoToJson(AuctionInfo instance) =>
    <String, dynamic>{
      'closingDate': AuctionInfo._dateTimeToJson(instance.closingDate),
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
    };

AvailableGame _$AvailableGameFromJson(Map<String, dynamic> json) =>
    AvailableGame(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      maxPlayers: (json['maxPlayers'] as num).toInt(),
      collaborativeClues: (json['collaborativeClues'] as num).toInt(),
      hasActiveAuction: json['hasActiveAuction'] as bool,
      createdAt: AvailableGame._dateTimeFromJson(json['createdAt'] as String),
      auctionInfo: json['auctionInfo'] == null
          ? null
          : AuctionInfo.fromJson(json['auctionInfo'] as Map<String, dynamic>),
      collaborativeCluesDetails:
          (json['collaborativeCluesDetails'] as List<dynamic>)
              .map((e) =>
                  CollaborativeClueDetail.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$AvailableGameToJson(AvailableGame instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'maxPlayers': instance.maxPlayers,
      'collaborativeClues': instance.collaborativeClues,
      'hasActiveAuction': instance.hasActiveAuction,
      'createdAt': AvailableGame._dateTimeToJson(instance.createdAt),
      'auctionInfo': instance.auctionInfo,
      'collaborativeCluesDetails': instance.collaborativeCluesDetails,
    };

SponsorInfo _$SponsorInfoFromJson(Map<String, dynamic> json) => SponsorInfo(
      id: json['id'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$SponsorInfoToJson(SponsorInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };

AvailableGamesResponse _$AvailableGamesResponseFromJson(
        Map<String, dynamic> json) =>
    AvailableGamesResponse(
      availableGames: (json['availableGames'] as List<dynamic>)
          .map((e) => AvailableGame.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAvailable: (json['totalAvailable'] as num).toInt(),
      sponsorInfo:
          SponsorInfo.fromJson(json['sponsorInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AvailableGamesResponseToJson(
        AvailableGamesResponse instance) =>
    <String, dynamic>{
      'availableGames': instance.availableGames,
      'totalAvailable': instance.totalAvailable,
      'sponsorInfo': instance.sponsorInfo,
    };

PlaceBidRequest _$PlaceBidRequestFromJson(Map<String, dynamic> json) =>
    PlaceBidRequest(
      clueId: json['clueId'] as String,
      sponsorId: json['sponsorId'] as String,
      amount: (json['amount'] as num).toInt(),
    );

Map<String, dynamic> _$PlaceBidRequestToJson(PlaceBidRequest instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'sponsorId': instance.sponsorId,
      'amount': instance.amount,
    };

BiddableClue _$BiddableClueFromJson(Map<String, dynamic> json) => BiddableClue(
      clueId: json['clueId'] as String,
      clueTitle: json['clueTitle'] as String,
      currentBid: (json['currentBid'] as num).toInt(),
      currentBidderId: json['currentBidderId'] as String?,
      currentBidderName: json['currentBidderName'] as String?,
      isWon: json['isWon'] as bool,
    );

Map<String, dynamic> _$BiddableClueToJson(BiddableClue instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'clueTitle': instance.clueTitle,
      'currentBid': instance.currentBid,
      'currentBidderId': instance.currentBidderId,
      'currentBidderName': instance.currentBidderName,
      'isWon': instance.isWon,
    };

PlaceBidResponse _$PlaceBidResponseFromJson(Map<String, dynamic> json) =>
    PlaceBidResponse(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      gameName: json['gameName'] as String,
      startingAmount: (json['startingAmount'] as num).toInt(),
      incrementValue: (json['incrementValue'] as num).toInt(),
      status: json['status'] as String,
      biddableClues: (json['biddableClues'] as List<dynamic>)
          .map((e) => BiddableClue.fromJson(e as Map<String, dynamic>))
          .toList(),
      closingDate:
          PlaceBidResponse._dateTimeFromJson(json['closingDate'] as String),
      createdAt:
          PlaceBidResponse._dateTimeFromJson(json['createdAt'] as String),
      updatedAt:
          PlaceBidResponse._dateTimeFromJson(json['updatedAt'] as String),
    );

Map<String, dynamic> _$PlaceBidResponseToJson(PlaceBidResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'gameId': instance.gameId,
      'gameName': instance.gameName,
      'startingAmount': instance.startingAmount,
      'incrementValue': instance.incrementValue,
      'status': instance.status,
      'biddableClues': instance.biddableClues,
      'closingDate': PlaceBidResponse._dateTimeToJson(instance.closingDate),
      'createdAt': PlaceBidResponse._dateTimeToJson(instance.createdAt),
      'updatedAt': PlaceBidResponse._dateTimeToJson(instance.updatedAt),
    };

ClueInfo _$ClueInfoFromJson(Map<String, dynamic> json) => ClueInfo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
    );

Map<String, dynamic> _$ClueInfoToJson(ClueInfo instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
    };

SponsorBid _$SponsorBidFromJson(Map<String, dynamic> json) => SponsorBid(
      amount: (json['amount'] as num).toInt(),
      timestamp: SponsorBid._dateTimeFromJson(json['timestamp'] as String),
      isWinning: json['isWinning'] as bool,
    );

Map<String, dynamic> _$SponsorBidToJson(SponsorBid instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'timestamp': SponsorBid._dateTimeToJson(instance.timestamp),
      'isWinning': instance.isWinning,
    };

AuctionStatus _$AuctionStatusFromJson(Map<String, dynamic> json) =>
    AuctionStatus(
      currentHighestBid: (json['currentHighestBid'] as num).toInt(),
      currentWinnerId: json['currentWinnerId'] as String,
      currentWinnerName: json['currentWinnerName'] as String,
      nextMinimumBid: (json['nextMinimumBid'] as num).toInt(),
      closingDate:
          AuctionStatus._dateTimeFromJson(json['closingDate'] as String),
      incrementValue: (json['incrementValue'] as num).toInt(),
    );

Map<String, dynamic> _$AuctionStatusToJson(AuctionStatus instance) =>
    <String, dynamic>{
      'currentHighestBid': instance.currentHighestBid,
      'currentWinnerId': instance.currentWinnerId,
      'currentWinnerName': instance.currentWinnerName,
      'nextMinimumBid': instance.nextMinimumBid,
      'closingDate': AuctionStatus._dateTimeToJson(instance.closingDate),
      'incrementValue': instance.incrementValue,
    };

ActiveBid _$ActiveBidFromJson(Map<String, dynamic> json) => ActiveBid(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      createdAt: ActiveBid._dateTimeFromJson(json['createdAt'] as String),
      clueInfo: ClueInfo.fromJson(json['clueInfo'] as Map<String, dynamic>),
      sponsorBid:
          SponsorBid.fromJson(json['sponsorBid'] as Map<String, dynamic>),
      auctionStatus:
          AuctionStatus.fromJson(json['auctionStatus'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ActiveBidToJson(ActiveBid instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'createdAt': ActiveBid._dateTimeToJson(instance.createdAt),
      'clueInfo': instance.clueInfo,
      'sponsorBid': instance.sponsorBid,
      'auctionStatus': instance.auctionStatus,
    };

ActiveBidsResponse _$ActiveBidsResponseFromJson(Map<String, dynamic> json) =>
    ActiveBidsResponse(
      activeBids: (json['activeBids'] as List<dynamic>)
          .map((e) => ActiveBid.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalActiveBids: (json['totalActiveBids'] as num).toInt(),
      sponsorInfo:
          SponsorInfo.fromJson(json['sponsorInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ActiveBidsResponseToJson(ActiveBidsResponse instance) =>
    <String, dynamic>{
      'activeBids': instance.activeBids,
      'totalActiveBids': instance.totalActiveBids,
      'sponsorInfo': instance.sponsorInfo,
    };

UpdateBidRequest _$UpdateBidRequestFromJson(Map<String, dynamic> json) =>
    UpdateBidRequest(
      clueId: json['clueId'] as String,
      sponsorId: json['sponsorId'] as String,
      newAmount: (json['newAmount'] as num).toInt(),
    );

Map<String, dynamic> _$UpdateBidRequestToJson(UpdateBidRequest instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'sponsorId': instance.sponsorId,
      'newAmount': instance.newAmount,
    };
