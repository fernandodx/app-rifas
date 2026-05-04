import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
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
  int _quantity = 1;
  String? _proofBase64;

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context, listen: false);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Checkout'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: (value) =>
                      value!.isEmpty ? 'Campo obrigatório' : null,
                ),
                TextFormField(
                  controller: _whatsappController,
                  decoration: const InputDecoration(labelText: 'WhatsApp'),
                  validator: (value) =>
                      value!.isEmpty ? 'Campo obrigatório' : null,
                ),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Endereço'),
                  validator: (value) =>
                      value!.isEmpty ? 'Campo obrigatório' : null,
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
                const SizedBox(height: 16),
                if (_proofBase64 != null)
                  Image.memory(ImageHelper.decodeBase64Image(_proofBase64!)),
                ElevatedButton(
                  onPressed: () async {
                    final image = await ImageHelper.pickAndCompressImage();
                    if (image != null) {
                      setState(() {
                        _proofBase64 = image;
                      });
                    }
                  },
                  child: const Text('Enviar Comprovante'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate() && _proofBase64 != null) {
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
                      firebaseService.purchaseTicket(widget.raffle.id, ticket);
                      context.pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Compra enviada para validação!')),
                      );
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
