// lib/features/auth/presentation/pages/verify_reset_code_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/password_reset_cubit.dart';
import '../../../../shared/models/password_reset_models.dart';
import '../../../../shared/services/password_reset_api_service.dart';

class VerifyResetCodePage extends StatefulWidget {
  final String email;

  const VerifyResetCodePage({
    Key? key,
    required this.email,
  }) : super(key: key);

  @override
  State<VerifyResetCodePage> createState() => _VerifyResetCodePageState();
}

class _VerifyResetCodePageState extends State<VerifyResetCodePage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  int _attemptsRemaining = 3;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _onVerifyCodePressed() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final request = PasswordResetVerifyRequest(
      email: widget.email,
      token: _codeController.text.trim(),
    );

    context.read<PasswordResetCubit>().verifyPasswordResetCode(request);
  }

  void _onResendCodePressed() {
    final request = PasswordResetRequest(email: widget.email);
    context.read<PasswordResetCubit>().requestPasswordReset(request);
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('❌ Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('✅ Código Verificado'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navegar a la página de nueva contraseña
              Navigator.pushNamed(
                context,
                '/new-password',
                arguments: {
                  'email': widget.email,
                  'token': _codeController.text.trim(),
                },
              );
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  void _showResendSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Código'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: BlocListener<PasswordResetCubit, PasswordResetState>(
        listener: (context, state) {
          if (state is PasswordResetLoading) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is CodeVerified) {
            setState(() {
              _isLoading = false;
            });
            _showSuccessDialog(state.response.message);
          } else if (state is CodeSent) {
            setState(() {
              _isLoading = false;
            });
            _showResendSuccessSnackBar('Nuevo código enviado a tu email');
          } else if (state is PasswordResetError) {
            setState(() {
              _isLoading = false;
            });

            // Si el error contiene información sobre intentos restantes
            if (state.message.contains('restantes') || state.message.contains('remaining')) {
              // Extraer número de intentos si está disponible
              final RegExp regex = RegExp(r'(\d+)');
              final match = regex.firstMatch(state.message);
              if (match != null) {
                _attemptsRemaining = int.tryParse(match.group(1) ?? '0') ?? 0;
              }
            }

            _showErrorDialog(state.message);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Ícono
                const Icon(
                  Icons.verified_user,
                  size: 80,
                  color: Colors.green,
                ),

                const SizedBox(height: 32),

                // Título
                const Text(
                  'Verificar Código',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Descripción
                Text(
                  'Hemos enviado un código de 4 dígitos a:\n${widget.email}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Intentos restantes
                if (_attemptsRemaining > 0)
                  Text(
                    'Intentos restantes: $_attemptsRemaining',
                    style: TextStyle(
                      fontSize: 14,
                      color: _attemptsRemaining <= 1 ? Colors.red : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                const SizedBox(height: 40),

                // Campo de código
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Código de verificación',
                    hintText: '0000',
                    prefixIcon: Icon(Icons.security),
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el código';
                    }
                    if (!PasswordResetApiService.isValidResetCode(value)) {
                      return 'El código debe tener 4 dígitos';
                    }
                    return null;
                  },
                  enabled: !_isLoading && _attemptsRemaining > 0,
                  onChanged: (value) {
                    // Auto-verificar cuando se ingresen 4 dígitos
                    if (value.length == 4) {
                      _onVerifyCodePressed();
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Botón verificar código
                ElevatedButton(
                  onPressed: (_isLoading || _attemptsRemaining <= 0) ? null : _onVerifyCodePressed,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text(
                    'Verificar Código',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Botón reenviar código
                TextButton(
                  onPressed: _isLoading ? null : _onResendCodePressed,
                  child: const Text(
                    '¿No recibiste el código? Reenviar',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Botón volver
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Volver',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ),

                const Spacer(),

                // Información adicional
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Colors.orange,
                        size: 24,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'El código expira en un tiempo limitado. Si no lo encuentras, revisa tu carpeta de spam o solicita uno nuevo.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.orange,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                if (_attemptsRemaining <= 0)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.error,
                          color: Colors.red,
                          size: 24,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Has agotado todos los intentos. Por favor, solicita un nuevo código.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}