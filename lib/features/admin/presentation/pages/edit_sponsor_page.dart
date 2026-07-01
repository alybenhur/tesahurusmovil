// lib/features/admin/presentation/pages/edit_sponsor_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sponsor_provider.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/constants/app_constants.dart';

class EditSponsorPage extends StatefulWidget {
  final Sponsor sponsor;

  const EditSponsorPage({
    Key? key,
    required this.sponsor,
  }) : super(key: key);

  @override
  State<EditSponsorPage> createState() => _EditSponsorPageState();
}

class _EditSponsorPageState extends State<EditSponsorPage> {
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  late final TextEditingController _nitController;
  late final TextEditingController _nombreEmpresaController;
  late final TextEditingController _representanteLegalController;
  late final TextEditingController _celularController;
  late final TextEditingController _correoController;
  late final TextEditingController _logoController;

  // Estados locales
  bool _isCheckingNit = false;
  String? _nitError;
  bool _hasChanges = false;

  // Valores originales para detectar cambios
  late final String _originalNit;
  late final String _originalNombreEmpresa;
  late final String _originalRepresentanteLegal;
  late final String _originalCelular;
  late final String _originalCorreo;
  late final String _originalLogo;

  @override
  void initState() {
    super.initState();

    // Inicializar controladores con datos del sponsor
    _nitController = TextEditingController(text: widget.sponsor.nit);
    _nombreEmpresaController = TextEditingController(text: widget.sponsor.nombreEmpresa);
    _representanteLegalController = TextEditingController(text: widget.sponsor.representanteLegal);
    _celularController = TextEditingController(text: widget.sponsor.celular);
    _correoController = TextEditingController(text: widget.sponsor.correo);
    _logoController = TextEditingController(text: widget.sponsor.logo);

    // Guardar valores originales
    _originalNit = widget.sponsor.nit;
    _originalNombreEmpresa = widget.sponsor.nombreEmpresa;
    _originalRepresentanteLegal = widget.sponsor.representanteLegal;
    _originalCelular = widget.sponsor.celular;
    _originalCorreo = widget.sponsor.correo;
    _originalLogo = widget.sponsor.logo;

    // Detectar cambios en todos los campos
    _nitController.addListener(_detectChanges);
    _nombreEmpresaController.addListener(_detectChanges);
    _representanteLegalController.addListener(_detectChanges);
    _celularController.addListener(_detectChanges);
    _correoController.addListener(_detectChanges);
    _logoController.addListener(_detectChanges);
  }

  @override
  void dispose() {
    _nitController.dispose();
    _nombreEmpresaController.dispose();
    _representanteLegalController.dispose();
    _celularController.dispose();
    _correoController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  void _detectChanges() {
    final hasChanges = _nitController.text != _originalNit ||
        _nombreEmpresaController.text != _originalNombreEmpresa ||
        _representanteLegalController.text != _originalRepresentanteLegal ||
        _celularController.text != _originalCelular ||
        _correoController.text != _originalCorreo ||
        _logoController.text != _originalLogo;

    if (hasChanges != _hasChanges) {
      setState(() {
        _hasChanges = hasChanges;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Editar Sponsor'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (_hasChanges)
              IconButton(
                icon: const Icon(Icons.restore),
                onPressed: _resetToOriginalValues,
                tooltip: 'Restaurar valores originales',
              ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.1),
                Colors.white,
              ],
              stops: const [0.0, 0.3],
            ),
          ),
          child: SafeArea(
            child: Consumer<SponsorProvider>(
              builder: (context, sponsorProvider, child) {
                return Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Header info con datos del sponsor
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Row(
                          children: [
                            // Logo actual
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue[300]!),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  widget.sponsor.logo,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[100],
                                      child: Icon(
                                        Icons.business,
                                        color: Colors.grey[400],
                                        size: 25,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.sponsor.nombreEmpresa,
                                    style: TextStyle(
                                      color: Colors.blue[700],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'NIT: ${widget.sponsor.nit}',
                                    style: TextStyle(
                                      color: Colors.blue[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_hasChanges) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Modificado',
                                  style: TextStyle(
                                    color: Colors.orange[800],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Formulario scrolleable
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildFormCard([
                                _buildNitField(),
                                const SizedBox(height: 16),
                                _buildNombreEmpresaField(),
                                const SizedBox(height: 16),
                                _buildRepresentanteLegalField(),
                              ]),

                              const SizedBox(height: 16),

                              _buildFormCard([
                                _buildCelularField(),
                                const SizedBox(height: 16),
                                _buildCorreoField(),
                              ]),

                              const SizedBox(height: 16),

                              _buildFormCard([
                                _buildLogoField(),
                              ]),

                              const SizedBox(height: 24),

                              // Error message
                              if (sponsorProvider.hasError) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.red[200]!),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.error, color: Colors.red[600]),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          sponsorProvider.errorMessage!,
                                          style: TextStyle(color: Colors.red[600]),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Botones de acción
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: sponsorProvider.isUpdating ? null : () {
                                        _handleCancel();
                                      },
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Cancelar'),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 2,
                                    child: ElevatedButton(
                                      onPressed: (sponsorProvider.isUpdating || _isCheckingNit || !_hasChanges)
                                          ? null
                                          : _handleUpdateSponsor,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _hasChanges
                                            ? AppConstants.primaryColor
                                            : Colors.grey[400],
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: sponsorProvider.isUpdating
                                          ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(Colors.white),
                                        ),
                                      )
                                          : Text(
                                        _hasChanges ? 'Actualizar Sponsor' : 'Sin Cambios',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildNitField() {
    return TextFormField(
      controller: _nitController,
      decoration: InputDecoration(
        labelText: 'NIT *',
        hintText: 'Ej: 12345678-9',
        prefixIcon: const Icon(Icons.business_center),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        errorText: _nitError,
        helperText: 'Formato: 8-15 dígitos, guión y dígito verificador',
      ),
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      validator: SponsorValidation.validateNit,
      onChanged: _onNitChanged,
    );
  }

  Widget _buildNombreEmpresaField() {
    return TextFormField(
      controller: _nombreEmpresaController,
      decoration: InputDecoration(
        labelText: 'Nombre de la Empresa *',
        hintText: 'Ej: Empresa ABC S.A.S.',
        prefixIcon: const Icon(Icons.business),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Máximo 200 caracteres',
      ),
      textInputAction: TextInputAction.next,
      maxLength: 200,
      validator: SponsorValidation.validateNombreEmpresa,
    );
  }

  Widget _buildRepresentanteLegalField() {
    return TextFormField(
      controller: _representanteLegalController,
      decoration: InputDecoration(
        labelText: 'Representante Legal *',
        hintText: 'Ej: Juan Pérez',
        prefixIcon: const Icon(Icons.person),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Máximo 100 caracteres',
      ),
      textInputAction: TextInputAction.next,
      maxLength: 100,
      validator: SponsorValidation.validateRepresentanteLegal,
    );
  }

  Widget _buildCelularField() {
    return TextFormField(
      controller: _celularController,
      decoration: InputDecoration(
        labelText: 'Celular *',
        hintText: 'Ej: +57 300 123 4567 o 3001234567',
        prefixIcon: const Icon(Icons.phone),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Formato colombiano: +57 3XXXXXXXXX',
      ),
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      validator: SponsorValidation.validateCelular,
    );
  }

  Widget _buildCorreoField() {
    return TextFormField(
      controller: _correoController,
      decoration: InputDecoration(
        labelText: 'Correo Electrónico *',
        hintText: 'Ej: contacto@empresa.com',
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      validator: SponsorValidation.validateCorreo,
    );
  }

  Widget _buildLogoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _logoController,
          decoration: InputDecoration(
            labelText: 'URL del Logo *',
            hintText: 'Ej: https://empresa.com/logo.png',
            prefixIcon: const Icon(Icons.image),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            suffixIcon: _logoController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.preview),
              onPressed: _previewLogo,
              tooltip: 'Vista previa',
            )
                : null,
          ),
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          validator: SponsorValidation.validateLogo,
          onChanged: (value) {
            setState(() {}); // Para mostrar/ocultar botón de vista previa
          },
        ),

        // Vista previa del logo
        if (_logoController.text.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      _logoController.text,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[100],
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.grey[400],
                            size: 30,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[100],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Vista previa del nuevo logo',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      if (_logoController.text != _originalLogo) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Cambio detectado',
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // Métodos de eventos
  void _onNitChanged(String value) {
    // Limpiar error de NIT al cambiar
    if (_nitError != null) {
      setState(() {
        _nitError = null;
      });
    }

    // Solo validar si el NIT cambió del original
    if (value != _originalNit && value.length >= 8) {
      _debounceNitValidation(value);
    }
  }

  void _debounceNitValidation(String nit) async {
    // Esperar un poco antes de validar
    await Future.delayed(const Duration(milliseconds: 500));

    // Verificar que el NIT aún sea el mismo
    if (_nitController.text == nit && mounted) {
      _checkNitExists(nit);
    }
  }

  Future<void> _checkNitExists(String nit) async {
    final validation = SponsorValidation.validateNit(nit);
    if (validation != null) return; // NIT inválido, no verificar

    setState(() {
      _isCheckingNit = true;
    });

    try {
      final sponsorProvider = context.read<SponsorProvider>();
      // Excluir el ID del sponsor actual de la verificación
      final exists = await sponsorProvider.checkNitExists(nit, excludeId: widget.sponsor.id);

      if (mounted) {
        setState(() {
          _nitError = exists ? 'Este NIT ya está registrado por otro sponsor' : null;
        });
      }
    } catch (e) {
      debugPrint('Error checking NIT: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingNit = false;
        });
      }
    }
  }

  void _previewLogo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vista Previa del Logo'),
        content: SizedBox(
          width: 200,
          height: 200,
          child: Image.network(
            _logoController.text,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No se pudo cargar la imagen',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _resetToOriginalValues() {
    setState(() {
      _nitController.text = _originalNit;
      _nombreEmpresaController.text = _originalNombreEmpresa;
      _representanteLegalController.text = _originalRepresentanteLegal;
      _celularController.text = _originalCelular;
      _correoController.text = _originalCorreo;
      _logoController.text = _originalLogo;
      _nitError = null;
    });

    CustomSnackBar.showInfo(
      context,
      'Valores restaurados a los originales',
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Descartar cambios?'),
        content: const Text(
          'Tienes cambios sin guardar. ¿Estás seguro de que quieres salir sin guardar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  void _handleCancel() {
    if (_hasChanges) {
      _onWillPop().then((shouldPop) {
        if (shouldPop) {
          Navigator.of(context).pop();
        }
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleUpdateSponsor() async {
    // Limpiar errores previos
    final sponsorProvider = context.read<SponsorProvider>();
    sponsorProvider.clearError();

    // Validar formulario
    if (!_formKey.currentState!.validate()) {
      CustomSnackBar.showError(
        context,
        'Por favor corrige los errores en el formulario',
      );
      return;
    }

    // Verificar error de NIT
    if (_nitError != null) {
      CustomSnackBar.showError(
        context,
        'El NIT ingresado ya existe',
      );
      return;
    }

    // Crear request solo con campos que cambiaron
    final request = UpdateSponsorRequest(
      nit: _nitController.text.trim() != _originalNit ? _nitController.text.trim() : null,
      nombreEmpresa: _nombreEmpresaController.text.trim() != _originalNombreEmpresa ? _nombreEmpresaController.text.trim() : null,
      representanteLegal: _representanteLegalController.text.trim() != _originalRepresentanteLegal ? _representanteLegalController.text.trim() : null,
      celular: _celularController.text.trim() != _originalCelular ? _celularController.text.trim() : null,
      correo: _correoController.text.trim() != _originalCorreo ? _correoController.text.trim() : null,
      logo: _logoController.text.trim() != _originalLogo ? _logoController.text.trim() : null,
    );

    // Enviar al provider
    final success = await sponsorProvider.updateSponsor(widget.sponsor.id!, request);

    if (mounted) {
      if (success) {
        // Retornar el sponsor actualizado
        final updatedSponsor = sponsorProvider.getSponsorById(widget.sponsor.id!);
        Navigator.of(context).pop(updatedSponsor);
      } else {
        CustomSnackBar.showError(
          context,
          sponsorProvider.errorMessage ?? 'Error al actualizar el sponsor',
        );
      }
    }
  }
}