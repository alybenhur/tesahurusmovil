// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_sponsor_association_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnlockRecord _$UnlockRecordFromJson(Map<String, dynamic> json) => UnlockRecord(
      playerId: json['playerId'] as String,
      unlockedAt: UnlockRecord._dateTimeFromJson(json['unlockedAt'] as String),
    );

Map<String, dynamic> _$UnlockRecordToJson(UnlockRecord instance) =>
    <String, dynamic>{
      'playerId': instance.playerId,
      'unlockedAt': UnlockRecord._dateTimeToJson(instance.unlockedAt),
    };

GameSponsorAssociation _$GameSponsorAssociationFromJson(
        Map<String, dynamic> json) =>
    GameSponsorAssociation(
      id: json['_id'] as String?,
      gameId: json['gameId'] as String,
      sponsorId: json['sponsorId'] as String,
      clueId: json['clueId'] as String?,
      sponsorshipType:
          $enumDecode(_$SponsorshipTypeEnumMap, json['sponsorshipType']),
      sponsorshipAmount: (json['sponsorshipAmount'] as num?)?.toDouble(),
      sponsorshipDescription: json['sponsorshipDescription'] as String?,
      totalUnlocks: (json['totalUnlocks'] as num).toInt(),
      unlockedFor: (json['unlockedFor'] as List<dynamic>)
          .map((e) => UnlockRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      isActive: json['isActive'] as bool,
      createdAt: GameSponsorAssociation._dateTimeFromJson(
          json['createdAt'] as String?),
      updatedAt: GameSponsorAssociation._dateTimeFromJson(
          json['updatedAt'] as String?),
    );

Map<String, dynamic> _$GameSponsorAssociationToJson(
        GameSponsorAssociation instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'gameId': instance.gameId,
      'sponsorId': instance.sponsorId,
      'clueId': instance.clueId,
      'sponsorshipType': _$SponsorshipTypeEnumMap[instance.sponsorshipType]!,
      'sponsorshipAmount': instance.sponsorshipAmount,
      'sponsorshipDescription': instance.sponsorshipDescription,
      'totalUnlocks': instance.totalUnlocks,
      'unlockedFor': instance.unlockedFor,
      'isActive': instance.isActive,
      'createdAt': GameSponsorAssociation._dateTimeToJson(instance.createdAt),
      'updatedAt': GameSponsorAssociation._dateTimeToJson(instance.updatedAt),
    };

const _$SponsorshipTypeEnumMap = {
  SponsorshipType.main: 'main',
  SponsorshipType.secondary: 'secondary',
  SponsorshipType.media: 'media',
  SponsorshipType.prize: 'prize',
};

CreateGameSponsorAssociationRequest
    _$CreateGameSponsorAssociationRequestFromJson(Map<String, dynamic> json) =>
        CreateGameSponsorAssociationRequest(
          gameId: json['gameId'] as String,
          sponsorId: json['sponsorId'] as String,
          clueId: json['clueId'] as String?,
          sponsorshipType: $enumDecodeNullable(
                  _$SponsorshipTypeEnumMap, json['sponsorshipType']) ??
              SponsorshipType.secondary,
          sponsorshipAmount: (json['sponsorshipAmount'] as num?)?.toDouble(),
          sponsorshipDescription: json['sponsorshipDescription'] as String?,
          isActive: json['isActive'] as bool? ?? true,
        );

Map<String, dynamic> _$CreateGameSponsorAssociationRequestToJson(
        CreateGameSponsorAssociationRequest instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'sponsorId': instance.sponsorId,
      'clueId': instance.clueId,
      'sponsorshipType': _$SponsorshipTypeEnumMap[instance.sponsorshipType]!,
      'sponsorshipAmount': instance.sponsorshipAmount,
      'sponsorshipDescription': instance.sponsorshipDescription,
      'isActive': instance.isActive,
    };

UpdateGameSponsorAssociationRequest
    _$UpdateGameSponsorAssociationRequestFromJson(Map<String, dynamic> json) =>
        UpdateGameSponsorAssociationRequest(
          clueId: json['clueId'] as String?,
          sponsorshipType: $enumDecodeNullable(
              _$SponsorshipTypeEnumMap, json['sponsorshipType']),
          sponsorshipAmount: (json['sponsorshipAmount'] as num?)?.toDouble(),
          sponsorshipDescription: json['sponsorshipDescription'] as String?,
          isActive: json['isActive'] as bool?,
        );

Map<String, dynamic> _$UpdateGameSponsorAssociationRequestToJson(
        UpdateGameSponsorAssociationRequest instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'sponsorshipType': _$SponsorshipTypeEnumMap[instance.sponsorshipType],
      'sponsorshipAmount': instance.sponsorshipAmount,
      'sponsorshipDescription': instance.sponsorshipDescription,
      'isActive': instance.isActive,
    };

GameSponsorAssociationOperationResult
    _$GameSponsorAssociationOperationResultFromJson(
            Map<String, dynamic> json) =>
        GameSponsorAssociationOperationResult(
          success: json['success'] as bool,
          message: json['message'] as String?,
          association: json['association'] == null
              ? null
              : GameSponsorAssociation.fromJson(
                  json['association'] as Map<String, dynamic>),
        );

Map<String, dynamic> _$GameSponsorAssociationOperationResultToJson(
        GameSponsorAssociationOperationResult instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'association': instance.association,
    };
