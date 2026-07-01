// lib/features/auth/presentation/cubits/password_reset_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../shared/services/password_reset_api_service.dart';
import '../../../../shared/models/password_reset_models.dart';

// ✅ ESTADOS DEL CUBIT
abstract class PasswordResetState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PasswordResetInitial extends PasswordResetState {}

class PasswordResetLoading extends PasswordResetState {}

class CodeSent extends PasswordResetState {
  final PasswordResetResponse response;

  CodeSent(this.response);

  @override
  List<Object?> get props => [response];
}

class CodeVerified extends PasswordResetState {
  final PasswordResetVerifyResponse response;

  CodeVerified(this.response);

  @override
  List<Object?> get props => [response];
}

class PasswordChanged extends PasswordResetState {
  final PasswordResetConfirmResponse response;

  PasswordChanged(this.response);

  @override
  List<Object?> get props => [response];
}

class PasswordResetError extends PasswordResetState {
  final String message;

  PasswordResetError(this.message);

  @override
  List<Object?> get props => [message];
}

// ✅ CUBIT PRINCIPAL
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit() : super(PasswordResetInitial());

  // ✅ MÉTODO 1: Solicitar código de reset por email
  Future<void> requestPasswordReset(PasswordResetRequest request) async {
    try {
      emit(PasswordResetLoading());

      // Validar email antes de enviar
      if (!PasswordResetApiService.isValidEmail(request.email)) {
        emit(PasswordResetError('Por favor ingresa un email válido'));
        return;
      }

      final response = await PasswordResetApiService.requestPasswordReset(request);
      emit(CodeSent(response));

    } catch (e) {
      emit(PasswordResetError(_extractErrorMessage(e.toString())));
    }
  }

  // ✅ MÉTODO 2: Verificar código de 4 dígitos
  Future<void> verifyPasswordResetCode(PasswordResetVerifyRequest request) async {
    try {
      emit(PasswordResetLoading());

      // Validar código antes de enviar
      if (!PasswordResetApiService.isValidResetCode(request.token)) {
        emit(PasswordResetError('El código debe tener exactamente 4 dígitos'));
        return;
      }

      final response = await PasswordResetApiService.verifyPasswordResetCode(request);

      // ✅ IMPORTANTE: Verificar si el código es válido
      if (response.isValid && response.canProceed) {
        emit(CodeVerified(response));
      } else {
        // El código no es válido
        String errorMessage = response.message;

        // Agregar información sobre intentos restantes si está disponible
        if (response.attemptsRemaining > 0) {
          errorMessage += '\nIntentos restantes: ${response.attemptsRemaining}';
        } else {
          errorMessage += '\nHas agotado todos los intentos. Solicita un nuevo código.';
        }

        emit(PasswordResetError(errorMessage));
      }

    } catch (e) {
      emit(PasswordResetError(_extractErrorMessage(e.toString())));
    }
  }

  // ✅ MÉTODO 3: Confirmar cambio de contraseña
  Future<void> confirmPasswordReset(PasswordResetConfirmRequest request) async {
    try {
      emit(PasswordResetLoading());

      // Validaciones antes de enviar
      if (!PasswordResetApiService.isValidEmail(request.email)) {
        emit(PasswordResetError('Email inválido'));
        return;
      }

      if (!PasswordResetApiService.isValidResetCode(request.token)) {
        emit(PasswordResetError('Código de verificación inválido'));
        return;
      }

      if (!PasswordResetApiService.isValidPassword(request.newPassword)) {
        emit(PasswordResetError('La contraseña debe tener al menos 6 caracteres'));
        return;
      }

      if (!PasswordResetApiService.doPasswordsMatch(request.newPassword, request.confirmPassword)) {
        emit(PasswordResetError('Las contraseñas no coinciden'));
        return;
      }

      final response = await PasswordResetApiService.confirmPasswordReset(request);
      emit(PasswordChanged(response));

    } catch (e) {
      emit(PasswordResetError(_extractErrorMessage(e.toString())));
    }
  }

  // ✅ MÉTODO UTILIDAD: Reiniciar estado a inicial
  void resetState() {
    emit(PasswordResetInitial());
  }

  // ✅ MÉTODO UTILIDAD: Ir a estado de loading manual
  void setLoading() {
    emit(PasswordResetLoading());
  }

  // ✅ MÉTODO PRIVADO: Extraer mensaje de error limpio
  String _extractErrorMessage(String error) {
    // Limpiar mensajes de error comunes
    if (error.contains('Exception:')) {
      return error.replaceAll('Exception:', '').trim();
    }

    if (error.contains('Error de conexión:')) {
      return error;
    }

    // Mensajes específicos del backend
    if (error.contains('Network error:')) {
      return 'Error de conexión. Verifica tu internet e intenta nuevamente.';
    }

    if (error.contains('Login failed:') || error.contains('Registration failed:')) {
      return 'Error de autenticación. Verifica tus credenciales.';
    }

    if (error.contains('Token inválido') || error.contains('expirado')) {
      return 'El código ha expirado o es inválido. Solicita uno nuevo.';
    }

    if (error.contains('email')) {
      return 'Problema con el email proporcionado.';
    }

    // Mensaje genérico si no se puede identificar el error
    return error.isNotEmpty ? error : 'Ha ocurrido un error inesperado. Intenta nuevamente.';
  }

  // ✅ MÉTODO DEBUG: Para desarrollo (opcional)
  void debugCurrentState() {
    print('🔍 Current PasswordResetCubit state: ${state.runtimeType}');
    if (state is PasswordResetError) {
      print('🔍 Error message: ${(state as PasswordResetError).message}');
    }
  }
}