// lib/features/sponsor/presentation/widgets/update_bid_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../providers/sponsor_provider.dart';

class UpdateBidDialog extends StatefulWidget {
  final ActiveBid bid;
  final Function(int newAmount) onConfirm;

  const UpdateBidDialog({
    super.key,
    required this.bid,
    required this.onConfirm,
  });

  @override
  State<UpdateBidDialog> createState() => _UpdateBidDialogState();
}

class _UpdateBidDialogState extends State<UpdateBidDialog> {
  final TextEditingController _bidController = TextEditingController();
  final FocusNode _bidFocusNode = FocusNode();
  late int _minimumBid;
  late int _suggestedBid;
  bool _isCustomBid = false;

  @override
  void initState() {
    super.initState();
    _minimumBid = widget.bid.auctionStatus.nextMinimumBid;
    _suggestedBid = widget.bid.suggestedBid;

    _bidController.text = _formatCurrencyInput(_suggestedBid);
  }

  @override
  void dispose() {
    _bidController.dispose();
    _bidFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estado actual
                    _buildCurrentBidInfo(),
                    const SizedBox(height: 16),

                    // Competencia
                    _buildCompetitionInfo(),
                    const SizedBox(height: 16),

                    // Selector de tipo de puja
                    _buildBidTypeSelector(),
                    const SizedBox(height: 12),

                    // Input de nueva puja
                    _buildBidInput(),
                    const SizedBox(height: 16),

                    // Información de urgencia
                    if (widget.bid.auctionStatus.isClosingSoon) ...[
                      _buildUrgencyInfo(),
                      const SizedBox(height: 16),
                    ],

                    // Información importante
                    _buildImportantInfo(),
                    const SizedBox(height: 20),

                    // Botones de acción
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.bid.auctionStatus.isClosingVerySoon
            ? Colors.red[600]
            : Colors.orange[600],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            widget.bid.auctionStatus.isClosingVerySoon
                ? Icons.flash_on
                : Icons.trending_up,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.bid.auctionStatus.isClosingVerySoon
                      ? '¡Actualización Urgente!'
                      : 'Aumentar Puja',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${widget.bid.name} - ${widget.bid.clueInfo.title}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentBidInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.person, color: Colors.orange[600], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu Puja Actual',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[600],
                  ),
                ),
                Text(
                  widget.bid.sponsorBid.formattedAmount,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Realizada ${widget.bid.sponsorBid.timeAgo}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitionInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.red[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Puja Líder Actual',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.bid.auctionStatus.formattedCurrentHighestBid,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Por: ${widget.bid.auctionStatus.currentWinnerName ?? 'Anónimo'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Debes superar por:',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    widget.bid.formattedBidDifference,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBidTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nueva Puja',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _isCustomBid = false;
                    _bidController.text = _formatCurrencyInput(_suggestedBid);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: !_isCustomBid ? Colors.green[50] : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: !_isCustomBid ? Colors.green[300]! : Colors.grey[300]!,
                      width: !_isCustomBid ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Radio<bool>(
                            value: false,
                            groupValue: _isCustomBid,
                            onChanged: (value) {
                              setState(() {
                                _isCustomBid = value!;
                                if (!_isCustomBid) {
                                  _bidController.text = _formatCurrencyInput(_suggestedBid);
                                }
                              });
                            },
                            visualDensity: VisualDensity.compact,
                          ),
                          const Text('Sugerida', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatCurrency(_suggestedBid),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: !_isCustomBid ? Colors.green[600] : Colors.grey[600],
                              ),
                            ),
                            Text(
                              '+${_formatCurrency(widget.bid.auctionStatus.incrementValue)} sobre mínimo',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _isCustomBid = true;
                    if (_isCustomBid) {
                      _bidController.clear();
                      _bidFocusNode.requestFocus();
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isCustomBid ? Colors.blue[50] : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isCustomBid ? Colors.blue[300]! : Colors.grey[300]!,
                      width: _isCustomBid ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Radio<bool>(
                            value: true,
                            groupValue: _isCustomBid,
                            onChanged: (value) {
                              setState(() {
                                _isCustomBid = value!;
                                if (_isCustomBid) {
                                  _bidController.clear();
                                  _bidFocusNode.requestFocus();
                                }
                              });
                            },
                            visualDensity: VisualDensity.compact,
                          ),
                          const Text('Personalizada', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 32),
                        child: Text(
                          'Ingresa tu monto',
                          style: TextStyle(
                            fontSize: 12,
                            color: _isCustomBid ? Colors.blue[600] : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBidInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monto de la Nueva Puja',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _bidController,
          focusNode: _bidFocusNode,
          enabled: _isCustomBid,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _CurrencyInputFormatter(),
          ],
          decoration: InputDecoration(
            prefixText: '\$ ',
            hintText: 'Ingresa el nuevo monto',
            border: const OutlineInputBorder(),
            suffixIcon: _isCustomBid ? IconButton(
              icon: const Icon(Icons.calculate),
              onPressed: _showCalculatorHelper,
              tooltip: 'Calculadora',
            ) : null,
          ),
          validator: _validateBidAmount,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.info, size: 16, color: Colors.blue[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Mínimo requerido: ${_formatCurrency(_minimumBid)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[600],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUrgencyInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flash_on, color: Colors.red[600], size: 18),
              const SizedBox(width: 6),
              Text(
                '¡Tiempo Crítico!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[600],
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Esta subasta cierra en ${widget.bid.auctionStatus.formattedTimeRemaining}. '
                'Actualiza tu puja ahora para mantenerte en la competencia.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.red[700],
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning, color: Colors.amber[600], size: 18),
              const SizedBox(width: 6),
              Text(
                'Información Importante',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[600],
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '• Al actualizar, tu puja anterior será reemplazada\n'
                '• La nueva puja es vinculante y no puede cancelarse\n'
                '• Debes superar la puja actual para liderar',
            style: TextStyle(
              fontSize: 11,
              color: Colors.amber[700],
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        final isProcessing = sponsorProvider.isUpdatingBid;

        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isProcessing ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isProcessing ? null : _confirmBidUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.bid.auctionStatus.isClosingVerySoon
                      ? Colors.red[600]
                      : Colors.orange[600],
                  foregroundColor: Colors.white,
                ),
                child: isProcessing
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                    widget.bid.auctionStatus.isClosingVerySoon
                        ? '¡Actualizar Ahora!'
                        : 'Actualizar Puja'
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCalculatorHelper() {
    final increment = widget.bid.auctionStatus.incrementValue;
    final suggestions = [
      _minimumBid,
      _minimumBid + increment,
      _minimumBid + (increment * 2),
      _minimumBid + (increment * 3),
      _suggestedBid,
    ].toSet().toList()..sort(); // Remover duplicados y ordenar

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Montos Sugeridos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...suggestions.map((amount) => ListTile(
              title: Text(_formatCurrency(amount)),
              subtitle: _buildAmountSubtitle(amount),
              trailing: const Icon(Icons.add),
              onTap: () {
                _bidController.text = _formatCurrencyInput(amount);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountSubtitle(int amount) {
    if (amount == _minimumBid) {
      return const Text('Mínimo requerido');
    } else if (amount == _suggestedBid) {
      return const Text('Sugerido por la app');
    } else {
      final difference = amount - _minimumBid;
      return Text('+ ${_formatCurrency(difference)} sobre mínimo');
    }
  }

  String? _validateBidAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa un monto';
    }

    final amount = _parseCurrency(value);
    if (amount < _minimumBid) {
      return 'El monto debe ser mínimo ${_formatCurrency(_minimumBid)}';
    }

    return null;
  }

  void _confirmBidUpdate() {
    final bidAmountStr = _bidController.text.replaceAll(',', '').replaceAll('.', '');
    final bidAmount = int.tryParse(bidAmountStr);

    if (bidAmount == null || bidAmount < _minimumBid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El monto debe ser mínimo ${_formatCurrency(_minimumBid)}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Calcular mejora
    final improvement = bidAmount - widget.bid.sponsorBid.amount;
    final improvementText = improvement > 0
        ? 'un aumento de ${_formatCurrency(improvement)}'
        : 'el mismo monto';

    // Confirmar con el usuario
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              widget.bid.auctionStatus.isClosingVerySoon
                  ? Icons.flash_on
                  : Icons.trending_up,
              color: widget.bid.auctionStatus.isClosingVerySoon
                  ? Colors.red[600]
                  : Colors.orange[600],
            ),
            const SizedBox(width: 8),
            const Text('Confirmar Actualización'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '¿Confirmas actualizar tu puja a ${_formatCurrency(bidAmount)} '
                    'para "${widget.bid.clueInfo.title}"?'
            ),
            const SizedBox(height: 12),
            Text(
              'Esto representa $improvementText desde tu puja anterior.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.bid.auctionStatus.isClosingVerySoon
                    ? Colors.red[50]
                    : Colors.orange[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                widget.bid.auctionStatus.isClosingVerySoon
                    ? 'La subasta cierra en ${widget.bid.auctionStatus.formattedTimeRemaining}. ¡Actúa rápido!'
                    : 'Tu puja anterior será reemplazada por esta nueva.',
                style: TextStyle(
                  fontSize: 12,
                  color: widget.bid.auctionStatus.isClosingVerySoon
                      ? Colors.red[700]
                      : Colors.orange[700],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar confirmación
              Navigator.pop(context); // Cerrar diálogo principal
              widget.onConfirm(bidAmount);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.bid.auctionStatus.isClosingVerySoon
                  ? Colors.red[600]
                  : Colors.orange[600],
              foregroundColor: Colors.white,
            ),
            child: Text(
                widget.bid.auctionStatus.isClosingVerySoon
                    ? '¡Actualizar Ahora!'
                    : 'Confirmar Actualización'
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  String _formatCurrencyInput(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }

  int _parseCurrency(String value) {
    return int.tryParse(value.replaceAll(',', '').replaceAll('.', '')) ?? 0;
  }
}

// Formatter personalizado para entrada de moneda
class _CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remover caracteres no numéricos
    final String numericString = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (numericString.isEmpty) {
      return const TextEditingValue();
    }

    // Formatear con comas
    final String formattedString = numericString.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );

    return TextEditingValue(
      text: formattedString,
      selection: TextSelection.collapsed(offset: formattedString.length),
    );
  }
}