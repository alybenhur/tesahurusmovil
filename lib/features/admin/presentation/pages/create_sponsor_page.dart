// lib/features/admin/presentation/pages/create_sponsor_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sponsor_provider.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/constants/app_constants.dart';

class CreateSponsorPage extends StatefulWidget {
  final Sponsor? sponsorToDuplicate;

  const CreateSponsorPage({
    Key? key,
    this.sponsorToDuplicate,
  }) : super(key: key);

  @override
  State<CreateSponsorPage> createState() => _CreateSponsorPageState();
}

class _CreateSponsorPageState extends State<CreateSponsorPage> {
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

  @override
  void initState() {
    super.initState();

    // Inicializar controladores
    _nitController = TextEditingController();
    _nombreEmpresaController = TextEditingController();
    _representanteLegalController = TextEditingController();
    _celularController = TextEditingController();
    _correoController = TextEditingController();
    _logoController = TextEditingController();

    // Si hay un sponsor para duplicar, prellenar campos
    if (widget.sponsorToDuplicate != null) {
      _prefillFromSponsor(widget.sponsorToDuplicate!);
    }
  }

  void _prefillFromSponsor(Sponsor sponsor) {
    // No duplicar el NIT para evitar conflictos
    _nitController.text = '';
    _nombreEmpresaController.text = '${sponsor.nombreEmpresa} (Copia)';
    _representanteLegalController.text = sponsor.representanteLegal;
    _celularController.text = sponsor.celular;
    _correoController.text = '';  // No duplicar email
    _logoController.text = sponsor.logo;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.sponsorToDuplicate != null
                ? 'Duplicar Sponsor'
                : 'Crear Sponsor'
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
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
                    // Header info
                    if (widget.sponsorToDuplicate != null) ...[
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
                            Icon(Icons.info, color: Colors.blue[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Duplicando sponsor "${widget.sponsorToDuplicate!.nombreEmpresa}". Ajusta los campos necesarios.',
                                style: TextStyle(color: Colors.blue[700]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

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
                                    onPressed: sponsorProvider.isCreating ? null : () {
                                      Navigator.of(context).pop();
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
                                    onPressed: (sponsorProvider.isCreating || _isCheckingNit)
                                        ? null
                                        : _handleCreateSponsor,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppConstants.primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: sponsorProvider.isCreating
                                        ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation(Colors.white),
                                      ),
                                    )
                                        : Text(
                                      widget.sponsorToDuplicate != null
                                          ? 'Duplicar Sponsor'
                                          : 'Crear Sponsor',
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
                const Expanded(
                  child: Text(
                    'Vista previa del logo',
                    style: TextStyle(color: Colors.grey),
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

    // Validar NIT después de un pequeño delay para evitar muchas llamadas
    if (value.length >= 8) {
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
      final exists = await sponsorProvider.checkNitExists(nit);

      if (mounted) {
        setState(() {
          _nitError = exists ? 'Este NIT ya está registrado' : null;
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

  Future<void> _handleCreateSponsor() async {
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

    // Crear request
    final request = CreateSponsorRequest(
      nit: _nitController.text.trim(),
      nombreEmpresa: _nombreEmpresaController.text.trim(),
      representanteLegal: _representanteLegalController.text.trim(),
      celular: _celularController.text.trim(),
      correo: _correoController.text.trim(),
      logo: _logoController.text.trim(),
    );

    // Enviar al provider
    final success = await sponsorProvider.createSponsor(request);

    if (mounted) {
      if (success) {
        // Retornar el sponsor creado (obtener el último de la lista)
        final newSponsor = sponsorProvider.sponsors.isNotEmpty
            ? sponsorProvider.sponsors.last
            : null;

        Navigator.of(context).pop(newSponsor);
      } else {
        CustomSnackBar.showError(
          context,
          sponsorProvider.errorMessage ?? 'Error al crear el sponsor',
        );
      }
    }
  }
}