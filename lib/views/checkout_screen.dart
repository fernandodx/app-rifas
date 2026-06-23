import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '../models/raffle.dart';
import '../models/promoter.dart';
import '../models/ticket.dart';
import '../services/firebase_service.dart';
import '../utils/image_helper.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/responsive_wrapper.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class CheckoutScreen extends StatefulWidget {
  final Raffle raffle;

  const CheckoutScreen({super.key, required this.raffle});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _screenshotController = ScreenshotController();
  final _phoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {"#": RegExp(r'[0-9]')},
  );
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _codigoVendedorController = TextEditingController();
  final _promoterSearchController = TextEditingController();
  late final ValueNotifier<String?> _selectedPromoterNotifier;

  bool _isLoading = false;
  List<int>? _purchasedNumbers;
  int _quantity = 1;
  String? _proofBase64;

  @override
  void initState() {
    super.initState();
    _selectedPromoterNotifier = ValueNotifier<String?>(
      _codigoVendedorController.text.isEmpty
          ? null
          : _codigoVendedorController.text,
    );
    _selectedPromoterNotifier.addListener(() {
      _codigoVendedorController.text = _selectedPromoterNotifier.value ?? '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _codigoVendedorController.dispose();
    _promoterSearchController.dispose();
    _selectedPromoterNotifier.dispose();
    super.dispose();
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Screenshot(
            controller: _screenshotController,
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 80),
                  const SizedBox(height: 16),
                  Text(
                    'Parabéns, ${_nameController.text}!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sua compra foi enviada para validação.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Seus Números da Sorte:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _purchasedNumbers!
                        .map(
                          (number) => Chip(
                            label: Text(
                              number.toString().padLeft(3, '0'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            backgroundColor: Colors.deepPurple.shade900,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  if (widget.raffle.descricaoSorteio.isNotEmpty) ...[
                    const Divider(height: 48),
                    const Text(
                      'Como será feito o sorteio:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.raffle.descricaoSorteio,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.share),
            label: const Text('Compartilhar/ Salvar Números da Sorte'),
            onPressed: () async {
              final imageBytes = await _screenshotController.capture();
              if (imageBytes != null) {
                await SharePlus.instance.share(
                  ShareParams(
                    files: [
                      XFile.fromData(
                        imageBytes,
                        mimeType: 'image/png',
                        name: 'sorteio.png',
                      ),
                    ],
                    fileNameOverrides: ['sorteio.png'],
                    text:
                        'Meus números da sorte na rifa ${widget.raffle.titulo}!',
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Voltar ao Início'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(
      context,
      listen: false,
    );
    final colorScheme = Theme.of(context).colorScheme;

    if (_purchasedNumbers != null) {
      return Scaffold(
        appBar: const CustomAppBar(title: 'Sucesso!'),
        body: _buildSuccessView(),
      );
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'Finalizar Compra'),
      body: ResponsiveWrapper(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(context, 'Dados do Comprador'),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nome Completo',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _whatsappController,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp',
                          prefixIcon: Icon(Icons.phone_iphone),
                        ),
                        inputFormatters: [_phoneMask],
                        keyboardType: TextInputType.phone,
                        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Endereço de Entrega',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                      ),
                      const SizedBox(height: 16),
                      if (widget.raffle.promotores != null &&
                          widget.raffle.promotores!.isNotEmpty) ...[
                        DropdownButtonFormField2<String>(
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Promotor (Opcional)',
                            prefixIcon: Icon(Icons.badge_outlined),
                            contentPadding: EdgeInsets.zero,
                          ),
                          valueListenable: _selectedPromoterNotifier,
                          items: [
                            const DropdownItem<String>(
                              value: null,
                              child: Text('Nenhum'),
                            ),
                            ...(() {
                              final sortedPromoters = List<Promoter>.from(
                                widget.raffle.promotores!,
                              );
                              sortedPromoters.sort(
                                (a, b) => a.nome.toLowerCase().compareTo(
                                  b.nome.toLowerCase(),
                                ),
                              );
                              return sortedPromoters.map((p) {
                                return DropdownItem<String>(
                                  value: p.id,
                                  child: Text(p.nome),
                                );
                              });
                            }()),
                          ],
                          onChanged: (value) {
                            _selectedPromoterNotifier.value = value;
                          },
                          dropdownStyleData: const DropdownStyleData(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(
                                Radius.circular(16),
                              ),
                            ),
                          ),
                          dropdownSearchData: DropdownSearchData(
                            searchController: _promoterSearchController,
                            searchBarWidgetHeight: 50,
                            searchBarWidget: Container(
                              height: 50,
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 4,
                                right: 8,
                                left: 8,
                              ),
                              child: TextFormField(
                                controller: _promoterSearchController,
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  hintText: 'Buscar por nome...',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            searchMatchFn: (item, searchValue) {
                              if (item.value == null) return true;
                              final promoterCode = item.value.toString();
                              final promoter = widget.raffle.promotores
                                  ?.firstWhere(
                                    (p) => p.id == promoterCode,
                                    orElse: () => Promoter(id: '', nome: ''),
                                  );
                              if (promoter == null || promoter.id.isEmpty) {
                                return false;
                              }
                              return promoter.nome.toLowerCase().contains(
                                    searchValue.toLowerCase(),
                                  ) ||
                                  promoter.id.toLowerCase().contains(
                                    searchValue.toLowerCase(),
                                  );
                            },
                          ),
                          onMenuStateChange: (isOpen) {
                            if (!isOpen) {
                              _promoterSearchController.clear();
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: 24),
                      _buildProminentQuantityAndTotal(colorScheme),
                      const SizedBox(height: 32),
                      _buildSectionTitle(context, 'Pagamento via PIX'),
                      const SizedBox(height: 16),
                      _buildPixCard(colorScheme),
                      const SizedBox(height: 32),
                      _buildSectionTitle(context, 'Comprovante de Pagamento'),
                      const SizedBox(height: 16),
                      _buildProofSection(colorScheme),
                      const SizedBox(height: 48),
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Regulamento'),
                                content: SingleChildScrollView(
                                  child: Text(widget.raffle.regulamento),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Fechar'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.description_outlined),
                          label: const Text(
                            'Ver Regulamento Completo',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => _processPurchase(firebaseService),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Confirmar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => context.push(
                            '/ranking/${widget.raffle.id}',
                            extra: widget.raffle,
                          ),
                          icon: const Icon(
                            Icons.emoji_events,
                            color: Colors.amber,
                          ),
                          label: const Text(
                            'Ver Ranking de Promotores',
                            style: TextStyle(color: Colors.amber),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildProminentQuantityAndTotal(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Text(
            'Escolha a quantidade de cotas',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRoundButton(
                Icons.remove,
                () => setState(
                  () => _quantity = _quantity > 1 ? _quantity - 1 : 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  '$_quantity',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              _buildRoundButton(Icons.add, () => setState(() => _quantity++)),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Valor Total:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'R\$ ${(_quantity * widget.raffle.valorCota).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoundButton(IconData icon, VoidCallback onPressed) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.primary,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: colorScheme.onPrimary),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildQuantitySelector(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 18),
            onPressed: () =>
                setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
          ),
          Text(
            '$_quantity',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 18),
            onPressed: () => setState(() => _quantity++),
          ),
        ],
      ),
    );
  }

  Widget _buildPixCard(ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  ImageHelper.decodeBase64Image(widget.raffle.pixBase64),
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Escaneie o QR Code ou copie a chave abaixo:',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSecondaryContainer,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.onSecondaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      widget.raffle.chavePix,
                      style: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Copiar Chave',
                    icon: Icon(
                      Icons.copy,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: widget.raffle.chavePix),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Chave PIX copiada para a área de transferência!',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.raffle.chavePix),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Chave PIX copiada para a área de transferência!',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text(
                  'Copiar Chave PIX',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProofSection(ColorScheme colorScheme) {
    return Center(
      child: Column(
        children: [
          if (_proofBase64 != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  ImageHelper.decodeBase64Image(_proofBase64!),
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () async {
              final img = await ImageHelper.pickAndCompressImage();
              if (img != null) setState(() => _proofBase64 = img);
            },
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(
              _proofBase64 == null
                  ? 'Anexar Comprovante'
                  : 'Trocar Comprovante',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(200, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPurchase(FirebaseService firebaseService) async {
    if (_formKey.currentState!.validate() && _proofBase64 != null) {
      setState(() => _isLoading = true);
      try {
        final ticket = Ticket(
          id: '',
          nome: _nameController.text,
          whatsapp: _whatsappController.text,
          endereco: _addressController.text,
          quantidade: _quantity,
          comprovanteBase64: _proofBase64!,
          numeros: [],
          codigoPromotor: _codigoVendedorController.text.trim(),
        );
        final numbers = await firebaseService.purchaseTicket(
          widget.raffle.id,
          ticket,
        );
        setState(() {
          _purchasedNumbers = numbers;
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao finalizar compra: $e')),
          );
        }
      }
    } else if (_proofBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, anexe o comprovante.')),
      );
    }
  }
}
