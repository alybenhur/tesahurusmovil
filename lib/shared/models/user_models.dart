// lib/shared/models/user_models.dart

import 'package:json_annotation/json_annotation.dart';

part 'user_models.g.dart';

/// Enum para roles de usuario
enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('player')
  player,
  @JsonValue('moderator')
  moderator,
  @JsonValue('sponsor')  // â† AGREGAR ESTA LÃNEA
  sponsor,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.player:
        return 'Player';
      case UserRole.moderator:
        return 'Moderator';
      case UserRole.sponsor:
        return 'Sponsor';
    }
  }

  String get description {
    switch (this) {
      case UserRole.admin:
        return 'Can create and manage games, add clues, and moderate players';
      case UserRole.player:
        return 'Can join games and participate in treasure hunts';
      case UserRole.moderator:
        return 'Can moderate games and assist players';
      case UserRole.sponsor:  // â† AGREGAR ESTE CASO
        return 'Can sponsor games and participate in auctions for branding opportunities';

    }
  }

  bool get canCreateGames {
    switch (this) {
      case UserRole.admin:
      case UserRole.moderator:
        return true;
      case UserRole.player:
        return false;
      case UserRole.sponsor:  // â† AGREGAR ESTE CASO
        return false;
    }
  }

  bool get canModerateGames {
    switch (this) {
      case UserRole.admin:
      case UserRole.moderator:
        return true;
      case UserRole.player:
        return false;
      case UserRole.sponsor:  // â† AGREGAR ESTE CASO
        return false;
    }
  }

  bool get isAdmin => this == UserRole.admin;
  bool get isPlayer => this == UserRole.player;
  bool get isModerator => this == UserRole.moderator;
  bool get isSponsor => this == UserRole.sponsor;
}

/// Modelo de usuario actualizado
@JsonSerializable()
class User {
  @JsonKey(name: '_id', fromJson: _parseObjectId, toJson: _objectIdToJson)
  final String id;

  final String name;
  final String email;

  @JsonKey(fromJson: _parseUserRole, toJson: _userRoleToJson)
  final UserRole role;

  final String? avatarUrl;

  @JsonKey(fromJson: _parseDateTime, toJson: _dateTimeToJson)
  final DateTime? lastLogin;

  @JsonKey(fromJson: _parseDateTime, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  @JsonKey(fromJson: _parseDateTime, toJson: _dateTimeToJson)
  final DateTime? updatedAt;

  @JsonKey(defaultValue: true)
  final bool isActive;

  @JsonKey(defaultValue: <String>[], includeIfNull: false)
  final List<String> discoveredClues;

  @JsonKey(defaultValue: 0, includeIfNull: false)
  final int totalScore;

  final String? avatar;

  @JsonKey(defaultValue: <String>[], includeIfNull: false)
  final List<String> achievements;

  final String? refreshToken;

  @JsonKey(name: '__v', includeIfNull: false)
  final int? version;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.lastLogin,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    required this.discoveredClues,
    required this.totalScore,
    this.avatar,
    required this.achievements,
    this.refreshToken,
    this.version,
  });

  static String _parseObjectId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static String? _objectIdToJson(String? value) => value;

  static UserRole _parseUserRole(dynamic value) {
    if (value == null) return UserRole.player;

    final roleString = value.toString().toLowerCase();
    switch (roleString) {
      case 'admin':
        return UserRole.admin;
      case 'moderator':
        return UserRole.moderator;
      case 'sponsor':  // â† AGREGAR ESTE CASO
        return UserRole.sponsor;
      case 'player':
      default:
        return UserRole.player;
    }
  }
  static String _userRoleToJson(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.moderator:
        return 'moderator';
      case UserRole.sponsor:  // â† AGREGAR ESTE CASO
        return 'sponsor';
      case UserRole.player:
        return 'player';

    }
  }
  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    try {
      // Si ya es DateTime, devolverlo directamente
      if (value is DateTime) {
        return value;
      }

      // Si es String, parsearlo
      if (value is String) {
        return DateTime.parse(value);
      }

      // Si es Map con formato MongoDB: {"$date": "..."}
      if (value is Map && value.containsKey('\$date')) {
        return DateTime.parse(value['\$date'].toString());
      }

      // Si es timestamp en milisegundos
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }

      // Si es double (timestamp en segundos)
      if (value is double) {
        return DateTime.fromMillisecondsSinceEpoch((value * 1000).round());
      }

      // Fallback: intentar convertir a string y parsear
      return DateTime.parse(value.toString());
    } catch (e) {
      print('âš ï¸ Error parsing DateTime from: $value (${value.runtimeType})');
      return null;
    }
  }

  static String? _dateTimeToJson(DateTime? dateTime) => dateTime?.toIso8601String();


  // âœ… CORRECCIÃ“N: Factory personalizado para manejar _id y valores null
  factory User.fromJson(Map<String, dynamic> json) {
    try {
      print('ðŸ” Parsing User from JSON:');
      print('  _id: ${json['_id']} (${json['_id'].runtimeType})');
      print('  lastLogin: ${json['lastLogin']} (${json['lastLogin'].runtimeType})');
      print('  createdAt: ${json['createdAt']} (${json['createdAt'].runtimeType})');
      print('  updatedAt: ${json['updatedAt']} (${json['updatedAt'].runtimeType})');

      return _$UserFromJson(json);
    } catch (e, stackTrace) {
      print('âŒ Error parsing User from JSON: $e');
      print('ðŸ” JSON data: $json');
      print('ðŸ“ Stack trace: $stackTrace');
      rethrow;
    }
  }

  // âœ… CORRECCIÃ“N: toJson personalizado para enviar _id al backend
  Map<String, dynamic> toJson() {
    final json = _$UserToJson(this);

    // Convertir id a _id para MongoDB si es necesario
    if (json.containsKey('id')) {
      json['_id'] = json['id'];
      // No eliminar 'id' para mantener compatibilidad
    }

    return json;
  }

  // Getters de conveniencia para compatibilidad
  bool get isAdmin => role.isAdmin;
  bool get isPlayer => role.isPlayer;
  bool get isModerator => role.isModerator;
  bool get isSponsor => role.isSponsor;
  bool get canCreateGames => role.canCreateGames;
  bool get canModerateGames => role.canModerateGames;

  String get roleDisplayName => role.displayName;
  String get roleDescription => role.description;

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
    DateTime? lastLogin,
    DateTime? createdAt,
    bool? isActive,
    List<String>? discoveredClues,
    int? totalScore,
    String? avatar,
    List<String>? achievements,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      discoveredClues: discoveredClues ?? this.discoveredClues,
      totalScore: totalScore ?? this.totalScore,
      avatar: avatar ?? this.avatar,
      achievements: achievements ?? this.achievements,
    );
  }

  bool hasDiscoveredClue(String clueId) {
    return discoveredClues.contains(clueId);
  }

  int get discoveredCluesCount => discoveredClues.length;

  @override
  String toString() => 'User(id: $id, name: $name, role: ${role.displayName})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Request para crear/actualizar usuario
@JsonSerializable()
class CreateUserRequest {
  final String name;
  final String email;
  final String password;
  final UserRole? role;

  const CreateUserRequest({
    required this.name,
    required this.email,
    required this.password,
    this.role,
  });

  factory CreateUserRequest.fromJson(Map<String, dynamic> json) => _$CreateUserRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateUserRequestToJson(this);

  List<String> validate() {
    final errors = <String>[];

    if (name.trim().length < 2) {
      errors.add('Name must be at least 2 characters');
    }
    if (name.trim().length > 50) {
      errors.add('Name cannot exceed 50 characters');
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      errors.add('Please enter a valid email address');
    }

    if (password.length < 6) {
      errors.add('Password must be at least 6 characters');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;
}

/// Request para login
@JsonSerializable()
class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

/// Response de login
@JsonSerializable()
class LoginResponse {
  final User user;
  final String token;
  final DateTime expiresAt;

  const LoginResponse({
    required this.user,
    required this.token,
    required this.expiresAt,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isExpired;
}