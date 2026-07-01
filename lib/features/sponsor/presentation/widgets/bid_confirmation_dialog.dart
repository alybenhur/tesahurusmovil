// lib/features/sponsor/presentation/widgets/bid_confirmation_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../providers/sponsor_provider.dart';

class BidConfirmationDialog extends StatefulWidget {
  final AvailableGame game;
  final CollaborativeClueDetail clue;
  final Function(int bidAmount) onConfirm;

  const BidConfirmationDialog({
    super.key,
    required this.game,
    required this.clue,
    required this.onConfirm,
  });

  @override
  State<BidConfirmationDialog> createState() => _BidConfirmationDialogState();
}

class _BidConfirmationDialogState extends State<BidConfirmationDialog> {
  final TextEditingController _bidController = TextEditingController();
  final FocusNode _bidFocusNode = FocusNode();
  late int _suggestedBid;
  late int _minimumBid;
  bool _isCustomBid = false;

  @override
  void initState() {
    super.initState();
    _minimumBid = widget.clue.bidInfo.minimumNextBid;

    // Calcular puja sugerida
    final sponsorProvider = context.read<SponsorProvider>();
    _suggestedBid = sponsorProvider.calculateSuggestedBid(widget.game.id, widget.clue.id);

    // Si no hay puja sugerida, usar el mÃ­nimo
    if (_suggestedBid <= _minimumBid) {
      _suggestedBid = _minimumBid;
    }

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
          maxHeight: MediaQuery.of(context).size.height * 0.85, // ðŸ”§ Limitar altura
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header (fijo)
            _buildHeader(),

            // Content (scrolleable)
            Flexible( // ðŸ”§ Cambio: Flexible en lugar de Padding directo
              child: SingleChildScrollView( // ðŸ”§ Agregar scroll
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // InformaciÃ³n de la pista
                    _buildClueInfo(),
                    const SizedBox(height: 16), // ðŸ”§ Reducido de 20 a 16

                    // InformaciÃ³n de puja actual
                    _buildCurrentBidInfo(),
                    const SizedBox(height: 16), // ðŸ”§ Reducido de 20 a 16

                    // Selector de tipo de puja
                    _buildBidTypeSelector(),
                    const SizedBox(height: 12), // ðŸ”§ Reducido de 16 a 12

                    // Input de puja
                    _buildBidInput(),
                    const SizedBox(height: 16), // ðŸ”§ Reducido de 20 a 16

                    // InformaciÃ³n importante
                    _buildImportantInfo(),
                    const SizedBox(height: 20), // ðŸ”§ Reducido de 24 a 20

                    // Botones de acciÃ³n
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
        color: AppConstants.primaryColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            widget.clue.hasActiveBids ? Icons.gavel : Icons.star,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.clue.hasActiveBids ? 'Realizar Puja' : 'Primera Puja',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  widget.clue.title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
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

  Widget _buildClueInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: Colors.blue[600], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.clue.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
                Text(
                  'Requiere ${widget.clue.playersDescription} para activarse',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentBidInfo() {
    if (!widget.clue.hasActiveBids) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.green[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Â¡Sin pujas - SÃ© el primero!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[600],
                    ),
                  ),
                  Text(
                    'Monto mÃ­nimo: ${widget.clue.bidInfo.formattedMinimumNextBid}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: Colors.orange[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Puja Actual',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[600],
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
                    widget.clue.bidInfo.formattedCurrentBid,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.clue.bidInfo.currentBidderName != null) ...[
                    Text(
                      'Por: ${widget.clue.bidInfo.currentBidderName}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                'MÃ­nimo: ${widget.clue.bidInfo.formattedMinimumNextBid}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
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
          'Tipo de Puja',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell( // ðŸ”§ Cambiar a InkWell para mejor UX
                onTap: () {
                  setState(() {
                    _isCustomBid = false;
                    _bidController.text = _formatCurrencyInput(_suggestedBid);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: !_isCustomBid ? Colors.blue[50] : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: !_isCustomBid ? Colors.blue[300]! : Colors.grey[300]!,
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
                            visualDensity: VisualDensity.compact, // ðŸ”§ MÃ¡s compacto
                          ),
                          const Text('Sugerida', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 32),
                        child: Text(
                          _formatCurrency(_suggestedBid),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: !_isCustomBid ? Colors.blue[600] : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell( // ðŸ”§ Cambiar a InkWell para mejor UX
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
                    color: _isCustomBid ? Colors.orange[50] : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isCustomBid ? Colors.orange[300]! : Colors.grey[300]!,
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
                            visualDensity: VisualDensity.compact, // ðŸ”§ MÃ¡s compacto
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
                            color: _isCustomBid ? Colors.orange[600] : Colors.grey[600],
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
          'Monto de la Puja',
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
            hintText: 'Ingresa el monto',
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
                'MÃ­nimo requerido: ${_formatCurrency(_minimumBid)}',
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

  Widget _buildImportantInfo() {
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
              Icon(Icons.warning, color: Colors.red[600], size: 18), // ðŸ”§ Reducir tamaÃ±o
              const SizedBox(width: 6), // ðŸ”§ Reducir espacio
              Text(
                'Importante',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[600],
                  fontSize: 13, // ðŸ”§ Reducir tamaÃ±o de fuente
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // ðŸ”§ Reducir espacio
          Text(
            'â€¢ Al pujar, este juego se moverÃ¡ a "Mis Subastas"\n'
                'â€¢ La puja es vinculante y no puede cancelarse\n'
                'â€¢ Solo puedes pujar una vez por juego',
            style: TextStyle(
              fontSize: 11, // ðŸ”§ Reducir tamaÃ±o de fuente
              color: Colors.red[700],
              height: 1.3, // ðŸ”§ Reducir altura de lÃ­nea
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        final isProcessing = sponsorProvider.isBidding;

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
                onPressed: isProcessing ? null : _confirmBid,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.clue.hasActiveBids
                      ? Colors.orange[600]
                      : Colors.green[600],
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
                    : Text(widget.clue.hasActiveBids ? 'Pujar' : 'Hacer Primera Puja'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCalculatorHelper() {
    final increment = widget.game.auctionInfo?.incrementValue ?? 50000;
    final suggestions = [
      _minimumBid,
      _minimumBid + increment,
      _minimumBid + (increment * 2),
      _minimumBid + (increment * 3),
    ];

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
              subtitle: amount == _minimumBid
                  ? const Text('MÃ­nimo requerido')
                  : Text('+ ${_formatCurrency(amount - _minimumBid)} sobre mÃ­nimo'),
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

  String? _validateBidAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa un monto';
    }

    final amount = _parseCurrency(value);
    if (amount < _minimumBid) {
      return 'El monto debe ser mÃ­nimo ${_formatCurrency(_minimumBid)}';
    }

    return null;
  }

  void _confirmBid() {
    final bidAmountStr = _bidController.text.replaceAll(',', '').replaceAll('.', '');
    final bidAmount = int.tryParse(bidAmountStr);

    if (bidAmount == null || bidAmount < _minimumBid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El monto debe ser mÃ­nimo ${_formatCurrency(_minimumBid)}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Confirmar con el usuario
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Puja'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Â¿Confirmas tu puja de ${_formatCurrency(bidAmount)} para "${widget.clue.title}"?'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Al confirmar, este juego serÃ¡ removido de tu lista de disponibles.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[700],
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
              Navigator.pop(context); // Cerrar confirmaciÃ³n
              Navigator.pop(context); // Cerrar dialog principal
              widget.onConfirm(bidAmount);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar Puja'),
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

    // Remover caracteres no numÃ©ricos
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