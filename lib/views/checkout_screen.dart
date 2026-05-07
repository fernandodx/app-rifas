import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../services/firebase_service.dart';
import '../utils/image_helper.dart';
import '../widgets/custom_app_bar.dart';

class CheckoutScreen extends StatefulWidget {
  final Raffle raffle;

  const CheckoutScreen({super.key, required this.raffle});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _codigoVendedorController = TextEditingController();
  final _phoneMask = MaskTextInputFormatter(mask: '(##) #####-####', filter: {"#": RegExp(r'[0-9]')});
  final _screenshotController = ScreenshotController();
  
  int _quantity = 1;
  String? _proofBase64;
  bool _isLoading = false;
  List<int>? _purchasedNumbers;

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
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text('Sua compra foi enviada para validação.', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  const Text('Seus Números da Sorte:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _purchasedNumbers!.map((number) => Chip(
                      label: Text(number.toString().padLeft(3, '0'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      backgroundColor: Colors.amber.shade200,
                    )).toList(),
                  ),
                  if (widget.raffle.descricaoSorteio.isNotEmpty) ...[
                    const Divider(height: 48),
                    const Text('Como será feito o sorteio:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(widget.raffle.descricaoSorteio, textAlign: TextAlign.center),
                  ]
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.share),
            label: const Text('Compartilhar Imagem'),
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
                    text: 'Meus números da sorte na rifa ${widget.raffle.titulo}!',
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
    final firebaseService = Provider.of<FirebaseService>(context, listen: false);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Checkout'),
      body: _purchasedNumbers != null
          ? _buildSuccessView()
          : _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(labelText: 'Nome'),
                            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                          ),
                          TextFormField(
                            controller: _whatsappController,
                            decoration: const InputDecoration(labelText: 'WhatsApp'),
                            inputFormatters: [_phoneMask],
                            keyboardType: TextInputType.phone,
                            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                          ),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(labelText: 'Endereço'),
                            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                          ),
                          TextFormField(
                            controller: _codigoVendedorController,
                            decoration: const InputDecoration(
                              labelText: 'Código do Vendedor (Opcional)',
                              hintText: 'Apenas números',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                              ),
                              Text('$_quantity', style: const TextStyle(fontSize: 20)),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => setState(() => _quantity++),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total: R\$ ${(_quantity * widget.raffle.valorCota).toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          const SizedBox(height: 24),
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  Text('Pagamento via PIX', style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 16),
                                  if (widget.raffle.pixBase64.isNotEmpty)
                                    Image.memory(
                                      ImageHelper.decodeBase64Image(widget.raffle.pixBase64),
                                      height: 200,
                                      fit: BoxFit.contain,
                                    ),
                                  const SizedBox(height: 16),
                                  if (widget.raffle.chavePix.isNotEmpty)
                                    SelectableText(
                                      'Chave PIX: ${widget.raffle.chavePix}', 
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                                    ),
                                  const Divider(height: 32),
                                  const Text('Após realizar o pagamento, envie o comprovante abaixo:', textAlign: TextAlign.center),
                                  const SizedBox(height: 16),
                                  if (_proofBase64 != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 16.0),
                                      child: Image.memory(ImageHelper.decodeBase64Image(_proofBase64!), height: 150),
                                    ),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.upload_file),
                                    onPressed: () async {
                                      final image = await ImageHelper.pickAndCompressImage();
                                      if (image != null) {
                                        setState(() {
                                          _proofBase64 = image;
                                        });
                                      }
                                    },
                                    label: const Text('Anexar Comprovante'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (widget.raffle.regulamento.isNotEmpty) ...[
                            TextButton.icon(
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
                              icon: const Icon(Icons.info_outline),
                              label: const Text('Ver Regulamento', style: TextStyle(decoration: TextDecoration.underline)),
                            ),
                            const SizedBox(height: 16),
                          ],
                          ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate() && _proofBase64 != null) {
                                setState(() {
                                  _isLoading = true;
                                });
                                try {
                                  final ticket = Ticket(
                                    id: '',
                                    nome: _nameController.text,
                                    whatsapp: _whatsappController.text,
                                    endereco: _addressController.text,
                                    quantidade: _quantity,
                                    comprovanteBase64: _proofBase64!,
                                    numeros: [], // Serão gerados no backend
                                    codigoVendedor: _codigoVendedorController.text.trim(),
                                  );
                                  final numbers = await firebaseService.purchaseTicket(widget.raffle.id, ticket);
                                  setState(() {
                                    _purchasedNumbers = numbers;
                                    _isLoading = false;
                                  });
                                } catch (e) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                  if (context.mounted) {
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
                            },
                            child: const Text('Finalizar Compra'),
                          ),
                          const SizedBox(height: 20),
                          TextButton.icon(
                            onPressed: () => context.push('/ranking/${widget.raffle.id}', extra: widget.raffle),
                            icon: const Icon(Icons.emoji_events, color: Colors.amber),
                            label: const Text('Ver Ranking de Vendedores', style: TextStyle(color: Colors.amber)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
