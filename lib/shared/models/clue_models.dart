// clue_models.dart - VERSIÓN COMPLETA CON CAMPOS COLABORATIVOS
import 'dart:math';
import 'package:json_annotation/json_annotation.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

part 'clue_models.g.dart';

enum CollaborativeClueState {
  @JsonValue('waiting')
  waiting,

  @JsonValue('active')
  active,

  @JsonValue('completed')
  completed,

  @JsonValue('expired')
  expired,
}

enum ClueType {
  @JsonValue('location')
  location,
  @JsonValue('qr')
  qr,
  @JsonValue('riddle')
  riddle,
  @JsonValue('photo')
  photo,
  @JsonValue('text')
  text,
  @JsonValue('multiple_choice')
  multiple_choice,
}

enum ClueStatus {
  @JsonValue('hidden')
  hidden,
  @JsonValue('discovered')
  discovered,
  @JsonValue('revealed')
  revealed,
  @JsonValue('active')
  active,
  @JsonValue('inactive')
  inactive,
  @JsonValue('draft')
  draft,
}

@JsonSerializable()
class CreateClueRequest {
  final String title;
  final String description;

  @JsonKey(name: 'idPista')
  final String idPista;

  final ClueType type;
  final double? latitude;
  final double? longitude;
  final String? answer;
  final String? imageUrl;
  final Map<String, dynamic>? content;
  final int order;
  final List<String>? hints;
  final int? pointsValue;
  final Duration? timeLimit;
  final double? range;
  final String? gameId;
  final String? hint;
  final String? qrCode;
  final Location? location;
  final int? points;
  final int? maxTimeMinutes;
  final bool? isRequired;
  final bool? isCollaborative;
  final int? requiredPlayers;
  final int? collaborativeTimeLimit;

  CreateClueRequest({
    required this.title,
    required this.description,
    required this.idPista,
    required this.type,
    this.latitude,
    this.longitude,
    this.answer,
    this.imageUrl,
    this.content,
    this.order = 0,
    this.hints,
    this.pointsValue,
    this.timeLimit,
    this.range,
    this.gameId,
    this.hint,
    this.qrCode,
    this.location,
    this.points,
    this.maxTimeMinutes,
    this.isRequired,
    this.isCollaborative,
    this.requiredPlayers,
    this.collaborativeTimeLimit,
  });

  factory CreateClueRequest.withUniqueId({
    required String title,
    required String description,
    required ClueType type,
    double? latitude,
    double? longitude,
    String? answer,
    String? imageUrl,
    Map<String, dynamic>? content,
    int order = 0,
    List<String>? hints,
    int? pointsValue,
    Duration? timeLimit,
    double? range,
    String? gameId,
    String? hint,
    String? qrCode,
    Location? location,
    int? points,
    int? maxTimeMinutes,
    bool? isRequired,
    bool? isCollaborative,
    int? requiredPlayers,
    int? collaborativeTimeLimit,
  }) {
    return CreateClueRequest(
      title: title,
      description: description,
      idPista: _generateUniqueClueId(),
      type: type,
      latitude: latitude,
      longitude: longitude,
      answer: answer,
      imageUrl: imageUrl,
      content: content,
      order: order,
      hints: hints,
      pointsValue: pointsValue,
      timeLimit: timeLimit,
      range: range,
      gameId: gameId,
      hint: hint,
      qrCode: qrCode,
      location: location,
      points: points,
      maxTimeMinutes: maxTimeMinutes,
      isRequired: isRequired,
      isCollaborative: isCollaborative,
      requiredPlayers: requiredPlayers,
      collaborativeTimeLimit: collaborativeTimeLimit,
    );
  }

  static String _generateUniqueClueId() {
    const uuid = Uuid();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomId = uuid.v4().substring(0, 8);
    return 'CLUE_${timestamp}_$randomId';
  }

  static String generateUniqueClueId() => _generateUniqueClueId();

  factory CreateClueRequest.fromJson(Map<String, dynamic> json) => _$CreateClueRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateClueRequestToJson(this);

  bool get hasLocation => latitude != null && longitude != null;

  LatLng? get latLng => hasLocation ? LatLng(latitude!, longitude!) : null;

  String get qrCodeValue => idPista;

  String getQRCodeUrl({String baseUrl = 'https://api.qrserver.com/v1/create-qr-code/'}) {
    return '${baseUrl}?size=200x200&data=$idPista';
  }

  bool get isValid {
    switch (type) {
      case ClueType.qr:
        return qrCode != null && qrCode!.isNotEmpty;
      case ClueType.location:
        return hasLocation || location != null;
      case ClueType.riddle:
        return description.isNotEmpty;
      case ClueType.photo:
        return imageUrl != null && imageUrl!.isNotEmpty;
      case ClueType.text:
        return description.isNotEmpty;
      case ClueType.multiple_choice:
        return content != null && content!.isNotEmpty;
    }
  }

  List<String> validate() {
    final errors = <String>[];

    if (title.trim().length < 3) {
      errors.add('El título debe tener al menos 3 caracteres');
    }
    if (title.trim().length > 100) {
      errors.add('El título no puede exceder 100 caracteres');
    }

    if (description.trim().length < 10) {
      errors.add('La descripción debe tener al menos 10 caracteres');
    }
    if (description.trim().length > 500) {
      errors.add('La descripción no puede exceder 500 caracteres');
    }

    if (idPista.trim().isEmpty) {
      errors.add('El ID de la pista es requerido');
    }

    if (pointsValue != null && (pointsValue! < 1 || pointsValue! > 100)) {
      errors.add('Los puntos deben estar entre 1 y 100');
    }

    if (order < 0) {
      errors.add('El orden debe ser mayor o igual a 0');
    }

    if (latitude != null && (latitude! < -90 || latitude! > 90)) {
      errors.add('La latitud debe estar entre -90 y 90');
    }

    if (longitude != null && (longitude! < -180 || longitude! > 180)) {
      errors.add('La longitud debe estar entre -180 y 180');
    }

    if ((latitude != null && longitude == null) || (latitude == null && longitude != null)) {
      errors.add('Si se proporciona ubicación, tanto latitud como longitud son requeridas');
    }

    if (range != null) {
      if (range! < 1) {
        errors.add('El rango debe ser al menos 1 metro');
      }
      if (range! > 1000) {
        errors.add('El rango no puede exceder 1000 metros');
      }
    }

    if (isCollaborative == true) {
      if (requiredPlayers == null || requiredPlayers! < 2 || requiredPlayers! > 20) {
        errors.add('Las pistas colaborativas requieren entre 2 y 20 jugadores');
      }
      if (collaborativeTimeLimit == null || collaborativeTimeLimit! < 30000 || collaborativeTimeLimit! > 600000) {
        errors.add('El tiempo límite colaborativo debe estar entre 30 segundos y 10 minutos');
      }
    }

    if (!isValid) {
      switch (type) {
        case ClueType.qr:
          errors.add('El código QR es requerido');
          break;
        case ClueType.location:
          errors.add('La ubicación es requerida');
          break;
        case ClueType.photo:
          errors.add('La imagen es requerida');
          break;
        case ClueType.text:
        case ClueType.riddle:
          errors.add('La descripción es requerida');
          break;
        case ClueType.multiple_choice:
          errors.add('El contenido de opciones múltiples es requerido');
          break;
      }
    }

    return errors;
  }

  List<String> get validationErrors => validate();

  CreateClueRequest copyWithLocation(double? lat, double? lng) {
    return CreateClueRequest(
      title: title,
      description: description,
      idPista: idPista,
      type: type,
      latitude: lat,
      longitude: lng,
      answer: answer,
      imageUrl: imageUrl,
      content: content,
      order: order,
      hints: hints,
      pointsValue: pointsValue,
      timeLimit: timeLimit,
      range: range,
      gameId: gameId,
      hint: hint,
      qrCode: qrCode,
      location: location,
      points: points,
      maxTimeMinutes: maxTimeMinutes,
      isRequired: isRequired,
      isCollaborative: isCollaborative,
      requiredPlayers: requiredPlayers,
      collaborativeTimeLimit: collaborativeTimeLimit,
    );
  }

  CreateClueRequest copyWithNewId() {
    return CreateClueRequest(
      title: title,
      description: description,
      idPista: _generateUniqueClueId(),
      type: type,
      latitude: latitude,
      longitude: longitude,
      answer: answer,
      imageUrl: imageUrl,
      content: content,
      order: order,
      hints: hints,
      pointsValue: pointsValue,
      timeLimit: timeLimit,
      range: range,
      gameId: gameId,
      hint: hint,
      qrCode: qrCode,
      location: location,
      points: points,
      maxTimeMinutes: maxTimeMinutes,
      isRequired: isRequired,
      isCollaborative: isCollaborative,
      requiredPlayers: requiredPlayers,
      collaborativeTimeLimit: collaborativeTimeLimit,
    );
  }
}

@JsonSerializable()
class UpdateClueRequest {
  final String? title;
  final String? description;
  final ClueType? type;
  final double? latitude;
  final double? longitude;
  final String? answer;
  final String? imageUrl;
  final Map<String, dynamic>? content;
  final int? order;
  final List<String>? hints;
  final int? pointsValue;
  final Duration? timeLimit;
  final ClueStatus? status;
  final double? range;

  UpdateClueRequest({
    this.title,
    this.description,
    this.type,
    this.latitude,
    this.longitude,
    this.answer,
    this.imageUrl,
    this.content,
    this.order,
    this.hints,
    this.pointsValue,
    this.timeLimit,
    this.status,
    this.range,
  });

  factory UpdateClueRequest.fromJson(Map<String, dynamic> json) => _$UpdateClueRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateClueRequestToJson(this);

  List<String> validate() {
    final errors = <String>[];

    if (title != null) {
      if (title!.trim().length < 3) {
        errors.add('El título debe tener al menos 3 caracteres');
      }
      if (title!.trim().length > 100) {
        errors.add('El título no puede exceder 100 caracteres');
      }
    }

    if (description != null) {
      if (description!.trim().length < 10) {
        errors.add('La descripción debe tener al menos 10 caracteres');
      }
      if (description!.trim().length > 500) {
        errors.add('La descripción no puede exceder 500 caracteres');
      }
    }

    if (latitude != null && (latitude! < -90 || latitude! > 90)) {
      errors.add('La latitud debe estar entre -90 y 90');
    }

    if (longitude != null && (longitude! < -180 || longitude! > 180)) {
      errors.add('La longitud debe estar entre -180 y 180');
    }

    if ((latitude != null && longitude == null) ||
        (latitude == null && longitude != null)) {
      errors.add('Si se proporciona ubicación, tanto latitud como longitud son requeridas');
    }

    if (range != null) {
      if (range! < 1) {
        errors.add('El rango debe ser al menos 1 metro');
      }
      if (range! > 1000) {
        errors.add('El rango no puede exceder 1000 metros');
      }
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      try {
        Uri.parse(imageUrl!);
      } catch (e) {
        errors.add('URL de imagen inválida');
      }
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  List<String> get validationErrors => validate();

  bool get hasChanges =>
      title != null ||
          description != null ||
          latitude != null ||
          longitude != null ||
          imageUrl != null ||
          type != null ||
          answer != null ||
          content != null ||
          order != null ||
          hints != null ||
          pointsValue != null ||
          timeLimit != null ||
          status != null ||
          range != null;

  List<String> get updatingFields {
    final fields = <String>[];
    if (title != null) fields.add('título');
    if (description != null) fields.add('descripción');
    if (latitude != null || longitude != null) fields.add('ubicación');
    if (imageUrl != null) fields.add('imagen');
    if (type != null) fields.add('tipo');
    if (answer != null) fields.add('respuesta');
    if (order != null) fields.add('orden');
    if (pointsValue != null) fields.add('puntos');
    if (status != null) fields.add('estado');
    return fields;
  }
}

@JsonSerializable()
class CompleteClueRequest {
  final String playerId;
  final String? answer;
  final Map<String, dynamic>? additionalData;

  CompleteClueRequest({
    required this.playerId,
    this.answer,
    this.additionalData,
  });

  factory CompleteClueRequest.fromJson(Map<String, dynamic> json) => _$CompleteClueRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CompleteClueRequestToJson(this);
}

@JsonSerializable()
class ClueLocation {
  final double latitude;
  final double longitude;
  final String? address;
  final String? description;
  final double? range;

  const ClueLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    this.description,
    this.range,
  });

  factory ClueLocation.fromJson(Map<String, dynamic> json) => _$ClueLocationFromJson(json);
  Map<String, dynamic> toJson() => _$ClueLocationToJson(this);

  double distanceTo(double lat, double lng) {
    const double earthRadius = 6371000;
    final double lat1Rad = latitude * (pi / 180);
    final double lat2Rad = lat * (pi / 180);
    final double dLat = (lat - latitude) * (pi / 180);
    final double dLng = (lng - longitude) * (pi / 180);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLng / 2) * sin(dLng / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;

    return distance;
  }

  String formatDistance(double distance) {
    if (distance < 1000) {
      return '${distance.round()} m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    }
  }

  String getFormattedDistanceFrom(double lat, double lng) {
    final distance = distanceTo(lat, lng);
    return formatDistance(distance);
  }

  bool isWithinRadius(double lat, double lng, double radiusMeters) {
    final distance = distanceTo(lat, lng);
    return distance <= (range ?? radiusMeters);
  }

  double bearingTo(double lat, double lng) {
    final double lat1 = latitude * pi / 180;
    final double lat2 = lat * pi / 180;
    final double deltaLng = (lng - longitude) * pi / 180;

    final double y = sin(deltaLng) * cos(lat2);
    final double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLng);

    final double bearing = atan2(y, x);
    return (bearing * 180 / pi + 360) % 360;
  }

  String getCardinalDirection(double lat, double lng) {
    final bearing = bearingTo(lat, lng);

    if (bearing >= 337.5 || bearing < 22.5) return 'N';
    if (bearing >= 22.5 && bearing < 67.5) return 'NE';
    if (bearing >= 67.5 && bearing < 112.5) return 'E';
    if (bearing >= 112.5 && bearing < 157.5) return 'SE';
    if (bearing >= 157.5 && bearing < 202.5) return 'S';
    if (bearing >= 202.5 && bearing < 247.5) return 'SW';
    if (bearing >= 247.5 && bearing < 292.5) return 'W';
    if (bearing >= 292.5 && bearing < 337.5) return 'NW';

    return 'N';
  }

  String get formattedCoordinates => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
}

@JsonSerializable()
class Location {
  final double latitude;
  final double longitude;
  final double? radius;
  final String? address;
  final String? placeName;

  const Location({
    required this.latitude,
    required this.longitude,
    this.radius = 50.0,
    this.address,
    this.placeName,
  });

  factory Location.fromJson(Map<String, dynamic> json) => _$LocationFromJson(json);
  Map<String, dynamic> toJson() => _$LocationToJson(this);

  Location copyWith({
    double? latitude,
    double? longitude,
    double? radius,
    String? address,
    String? placeName,
  }) {
    return Location(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      address: address ?? this.address,
      placeName: placeName ?? this.placeName,
    );
  }

  double distanceTo(Location other) {
    const double earthRadius = 6371000;

    final double lat1Rad = latitude * (pi / 180);
    final double lat2Rad = other.latitude * (pi / 180);
    final double deltaLatRad = (other.latitude - latitude) * (pi / 180);
    final double deltaLngRad = (other.longitude - longitude) * (pi / 180);

    final double a = sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) * cos(lat2Rad) *
            sin(deltaLngRad / 2) * sin(deltaLngRad / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  bool isWithinRadius(Location other) {
    final distance = distanceTo(other);
    return distance <= (radius ?? 50.0);
  }

  String get formattedCoordinates => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  String get displayName {
    if (placeName != null && placeName!.isNotEmpty) {
      return placeName!;
    } else if (address != null && address!.isNotEmpty) {
      return address!;
    } else {
      return formattedCoordinates;
    }
  }
}

@JsonSerializable()
class DiscoverClueRequest {
  final String gameId;
  final String clueId;
  final String playerId;
  final DateTime? discoveredAt;

  const DiscoverClueRequest({
    required this.gameId,
    required this.clueId,
    required this.playerId,
    this.discoveredAt,
  });

  factory DiscoverClueRequest.fromJson(Map<String, dynamic> json) => _$DiscoverClueRequestFromJson(json);
  Map<String, dynamic> toJson() => _$DiscoverClueRequestToJson(this);
}

@JsonSerializable()
class ClueFilters {
  final String? gameId;
  final ClueStatus? status;
  final String? createdBy;
  final DateTime? createdAfter;
  final DateTime? createdBefore;

  const ClueFilters({
    this.gameId,
    this.status,
    this.createdBy,
    this.createdAfter,
    this.createdBefore,
  });

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};

    if (gameId != null) params['gameId'] = gameId!;
    if (status != null) params['status'] = status.toString().split('.').last;
    if (createdBy != null) params['createdBy'] = createdBy!;
    if (createdAfter != null) params['createdAfter'] = createdAfter!.toIso8601String();
    if (createdBefore != null) params['createdBefore'] = createdBefore!.toIso8601String();

    return params;
  }

  factory ClueFilters.fromJson(Map<String, dynamic> json) => _$ClueFiltersFromJson(json);
  Map<String, dynamic> toJson() => _$ClueFiltersToJson(this);
}

@JsonSerializable()
class ClueCompletionResult {
  final String clueId;
  final String playerId;
  final bool completed;
  final int pointsEarned;
  final DateTime completedAt;

  const ClueCompletionResult({
    required this.clueId,
    required this.playerId,
    required this.completed,
    required this.pointsEarned,
    required this.completedAt,
  });

  factory ClueCompletionResult.fromJson(Map<String, dynamic> json) => _$ClueCompletionResultFromJson(json);
  Map<String, dynamic> toJson() => _$ClueCompletionResultToJson(this);
}

@JsonSerializable()
class ClueProgress {
  final String gameId;
  final String playerId;
  final int totalClues;
  final int discoveredClues;
  final int completedClues;
  final double progressPercentage;

  const ClueProgress({
    required this.gameId,
    required this.playerId,
    required this.totalClues,
    required this.discoveredClues,
    required this.completedClues,
    required this.progressPercentage,
  });

  factory ClueProgress.fromJson(Map<String, dynamic> json) => _$ClueProgressFromJson(json);
  Map<String, dynamic> toJson() => _$ClueProgressToJson(this);
}

@JsonSerializable()
class ClueStats {
  final String clueId;
  final int totalAttempts;
  final int successfulAttempts;
  final double successRate;
  final Duration averageCompletionTime;

  const ClueStats({
    required this.clueId,
    required this.totalAttempts,
    required this.successfulAttempts,
    required this.successRate,
    required this.averageCompletionTime,
  });

  factory ClueStats.fromJson(Map<String, dynamic> json) => _$ClueStatsFromJson(json);
  Map<String, dynamic> toJson() => _$ClueStatsToJson(this);
}

@JsonSerializable()
class ClueValidation {
  final String clueId;
  final String userId;
  final bool isValid;
  final String? errorMessage;
  final DateTime validatedAt;
  final Map<String, dynamic>? validationData;

  const ClueValidation({
    required this.clueId,
    required this.userId,
    required this.isValid,
    this.errorMessage,
    required this.validatedAt,
    this.validationData,
  });

  factory ClueValidation.fromJson(Map<String, dynamic> json) => _$ClueValidationFromJson(json);
  Map<String, dynamic> toJson() => _$ClueValidationToJson(this);
}

@JsonSerializable()
class ClueDiscovery {
  final String id;
  final String clueId;
  final String userId;
  final String gameId;
  final DateTime discoveredAt;
  final int timeSpent;
  final int pointsEarned;
  final Location? discoveryLocation;
  final Map<String, dynamic>? metadata;

  const ClueDiscovery({
    required this.id,
    required this.clueId,
    required this.userId,
    required this.gameId,
    required this.discoveredAt,
    required this.timeSpent,
    required this.pointsEarned,
    this.discoveryLocation,
    this.metadata,
  });

  factory ClueDiscovery.fromJson(Map<String, dynamic> json) => _$ClueDiscoveryFromJson(json);
  Map<String, dynamic> toJson() => _$ClueDiscoveryToJson(this);

  String get formattedTimeSpent {
    final minutes = timeSpent ~/ 60;
    final seconds = timeSpent % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

@JsonSerializable()
class Clue {
  @JsonKey(name: '_id')
  final String? id;

  final String gameId;
  final String title;
  final String description;
  final String idPista;
  final String? hint;
  final ClueLocation? location;
  final String? qrCode;
  final int order;
  final bool isCompleted;
  final ClueStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? discoveredBy;
  final DateTime? discoveredAt;
  final double? radius;
  final String? answer;
  final String? imageUrl;
  final Map<String, dynamic>? content;
  final bool? isCollaborative;
  final int? requiredPlayers;
  final int? collaborativeTimeLimit;
  final List<String>? hints;
  final int? pointsValue;
  final int? timeLimit;
  final ClueType type;
  final double? latitude;
  final double? longitude;
  final double? range;
  final String? createdBy;
  final int? points;
  final int? maxTimeMinutes;
  final bool? isRequired;

  const Clue({
    this.id,
    required this.gameId,
    required this.title,
    required this.description,
    required this.idPista,
    this.hint,
    this.location,
    this.qrCode,
    required this.order,
    this.isCompleted = false,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.discoveredBy,
    this.discoveredAt,
    this.radius,
    this.answer,
    this.imageUrl,
    this.content,
    this.hints,
    this.pointsValue,
    this.timeLimit,
    required this.type,
    this.latitude,
    this.longitude,
    this.range,
    this.createdBy,
    this.points,
    this.maxTimeMinutes,
    this.isRequired,
    this.isCollaborative,
    this.requiredPlayers,
    this.collaborativeTimeLimit,
  });

  factory Clue.fromJson(Map<String, dynamic> json) {
    try {
      return Clue(
        id: json['clueId'] as String? ?? json['_id'] as String? ?? json['id'] as String? ?? '',
        gameId: json['gameId'] as String? ?? '',
        title: json['title'] as String? ?? 'Sin título',
        description: json['description'] as String? ?? 'Sin descripción',
        idPista: json['idPista'] as String? ?? 'UNKNOWN_${json['clueId'] ?? json['id'] ?? 'NO_ID'}',
        hint: json['hint'] as String?,
        location: json['location'] != null
            ? ClueLocation.fromJson(json['location'] as Map<String, dynamic>)
            : (json['latitude'] != null && json['longitude'] != null)
            ? ClueLocation(
          latitude: (json['latitude'] as num).toDouble(),
          longitude: (json['longitude'] as num).toDouble(),
          range: (json['range'] as num?)?.toDouble(),
        )
            : null,
        qrCode: json['qrCode'] as String?,
        order: json['order'] as int? ?? 0,
        isCompleted: json['isCompleted'] as bool? ?? false,
        status: _parseClueStatus(json['status']),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
        discoveredBy: json['discoveredBy'] as String?,
        discoveredAt: json['discoveredAt'] != null
            ? DateTime.parse(json['discoveredAt'] as String)
            : null,
        radius: (json['radius'] as num?)?.toDouble(),
        answer: json['answer'] as String?,
        imageUrl: json['imageUrl'] as String?,
        content: json['content'] as Map<String, dynamic>?,
        hints: (json['hints'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
        pointsValue: json['pointsValue'] as int?,
        timeLimit: json['timeLimit'] as int?,
        type: _parseClueType(json['type']),
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        range: (json['range'] as num?)?.toDouble(),
        createdBy: json['createdBy'] as String?,
        points: json['points'] as int?,
        maxTimeMinutes: json['maxTimeMinutes'] as int?,
        isRequired: json['isRequired'] as bool?,
        isCollaborative: json['isCollaborative'] as bool?,
        requiredPlayers: json['requiredPlayers'] as int?,
        collaborativeTimeLimit: json['collaborativeTimeLimit'] as int?,
      );
    } catch (e) {
      print('❌ Error parsing Clue from JSON: $e');
      print('📄 JSON: $json');
      rethrow;
    }
  }

  static ClueStatus _parseClueStatus(dynamic status) {
    if (status == null) return ClueStatus.hidden;

    final statusStr = status.toString().toLowerCase();
    switch (statusStr) {
      case 'discovered':
        return ClueStatus.discovered;
      case 'revealed':
        return ClueStatus.revealed;
      case 'active':
        return ClueStatus.active;
      case 'inactive':
        return ClueStatus.inactive;
      case 'draft':
        return ClueStatus.draft;
      case 'hidden':
      default:
        return ClueStatus.hidden;
    }
  }

  static ClueType _parseClueType(dynamic type) {
    if (type == null) return ClueType.qr;

    final typeStr = type.toString().toLowerCase();
    switch (typeStr) {
      case 'location':
        return ClueType.location;
      case 'riddle':
        return ClueType.riddle;
      case 'photo':
        return ClueType.photo;
      case 'text':
        return ClueType.text;
      case 'multiple_choice':
        return ClueType.multiple_choice;
      case 'qr':
      default:
        return ClueType.qr;
    }
  }

  Map<String, dynamic> toJson() => _$ClueToJson(this);

  bool get hasLocation => latitude != null && longitude != null;

  String get qrCodeValue => qrCode ?? idPista;

  String get statusText {
    switch (status) {
      case ClueStatus.hidden:
        return 'Oculta';
      case ClueStatus.discovered:
        return 'Descubierta';
      case ClueStatus.revealed:
        return 'Revelada';
      case ClueStatus.active:
        return 'Activa';
      case ClueStatus.inactive:
        return 'Inactiva';
      case ClueStatus.draft:
        return 'Borrador';
    }
  }

  String get typeText {
    switch (type) {
      case ClueType.qr:
        return 'Código QR';
      case ClueType.location:
        return 'Ubicación';
      case ClueType.riddle:
        return 'Adivinanza';
      case ClueType.photo:
        return 'Fotografía';
      case ClueType.text:
        return 'Texto';
      case ClueType.multiple_choice:
        return 'Opción múltiple';
    }
  }

  bool get isAvailable {
    return status == ClueStatus.discovered ||
        status == ClueStatus.revealed ||
        status == ClueStatus.active;
  }

  bool get isActive => status == ClueStatus.active;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  bool isPlayerNearby(double playerLat, double playerLng, {double radiusMeters = 50}) {
    if (!hasLocation) return true;
    return location?.isWithinRadius(playerLat, playerLng, range ?? radiusMeters) ?? true;
  }

  String getDistanceFromPlayer(double playerLat, double playerLng) {
    if (!hasLocation) return 'Sin ubicación';
    return location?.getFormattedDistanceFrom(playerLat, playerLng) ?? 'Sin ubicación';
  }

  Clue copyWith({
    String? id,
    String? gameId,
    String? title,
    String? description,
    String? idPista,
    String? hint,
    ClueLocation? location,
    String? qrCode,
    int? order,
    bool? isCompleted,
    ClueStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? answer,
    String? imageUrl,
    Map<String, dynamic>? content,
    List<String>? hints,
    int? pointsValue,
    int? timeLimit,
    ClueType? type,
    double? latitude,
    double? longitude,
    double? range,
    String? createdBy,
    int? points,
    int? maxTimeMinutes,
    bool? isRequired,
    bool? isCollaborative,
    int? requiredPlayers,
    int? collaborativeTimeLimit,
  }) {
    return Clue(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      title: title ?? this.title,
      description: description ?? this.description,
      idPista: idPista ?? this.idPista,
      hint: hint ?? this.hint,
      location: location ?? this.location,
      qrCode: qrCode ?? this.qrCode,
      order: order ?? this.order,
      isCompleted: isCompleted ?? this.isCompleted,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      answer: answer ?? this.answer,
      imageUrl: imageUrl ?? this.imageUrl,
      content: content ?? this.content,
      hints: hints ?? this.hints,
      pointsValue: pointsValue ?? this.pointsValue,
      timeLimit: timeLimit ?? this.timeLimit,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      range: range ?? this.range,
      createdBy: createdBy ?? this.createdBy,
      points: points ?? this.points,
      maxTimeMinutes: maxTimeMinutes ?? this.maxTimeMinutes,
      isRequired: isRequired ?? this.isRequired,
      isCollaborative: isCollaborative ?? this.isCollaborative,
      requiredPlayers: requiredPlayers ?? this.requiredPlayers,
      collaborativeTimeLimit: collaborativeTimeLimit ?? this.collaborativeTimeLimit,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Clue && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Clue(id: $id, idPista: $idPista, title: $title, order: $order, status: $status, isCollaborative: $isCollaborative)';
  }
}

@JsonSerializable()
class CollaborativeStatus {
  final String status;
  final int currentParticipants;
  final int requiredParticipants;
  final int timeRemainingMinutes;
  final int playersNeeded;
  final String message;
  final String? clueId;
  final String? gameId;
  final DateTime? expiresAt;

  const CollaborativeStatus({
    required this.status,
    required this.currentParticipants,
    required this.requiredParticipants,
    required this.timeRemainingMinutes,
    required this.playersNeeded,
    required this.message,
    this.clueId,
    this.gameId,
    this.expiresAt,
  });

  factory CollaborativeStatus.fromJson(Map<String, dynamic> json) {
    return CollaborativeStatus(
      status: json['status'] as String? ?? 'waiting',
      currentParticipants: json['currentParticipants'] as int? ?? 0,
      requiredParticipants: json['requiredParticipants'] as int? ?? 1,
      timeRemainingMinutes: json['timeRemainingMinutes'] as int? ?? 0,
      playersNeeded: json['playersNeeded'] as int? ?? 1,
      message: json['message'] as String? ?? '',
      clueId: json['clueId'] as String?,
      gameId: json['gameId'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'currentParticipants': currentParticipants,
      'requiredParticipants': requiredParticipants,
      'timeRemainingMinutes': timeRemainingMinutes,
      'playersNeeded': playersNeeded,
      'message': message,
      'clueId': clueId,
      'gameId': gameId,
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  CollaborativeStatus copyWith({
    String? status,
    int? currentParticipants,
    int? requiredParticipants,
    int? timeRemainingMinutes,
    int? playersNeeded,
    String? message,
    String? clueId,
    String? gameId,
    DateTime? expiresAt,
  }) {
    return CollaborativeStatus(
      status: status ?? this.status,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      requiredParticipants: requiredParticipants ?? this.requiredParticipants,
      timeRemainingMinutes: timeRemainingMinutes ?? this.timeRemainingMinutes,
      playersNeeded: playersNeeded ?? this.playersNeeded,
      message: message ?? this.message,
      clueId: clueId ?? this.clueId,
      gameId: gameId ?? this.gameId,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isCompleted => status == 'completed' || status == 'already_discovered';
  bool get isExpired => status == 'expired' || status == 'timeout';
  bool get isWaiting => status == 'waiting';
  bool get isActive => status == 'active';

  double get progressPercentage {
    if (requiredParticipants == 0) return 0.0;
    return (currentParticipants / requiredParticipants).clamp(0.0, 1.0);
  }

  @override
  String toString() {
    return 'CollaborativeStatus(status: $status, participants: $currentParticipants/$requiredParticipants, timeLeft: ${timeRemainingMinutes}min)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollaborativeStatus &&
        other.status == status &&
        other.currentParticipants == currentParticipants &&
        other.requiredParticipants == requiredParticipants &&
        other.clueId == clueId;
  }

  @override
  int get hashCode {
    return Object.hash(
      status,
      currentParticipants,
      requiredParticipants,
      clueId,
    );
  }
}

@JsonSerializable()
class CollaborativeClueStatus {
  final String clueId;
  final CollaborativeClueState state;
  final int currentReadings;
  final int requiredReadings;
  final int? timeRemainingMs;
  final List<String> readingPlayerIds;
  final bool canStartNewAttempt;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  const CollaborativeClueStatus({
    required this.clueId,
    required this.state,
    required this.currentReadings,
    required this.requiredReadings,
    this.timeRemainingMs,
    required this.readingPlayerIds,
    this.canStartNewAttempt = false,
    this.expiresAt,
    this.createdAt,
  });

  factory CollaborativeClueStatus.fromJson(Map<String, dynamic> json) {
    return CollaborativeClueStatus(
      clueId: json['clueId'] as String? ?? '',
      state: _parseState(json['state']),
      currentReadings: json['currentReadings'] as int? ?? 0,
      requiredReadings: json['requiredReadings'] as int? ?? 1,
      timeRemainingMs: json['timeRemainingMs'] as int?,
      readingPlayerIds: (json['readingPlayerIds'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      canStartNewAttempt: json['canStartNewAttempt'] as bool? ?? false,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  static CollaborativeClueState _parseState(dynamic state) {
    if (state == null) return CollaborativeClueState.waiting;

    final stateStr = state.toString().toLowerCase();
    switch (stateStr) {
      case 'active':
        return CollaborativeClueState.active;
      case 'completed':
        return CollaborativeClueState.completed;
      case 'expired':
        return CollaborativeClueState.expired;
      case 'waiting':
      default:
        return CollaborativeClueState.waiting;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'clueId': clueId,
      'state': state.name,
      'currentReadings': currentReadings,
      'requiredReadings': requiredReadings,
      'timeRemainingMs': timeRemainingMs,
      'readingPlayerIds': readingPlayerIds,
      'canStartNewAttempt': canStartNewAttempt,
      'expiresAt': expiresAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  CollaborativeClueStatus copyWith({
    String? clueId,
    CollaborativeClueState? state,
    int? currentReadings,
    int? requiredReadings,
    int? timeRemainingMs,
    List<String>? readingPlayerIds,
    bool? canStartNewAttempt,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return CollaborativeClueStatus(
      clueId: clueId ?? this.clueId,
      state: state ?? this.state,
      currentReadings: currentReadings ?? this.currentReadings,
      requiredReadings: requiredReadings ?? this.requiredReadings,
      timeRemainingMs: timeRemainingMs ?? this.timeRemainingMs,
      readingPlayerIds: readingPlayerIds ?? this.readingPlayerIds,
      canStartNewAttempt: canStartNewAttempt ?? this.canStartNewAttempt,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isCompleted => state == CollaborativeClueState.completed;
  bool get isExpired => state == CollaborativeClueState.expired;
  bool get isWaiting => state == CollaborativeClueState.waiting;
  bool get isActive => state == CollaborativeClueState.active;

  double get progress {
    if (requiredReadings == 0) return 0.0;
    return (currentReadings / requiredReadings).clamp(0.0, 1.0);
  }

  int get readingsNeeded {
    final needed = requiredReadings - currentReadings;
    return needed > 0 ? needed : 0;
  }

  bool hasPlayerRead(String playerId) {
    return readingPlayerIds.contains(playerId);
  }

  String get stateDisplayName {
    switch (state) {
      case CollaborativeClueState.waiting:
        return 'Esperando';
      case CollaborativeClueState.active:
        return 'Activa';
      case CollaborativeClueState.completed:
        return 'Completada';
      case CollaborativeClueState.expired:
        return 'Expirada';
    }
  }

  @override
  String toString() {
    return 'CollaborativeClueStatus(clueId: $clueId, state: ${state.name}, readings: $currentReadings/$requiredReadings)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollaborativeClueStatus &&
        other.clueId == clueId &&
        other.state == state &&
        other.currentReadings == currentReadings;
  }

  @override
  int get hashCode {
    return Object.hash(clueId, state, currentReadings);
  }
}

@JsonSerializable()
class ReadCollaborativeClueResponse {
  final bool success;
  final String message;
  final bool wasCompleted;
  final CollaborativeClueStatus? status;
  final int? pointsEarned;

  const ReadCollaborativeClueResponse({
    required this.success,
    required this.message,
    this.wasCompleted = false,
    this.status,
    this.pointsEarned,
  });

  factory ReadCollaborativeClueResponse.fromJson(Map<String, dynamic> json) {
    return ReadCollaborativeClueResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      wasCompleted: json['wasCompleted'] as bool? ?? false,
      status: json['status'] != null
          ? CollaborativeClueStatus.fromJson(json['status'] as Map<String, dynamic>)
          : null,
      pointsEarned: json['pointsEarned'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'wasCompleted': wasCompleted,
      'status': status?.toJson(),
      'pointsEarned': pointsEarned,
    };
  }
}

@JsonSerializable()
class ReadCollaborativeClueRequest {
  final String gameId;
  final String clueId;
  final String playerId;

  const ReadCollaborativeClueRequest({
    required this.gameId,
    required this.clueId,
    required this.playerId,
  });

  factory ReadCollaborativeClueRequest.fromJson(Map<String, dynamic> json) {
    return ReadCollaborativeClueRequest(
      gameId: json['gameId'] as String,
      clueId: json['clueId'] as String,
      playerId: json['playerId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gameId': gameId,
      'clueId': clueId,
      'playerId': playerId,
    };
  }
}

@JsonSerializable()
class CollaborativeStatusInfo {
  final String status;
  final int currentParticipants;
  final int requiredParticipants;
  final int timeRemainingSeconds;
  final String message;
  final bool isWaiting;
  final bool isCompleted;
  final bool isExpired;
  final int playersNeeded;
  final bool canJoin;

  const CollaborativeStatusInfo({
    required this.status,
    required this.currentParticipants,
    required this.requiredParticipants,
    required this.timeRemainingSeconds,
    required this.message,
    this.isWaiting = false,
    this.isCompleted = false,
    this.isExpired = false,
    required this.playersNeeded,
    this.canJoin = true,
  });

  factory CollaborativeStatusInfo.fromJson(Map<String, dynamic> json) {
    return CollaborativeStatusInfo(
      status: json['status'] as String? ?? 'unknown',
      currentParticipants: json['currentParticipants'] as int? ?? 0,
      requiredParticipants: json['requiredParticipants'] as int? ?? 1,
      timeRemainingSeconds: json['timeRemainingSeconds'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      isWaiting: json['isWaiting'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isExpired: json['isExpired'] as bool? ?? false,
      playersNeeded: json['playersNeeded'] as int? ?? 0,
      canJoin: json['canJoin'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'currentParticipants': currentParticipants,
    'requiredParticipants': requiredParticipants,
    'timeRemainingSeconds': timeRemainingSeconds,
    'message': message,
    'isWaiting': isWaiting,
    'isCompleted': isCompleted,
    'isExpired': isExpired,
  };
}

class GameProgress {
  final int totalClues;
  final int discoveredClues;
  final double progress;
  final bool gameCompleted;
  final bool isWinner;
  final String statusMessage;
  final bool hasMoreClues;

  const GameProgress({
    required this.totalClues,
    required this.discoveredClues,
    required this.progress,
    required this.gameCompleted,
    required this.isWinner,
    required this.statusMessage,
    required this.hasMoreClues,
  });

  factory GameProgress.fromMap(Map<String, dynamic> map) {
    return GameProgress(
      totalClues: map['totalClues'] as int? ?? 0,
      discoveredClues: map['discoveredClues'] as int? ?? 0,
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      gameCompleted: map['gameCompleted'] as bool? ?? false,
      isWinner: map['isWinner'] as bool? ?? false,
      statusMessage: map['statusMessage'] as String? ?? '',
      hasMoreClues: map['hasMoreClues'] as bool? ?? true,
    );
  }

  String get progressText => '$discoveredClues de $totalClues pistas completadas';
}

@JsonSerializable()
class UpdateClueResponse {
  final Clue clue;
  final String gameId;
  final List<String> updatedFields;

  const UpdateClueResponse({
    required this.clue,
    required this.gameId,
    required this.updatedFields,
  });

  factory UpdateClueResponse.fromJson(Map<String, dynamic> json) {
    return UpdateClueResponse(
      clue: Clue.fromJson(json['clue'] as Map<String, dynamic>),
      gameId: json['gameId'] as String,
      updatedFields: (json['updatedFields'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clue': clue.toJson(),
      'gameId': gameId,
      'updatedFields': updatedFields,
    };
  }

  String get updatedFieldsText {
    if (updatedFields.isEmpty) {
      return 'sin cambios';
    }
    if (updatedFields.length == 1) {
      return updatedFields.first;
    }
    if (updatedFields.length == 2) {
      return '${updatedFields[0]} y ${updatedFields[1]}';
    }
    final lastField = updatedFields.last;
    final otherFields = updatedFields.sublist(0, updatedFields.length - 1).join(', ');
    return '$otherFields y $lastField';
  }

  @override
  String toString() {
    return 'UpdateClueResponse(gameId: $gameId, updatedFields: $updatedFields, clue: ${clue.title})';
  }
}