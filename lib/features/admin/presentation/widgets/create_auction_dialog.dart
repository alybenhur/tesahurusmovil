import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/auction_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../shared/services/game_api_service.dart';
import '../../../auth/presentation/providers/user_provider.dart';

class CreateAuctionDialog extends StatefulWidget {
  final Game game;

  const CreateAuctionDialog({
    Key? key,
    required this.game,
  }) : super(key: key);

  @override
  State<CreateAuctionDialog> createState() => _CreateAuctionDialogState();
}

class _CreateAuctionDialogState extends State<CreateAuctionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _startingAmountController = TextEditingController();
  final _incrementValueController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _startingAmountController.dispose();
    _incrementValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.gavel,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          const Text('Crear Subasta'),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Información del juego
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.games, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Juego: ${widget.game.name}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Estado: ${widget.game.statusText}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Monto inicial
              TextFormField(
                controller: _startingAmountController,
                decoration: const InputDecoration(
                  labelText: 'Monto inicial *',
                  hintText: 'Ej: 100000',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El monto inicial es requerido';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount < 0) {
                    return 'Debe ser un número mayor o igual a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Valor de incremento
              TextFormField(
                controller: _incrementValueController,
                decoration: const InputDecoration(
                  labelText: 'Valor de incremento *',
                  hintText: 'Ej: 50000',
                  prefixIcon: Icon(Icons.trending_up),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El valor de incremento es requerido';
                  }
                  final increment = double.tryParse(value);
                  if (increment == null || increment < 1) {
                    return 'Debe ser un número mayor o igual a 1';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Fecha de cierre
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de cierre *',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _selectedDate != null
                          ? Theme.of(context).textTheme.bodyLarge?.color
                          : Colors.grey[600],
                    ),
                  ),
                ),
              ),
              if (_selectedDate == null)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'La fecha de cierre es requerida',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createAuction,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Text('Crear Subasta'),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final firstDate = now;
    final lastDate = DateTime(now.year + 1);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)), // Una semana por defecto
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Seleccionar fecha de cierre',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _createAuction() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        CustomSnackBar.showError(
          context,
          'Por favor selecciona una fecha de cierre',
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final token = userProvider.token;

      if (token == null) {
        throw Exception('No se encontró el token de autenticación');
      }

      final auctionData = CreateAuctionDto(
        gameId: widget.game.id!,
        startingAmount: double.parse(_startingAmountController.text),
        incrementValue: double.parse(_incrementValueController.text),
        closingDate: _selectedDate!.toIso8601String(),
      );

      final result = await GameApiService.createAuction(
        gameId: widget.game.id!,
        auctionData: auctionData,
        token: token,
      );

      if (result.success && result.data != null) {
        if (mounted) {
          Navigator.of(context).pop(result.data);
          CustomSnackBar.showSuccess(
            context,
            'Subasta creada exitosamente',
          );
        }
      } else {
        if (mounted) {
          CustomSnackBar.showError(
            context,
            result.message ?? 'Error al crear la subasta',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          'Error inesperado: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}