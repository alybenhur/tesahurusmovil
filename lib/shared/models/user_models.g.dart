// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: User._parseObjectId(json['_id']),
      name: json['name'] as String,
      email: json['email'] as String,
      role: User._parseUserRole(json['role']),
      avatarUrl: json['avatarUrl'] as String?,
      lastLogin: User._parseDateTime(json['lastLogin']),
      createdAt: User._parseDateTime(json['createdAt']),
      updatedAt: User._parseDateTime(json['updatedAt']),
      isActive: json['isActive'] as bool? ?? true,
      discoveredClues: (json['discoveredClues'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      avatar: json['avatar'] as String?,
      achievements: (json['achievements'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      refreshToken: json['refreshToken'] as String?,
      version: (json['__v'] as num?)?.toInt(),
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      '_id': User._objectIdToJson(instance.id),
      'name': instance.name,
      'email': instance.email,
      'role': User._userRoleToJson(instance.role),
      'avatarUrl': instance.avatarUrl,
      'lastLogin': User._dateTimeToJson(instance.lastLogin),
      'createdAt': User._dateTimeToJson(instance.createdAt),
      'updatedAt': User._dateTimeToJson(instance.updatedAt),
      'isActive': instance.isActive,
      'discoveredClues': instance.discoveredClues,
      'totalScore': instance.totalScore,
      'avatar': instance.avatar,
      'achievements': instance.achievements,
      'refreshToken': instance.refreshToken,
      if (instance.version case final value?) '__v': value,
    };

CreateUserRequest _$CreateUserRequestFromJson(Map<String, dynamic> json) =>
    CreateUserRequest(
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']),
    );

Map<String, dynamic> _$CreateUserRequestToJson(CreateUserRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'password': instance.password,
      'role': _$UserRoleEnumMap[instance.role],
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.player: 'player',
  UserRole.moderator: 'moderator',
  UserRole.sponsor: 'sponsor',
};

LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) => LoginRequest(
      email: json['email'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
    };

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'user': instance.user,
      'token': instance.token,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };
