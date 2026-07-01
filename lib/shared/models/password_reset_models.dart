// lib/shared/models/password_reset_models.dart

// ✅ Modelo para solicitar el código de reset (email únicamente)
class PasswordResetRequest {
  final String email;

  PasswordResetRequest({
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }

  factory PasswordResetRequest.fromJson(Map<String, dynamic> json) {
    return PasswordResetRequest(
      email: json['email'] ?? '',
    );
  }
}

// ✅ Modelo para verificar el código de 4 dígitos
class PasswordResetVerifyRequest {
  final String email;
  final String token; // código de 4 dígitos

  PasswordResetVerifyRequest({
    required this.email,
    required this.token,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'token': token,
    };
  }

  factory PasswordResetVerifyRequest.fromJson(Map<String, dynamic> json) {
    return PasswordResetVerifyRequest(
      email: json['email'] ?? '',
      token: json['token'] ?? '',
    );
  }
}

// ✅ Modelo para confirmar el cambio de contraseña
class PasswordResetConfirmRequest {
  final String email;
  final String token; // código de 4 dígitos
  final String newPassword;
  final String confirmPassword;

  PasswordResetConfirmRequest({
    required this.email,
    required this.token,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'token': token,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };
  }

  factory PasswordResetConfirmRequest.fromJson(Map<String, dynamic> json) {
    return PasswordResetConfirmRequest(
      email: json['email'] ?? '',
      token: json['token'] ?? '',
      newPassword: json['newPassword'] ?? '',
      confirmPassword: json['confirmPassword'] ?? '',
    );
  }
}

// ✅ Respuesta del backend al solicitar el código
class PasswordResetResponse {
  final String message;
  final String expiresAt;
  final int attemptsRemaining;

  PasswordResetResponse({
    required this.message,
    required this.expiresAt,
    required this.attemptsRemaining,
  });

  factory PasswordResetResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetResponse(
      message: json['message'] ?? '',
      expiresAt: json['expiresAt'] ?? '',
      attemptsRemaining: json['attemptsRemaining'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'expiresAt': expiresAt,
      'attemptsRemaining': attemptsRemaining,
    };
  }
}

// ✅ Respuesta del backend al verificar el código
class PasswordResetVerifyResponse {
  final String message;
  final bool isValid;
  final bool canProceed;
  final int attemptsRemaining;

  PasswordResetVerifyResponse({
    required this.message,
    required this.isValid,
    required this.canProceed,
    required this.attemptsRemaining,
  });

  factory PasswordResetVerifyResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetVerifyResponse(
      message: json['message'] ?? '',
      isValid: json['isValid'] ?? false,
      canProceed: json['canProceed'] ?? false,
      attemptsRemaining: json['attemptsRemaining'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'isValid': isValid,
      'canProceed': canProceed,
      'attemptsRemaining': attemptsRemaining,
    };
  }
}

// ✅ Respuesta genérica para operaciones exitosas (cambio de contraseña)
class PasswordResetConfirmResponse {
  final String message;
  final bool success;

  PasswordResetConfirmResponse({
    required this.message,
    this.success = true,
  });

  factory PasswordResetConfirmResponse.fromJson(Map<String, dynamic> json) {
    return PasswordResetConfirmResponse(
      message: json['message'] ?? 'Contraseña cambiada exitosamente',
      success: json['success'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'success': success,
    };
  }
}