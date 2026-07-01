import 'package:flutter/material.dart';
import '../services/qr_scanner_service.dart';
import '../models/clue_models.dart';

class QRResultDialog extends StatelessWidget {
  final ClueValidationResult result;
  final VoidCallback? onContinue;
  final VoidCallback? onViewClue;

  const QRResultDialog({
    Key? key,
    required this.result,
    this.onContinue,
    this.onViewClue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            _buildContent(context),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getHeaderColor(),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Icon(
            _getHeaderIcon(),
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            _getHeaderTitle(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.message,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),

          if (result.isValid && result.clue != null) ...[
            const SizedBox(height: 16),
            _buildClueInfo(context),
          ],

          if (result.progressUpdated) ...[
            const SizedBox(height: 16),
            _buildProgressInfo(context),
          ],

          if (!result.isValid) ...[
            const SizedBox(height: 16),
            _buildErrorInfo(context),
          ],
        ],
      ),
    );
  }

  Widget _buildClueInfo(BuildContext context) {
    final clue = result.clue!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  clue.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
          if (clue.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              clue.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (clue.location != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _getLocationText(clue.location!),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressInfo(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.trending_up, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                'Progreso actualizado',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildProgressStat(
                context,
                'Pistas completadas',
                '${result.completedClues}/${result.totalClues}',
                Icons.check_circle_outline,
              ),
              if (result.newPoints != null)
                _buildProgressStat(
                  context,
                  'Puntos ganados',
                  '+${result.newPoints}',
                  Icons.stars,
                ),
              _buildProgressStat(
                context,
                'Siguiente pista',
                '#${result.currentOrder + 1}',
                Icons.arrow_forward,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      ) {
    return Column(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorInfo(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.info_outline, color: Colors.red),
          const SizedBox(height: 8),
          Text(
            _getErrorAdvice(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (result.isValid && result.clue != null && onViewClue != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onViewClue,
                icon: const Icon(Icons.visibility),
                label: const Text('Ver pista completa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

          if (result.isValid && result.clue != null && onViewClue != null)
            const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onContinue ?? () => Navigator.of(context).pop(),
              icon: Icon(_getContinueIcon()),
              label: Text(_getContinueText()),
              style: ElevatedButton.styleFrom(
                backgroundColor: _getContinueColor(context),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 8),

          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // Helper para extraer texto de ubicación
  String _getLocationText(ClueLocation location) {
    // ClueLocation solo tiene latitude y longitude
    return 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
  }

  Color _getHeaderColor() {
    if (result.isValid && result.progressUpdated) return Colors.green;
    if (result.isValid) return Colors.blue;
    return Colors.red;
  }

  IconData _getHeaderIcon() {
    if (result.isValid && result.progressUpdated) return Icons.check_circle;
    if (result.isValid) return Icons.info;
    return Icons.error;
  }

  String _getHeaderTitle() {
    if (result.isValid && result.progressUpdated) return '¡Pista encontrada!';
    if (result.isValid) return 'Código válido';
    return 'Código inválido';
  }

  String _getErrorAdvice() {
    if (result.message.contains('orden')) {
      return 'Asegúrate de seguir el orden correcto de las pistas. Busca la pista anterior primero.';
    } else if (result.message.contains('completada')) {
      return 'Esta pista ya fue descubierta. Busca la siguiente pista en la secuencia.';
    } else {
      return 'Verifica que el código QR pertenezca a este juego y esté activo.';
    }
  }

  IconData _getContinueIcon() {
    if (result.isValid && result.progressUpdated) return Icons.arrow_forward;
    return Icons.refresh;
  }

  String _getContinueText() {
    if (result.isValid && result.progressUpdated) return 'Continuar jugando';
    return 'Intentar de nuevo';
  }

  Color _getContinueColor(BuildContext context) {
    if (result.isValid && result.progressUpdated) return Colors.green;
    return Theme.of(context).primaryColor;
  }

  static void show(
      BuildContext context,
      ClueValidationResult result, {
        VoidCallback? onContinue,
        VoidCallback? onViewClue,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => QRResultDialog(
        result: result,
        onContinue: onContinue,
        onViewClue: onViewClue,
      ),
    );
  }
}