import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../utils/image_helper.dart';
import '../stores/raffle_store.dart';
import '../widgets/custom_app_bar.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Painel do Admin'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              AddRaffleForm(),
              const SizedBox(height: 20),
              Text('Validar Pagamentos', style: Theme.of(context).textTheme.titleLarge),
              ValidatePayments(),
              const SizedBox(height: 20),
               Text('Realizar Sorteio', style: Theme.of(context).textTheme.titleLarge),
              DrawWinner(),
            ],
          ),
        ),
      ),
    );
  }
}

class AddRaffleForm extends StatefulWidget {
  const AddRaffleForm({super.key});

  @override
  AddRaffleFormState createState() => AddRaffleFormState();
}

class AddRaffleFormState extends State<AddRaffleForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _premiacaoController = TextEditingController();
  final _cotaController = TextEditingController();
  final CurrencyTextInputFormatter _formatter = CurrencyTextInputFormatter.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  String? _raffleImageBase64;
  String? _pixImageBase64;
  String? _imageError;
  DateTime? _dataSorteio;

  @override
  Widget build(BuildContext context) {
    final raffleStore = Provider.of<RaffleStore>(context, listen: false);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Adicionar Nova Rifa', style: Theme.of(context).textTheme.titleLarge),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _slugController,
            decoration: const InputDecoration(labelText: 'Slug'),
            validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Descrição'),
            validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
            maxLines: 3,
          ),
          TextFormField(
            controller: _premiacaoController,
            decoration: const InputDecoration(labelText: 'Premiação'),
            validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now().add(const Duration(days: 7)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                setState(() {
                  _dataSorteio = picked;
                });
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Data do Sorteio',
                border: OutlineInputBorder(),
              ),
              child: Text(
                _dataSorteio == null
                    ? 'Selecione a data do sorteio'
                    : '${_dataSorteio!.day.toString().padLeft(2, '0')}/${_dataSorteio!.month.toString().padLeft(2, '0')}/${_dataSorteio!.year}',
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _cotaController,
            decoration: const InputDecoration(labelText: 'Valor da Cota'),
            keyboardType: TextInputType.number,
            inputFormatters: [_formatter],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Campo obrigatório';
              if (_formatter.getUnformattedValue() <= 0) return 'Valor deve ser maior que zero';
              return null;
            },
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.image),
                  onPressed: () async {
                    final image = await ImageHelper.pickAndCompressImage();
                    if (image != null) {
                      setState(() {
                        _raffleImageBase64 = image;
                        _imageError = null;
                      });
                    }
                  },
                  label: const Text('Foto do Prêmio'),
                ),
              ),
              if (_raffleImageBase64 != null)
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      ImageHelper.decodeBase64Image(_raffleImageBase64!),
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.qr_code),
                  onPressed: () async {
                    final image = await ImageHelper.pickAndCompressImage();
                    if (image != null) {
                      setState(() {
                        _pixImageBase64 = image;
                        _imageError = null;
                      });
                    }
                  },
                  label: const Text('QR Code do PIX'),
                ),
              ),
              if (_pixImageBase64 != null)
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      ImageHelper.decodeBase64Image(_pixImageBase64!),
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
            ],
          ),
          if (_imageError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(_imageError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                bool hasImageError = false;
                if (_raffleImageBase64 == null || _pixImageBase64 == null) {
                  setState(() {
                    _imageError = 'Por favor, adicione a foto do prêmio e o QR Code do PIX.';
                  });
                  hasImageError = true;
                }
                
                if (_dataSorteio == null) {
                  setState(() {
                    _imageError = 'A data do sorteio é obrigatória.';
                  });
                  hasImageError = true;
                }

                if (_formKey.currentState!.validate() && !hasImageError) {
                  final raffle = Raffle(
                    id: '',
                    titulo: _titleController.text,
                    slug: _slugController.text,
                    descricao: _descriptionController.text,
                    premiacao: _premiacaoController.text,
                    dataSorteio: _dataSorteio!,
                    valorCota: _formatter.getUnformattedValue().toDouble(),
                    fotoBase64: _raffleImageBase64!,
                    pixBase64: _pixImageBase64!,
                  );
                  raffleStore.addRaffle(raffle);
                  
                  setState(() {
                    _raffleImageBase64 = null;
                    _pixImageBase64 = null;
                    _dataSorteio = null;
                  });
                  _formKey.currentState!.reset();
                  _cotaController.clear();
                  _premiacaoController.clear();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rifa salva com sucesso!')),
                  );
                } else if (!hasImageError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor, corrija os erros no formulário.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Salvar Rifa'),
            ),
          ),
        ],
      ),
    );
  }
}

class ValidatePayments extends StatelessWidget {
  const ValidatePayments({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);

    return StreamBuilder<List<Raffle>>(
      stream: firebaseService.getRaffles(),
      builder: (context, raffleSnapshot) {
        if (!raffleSnapshot.hasData) return const CircularProgressIndicator();

        return Column(
          children: raffleSnapshot.data!.map((raffle) {
            return StreamBuilder<List<Ticket>>(
              stream: firebaseService.getTickets(raffle.id),
              builder: (context, ticketSnapshot) {
                if (!ticketSnapshot.hasData) return Container();

                final unpaidTickets = ticketSnapshot.data!.where((t) => !t.pago).toList();

                if (unpaidTickets.isEmpty) return Container();

                return ExpansionTile(
                  title: Text('${raffle.titulo} - Pagamentos Pendentes'),
                  children: unpaidTickets.map((ticket) {
                    return ListTile(
                      title: Text(ticket.nome),
                      subtitle: Text('Whatsapp: ${ticket.whatsapp}'),
                      trailing: ElevatedButton(
                        onPressed: () => firebaseService.validatePayment(raffle.id, ticket.id),
                        child: const Text('Validar'),
                      ),
                      onTap: () {
                        // Show proof of payment
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            content: Image.memory(
                              ImageHelper.decodeBase64Image(ticket.comprovanteBase64),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }
}


class DrawWinner extends StatelessWidget {
  const DrawWinner({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);

    return StreamBuilder<List<Raffle>>(
      stream: firebaseService.getRaffles(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        return Column(
          children: snapshot.data!.where((r) => r.status == 'aberta').map((raffle) {
            return ListTile(
              title: Text(raffle.titulo),
              trailing: ElevatedButton(
                onPressed: () => firebaseService.drawWinner(raffle.id),
                child: const Text('Sortear'),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
