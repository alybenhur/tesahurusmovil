// lib/shared/models/auth_models.dart
import 'user_models.dart';

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
  };
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final UserRole role;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.role = UserRole.player,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    'role': role.toString().split('.').last,
  };
}

class AuthResponse {
  final User user;
  final String token;
  final String? refreshToken;

  AuthResponse({
    required this.user,
    required this.token,
    this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user']),
      token: json['token'] ?? json['accessToken'],
      refreshToken: json['refreshToken'],
    );
  }
}

class RefreshTokenRequest {
  final String refreshToken;
  final String userId;

  RefreshTokenRequest({
    required this.refreshToken,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
    'refreshToken': refreshToken,
    'userId': userId,
  };
}