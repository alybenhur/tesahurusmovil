// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_clue_stats_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SponsorshipTypeStat _$SponsorshipTypeStatFromJson(Map<String, dynamic> json) =>
    SponsorshipTypeStat(
      count: (json['count'] as num).toInt(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );

Map<String, dynamic> _$SponsorshipTypeStatToJson(
        SponsorshipTypeStat instance) =>
    <String, dynamic>{
      'count': instance.count,
      'totalAmount': instance.totalAmount,
    };

GameStatsSummary _$GameStatsSummaryFromJson(Map<String, dynamic> json) =>
    GameStatsSummary(
      totalClues: (json['totalClues'] as num).toInt(),
      totalSponsorshipAmount:
          (json['totalSponsorshipAmount'] as num).toDouble(),
      normalClues: (json['normalClues'] as num).toInt(),
      collaborativeClues: (json['collaborativeClues'] as num).toInt(),
      sponsoredClues: (json['sponsoredClues'] as num).toInt(),
      unSponsoredClues: (json['unSponsoredClues'] as num).toInt(),
      sponsorshipByType:
          (json['sponsorshipByType'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(
            k, SponsorshipTypeStat.fromJson(e as Map<String, dynamic>)),
      ),
      totalUnlocks: (json['totalUnlocks'] as num).toInt(),
    );

Map<String, dynamic> _$GameStatsSummaryToJson(GameStatsSummary instance) =>
    <String, dynamic>{
      'totalClues': instance.totalClues,
      'totalSponsorshipAmount': instance.totalSponsorshipAmount,
      'normalClues': instance.normalClues,
      'collaborativeClues': instance.collaborativeClues,
      'sponsoredClues': instance.sponsoredClues,
      'unSponsoredClues': instance.unSponsoredClues,
      'sponsorshipByType': instance.sponsorshipByType,
      'totalUnlocks': instance.totalUnlocks,
    };

ClueStatsSponsor _$ClueStatsSponsorFromJson(Map<String, dynamic> json) =>
    ClueStatsSponsor(
      sponsorId: json['sponsorId'] as String,
      nit: json['nit'] as String,
      nombreEmpresa: json['nombreEmpresa'] as String,
      logo: json['logo'] as String?,
      sponsorshipAmount: (json['sponsorshipAmount'] as num).toDouble(),
      sponsorshipType: json['sponsorshipType'] as String,
      totalUnlocks: (json['totalUnlocks'] as num).toInt(),
      isActive: json['isActive'] as bool,
    );

Map<String, dynamic> _$ClueStatsSponsorToJson(ClueStatsSponsor instance) =>
    <String, dynamic>{
      'sponsorId': instance.sponsorId,
      'nit': instance.nit,
      'nombreEmpresa': instance.nombreEmpresa,
      'logo': instance.logo,
      'sponsorshipAmount': instance.sponsorshipAmount,
      'sponsorshipType': instance.sponsorshipType,
      'totalUnlocks': instance.totalUnlocks,
      'isActive': instance.isActive,
    };

ClueStatsDetail _$ClueStatsDetailFromJson(Map<String, dynamic> json) =>
    ClueStatsDetail(
      clueId: json['clueId'] as String,
      idPista: json['idPista'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      order: (json['order'] as num).toInt(),
      type: json['type'] as String,
      isCollaborative: json['isCollaborative'] as bool,
      requiredPlayers: (json['requiredPlayers'] as num?)?.toInt(),
      collaborativeTimeLimit: (json['collaborativeTimeLimit'] as num?)?.toInt(),
      status: json['status'] as String,
      pointsValue: (json['pointsValue'] as num).toInt(),
      sponsor: json['sponsor'] == null
          ? null
          : ClueStatsSponsor.fromJson(json['sponsor'] as Map<String, dynamic>),
      hasSponsor: json['hasSponsor'] as bool,
    );

Map<String, dynamic> _$ClueStatsDetailToJson(ClueStatsDetail instance) =>
    <String, dynamic>{
      'clueId': instance.clueId,
      'idPista': instance.idPista,
      'title': instance.title,
      'description': instance.description,
      'order': instance.order,
      'type': instance.type,
      'isCollaborative': instance.isCollaborative,
      'requiredPlayers': instance.requiredPlayers,
      'collaborativeTimeLimit': instance.collaborativeTimeLimit,
      'status': instance.status,
      'pointsValue': instance.pointsValue,
      'sponsor': instance.sponsor,
      'hasSponsor': instance.hasSponsor,
    };

GameClueStats _$GameClueStatsFromJson(Map<String, dynamic> json) =>
    GameClueStats(
      gameId: json['gameId'] as String,
      summary:
          GameStatsSummary.fromJson(json['summary'] as Map<String, dynamic>),
      clues: (json['clues'] as List<dynamic>)
          .map((e) => ClueStatsDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );

Map<String, dynamic> _$GameClueStatsToJson(GameClueStats instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'summary': instance.summary,
      'clues': instance.clues,
      'generatedAt': instance.generatedAt.toIso8601String(),
    };
