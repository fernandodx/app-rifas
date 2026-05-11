import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../utils/image_helper.dart';
import '../stores/raffle_store.dart';
import '../widgets/custom_app_bar.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:go_router/go_router.dart';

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
              Text(
                'Vendas Realizadas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ViewSales(),
              const SizedBox(height: 20),
              Text(
                'Realizar Sorteio',
                style: Theme.of(context).textTheme.titleLarge,
              ),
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

class _PrizeFormData {
  TextEditingController descriptionController = TextEditingController();
  String? imageBase64;
}

class AddRaffleFormState extends State<AddRaffleForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _regulamentoController = TextEditingController();
  final _descricaoSorteioController = TextEditingController();
  final _chavePixController = TextEditingController();
  final _cotaController = TextEditingController();
  final CurrencyTextInputFormatter _formatter =
      CurrencyTextInputFormatter.currency(
        locale: 'pt_BR',
        symbol: 'R\$',
        decimalDigits: 2,
      );

  final List<_PrizeFormData> _prizes = [_PrizeFormData()];
  String? _pixImageBase64;
  String? _imageError;
  DateTime? _dataSorteio;

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _regulamentoController.dispose();
    _descricaoSorteioController.dispose();
    _chavePixController.dispose();
    _cotaController.dispose();
    for (var p in _prizes) {
      p.descriptionController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final raffleStore = Provider.of<RaffleStore>(context, listen: false);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Adicionar Nova Rifa',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _slugController,
            decoration: const InputDecoration(labelText: 'Url-Amigavel'),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Descrição Curta'),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
            maxLines: 3,
          ),
          TextFormField(
            controller: _regulamentoController,
            decoration: const InputDecoration(labelText: 'Regulamento'),
            maxLength: 4000,
            maxLines: null,
          ),
          TextFormField(
            controller: _descricaoSorteioController,
            decoration: const InputDecoration(
              labelText: 'Descrição do Sorteio (Como será feito)',
            ),
            maxLines: 2,
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          const SizedBox(height: 20),
          Text('Premiações', style: Theme.of(context).textTheme.titleMedium),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _prizes.length,
            itemBuilder: (context, index) {
              final prize = _prizes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${index + 1}º Prêmio',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (index > 0)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _prizes.removeAt(index);
                                });
                              },
                            ),
                        ],
                      ),
                      TextFormField(
                        controller: prize.descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Descrição do Prêmio',
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.image),
                              onPressed: () async {
                                final image =
                                    await ImageHelper.pickAndCompressImage();
                                if (image != null) {
                                  setState(() {
                                    prize.imageBase64 = image;
                                  });
                                }
                              },
                              label: const Text('Foto do Prêmio'),
                            ),
                          ),
                          if (prize.imageBase64 != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  ImageHelper.decodeBase64Image(
                                    prize.imageBase64!,
                                  ),
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            onPressed: () {
              setState(() {
                _prizes.add(_PrizeFormData());
              });
            },
            label: const Text('Adicionar Prêmio'),
          ),
          const SizedBox(height: 20),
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
              if (_formatter.getUnformattedValue() <= 0)
                return 'Valor deve ser maior que zero';
              return null;
            },
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: _chavePixController,
            decoration: const InputDecoration(labelText: 'Chave PIX'),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
          const SizedBox(height: 15),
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
              child: Text(
                _imageError!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                bool hasImageError = false;

                // Validate prizes images
                for (var i = 0; i < _prizes.length; i++) {
                  if (_prizes[i].imageBase64 == null) {
                    setState(() {
                      _imageError =
                          'Por favor, adicione a foto para o ${i + 1}º prêmio.';
                    });
                    hasImageError = true;
                    break;
                  }
                }

                if (!hasImageError && _pixImageBase64 == null) {
                  setState(() {
                    _imageError = 'Por favor, adicione o QR Code do PIX.';
                  });
                  hasImageError = true;
                }

                if (!hasImageError && _dataSorteio == null) {
                  setState(() {
                    _imageError = 'A data do sorteio é obrigatória.';
                  });
                  hasImageError = true;
                }

                if (_formKey.currentState!.validate() && !hasImageError) {
                  List<Prize> parsedPrizes = [];
                  for (var i = 0; i < _prizes.length; i++) {
                    parsedPrizes.add(
                      Prize(
                        colocacao: i + 1,
                        descricao: _prizes[i].descriptionController.text,
                        fotoBase64: _prizes[i].imageBase64!,
                      ),
                    );
                  }

                  final raffle = Raffle(
                    id: '',
                    titulo: _titleController.text,
                    slug: _slugController.text,
                    descricao: _descriptionController.text,
                    regulamento: _regulamentoController.text,
                    descricaoSorteio: _descricaoSorteioController.text,
                    prizes: parsedPrizes,
                    dataSorteio: _dataSorteio!,
                    valorCota: _formatter.getUnformattedValue().toDouble(),
                    fotoBase64: parsedPrizes
                        .first
                        .fotoBase64, // Usa a foto do 1o prêmio
                    pixBase64: _pixImageBase64!,
                    chavePix: _chavePixController.text,
                  );
                  raffleStore.addRaffle(raffle);

                  setState(() {
                    _prizes.clear();
                    _prizes.add(_PrizeFormData());
                    _pixImageBase64 = null;
                    _dataSorteio = null;
                    _imageError = null;
                  });
                  _formKey.currentState!.reset();
                  _regulamentoController.clear();
                  _descricaoSorteioController.clear();
                  _chavePixController.clear();
                  _cotaController.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rifa salva com sucesso!')),
                  );
                } else if (!hasImageError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Por favor, corrija os erros no formulário.',
                      ),
                    ),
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

class ViewSales extends StatelessWidget {
  const ViewSales({super.key});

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

                final tickets = ticketSnapshot.data!;

                if (tickets.isEmpty) return Container();

                return ExpansionTile(
                  title: Text('${raffle.titulo} - ${tickets.length} venda(s)'),
                  children: tickets.map((ticket) {
                    return ListTile(
                      title: Text(
                        '${ticket.nome} (${ticket.quantidade} cotas)',
                      ),
                      subtitle: Text('Whatsapp: ${ticket.whatsapp}'),
                      trailing: const Icon(Icons.receipt),
                      onTap: () {
                        // Show proof of payment
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            content: Image.memory(
                              ImageHelper.decodeBase64Image(
                                ticket.comprovanteBase64,
                              ),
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
          children: snapshot.data!.where((r) => r.status == 'aberta').map((
            raffle,
          ) {
            return ListTile(
              title: Text(raffle.titulo),
              trailing: ElevatedButton(
                onPressed: () async {
                  try {
                    await firebaseService.drawWinner(raffle.id);
                    final updatedRaffle = await firebaseService.getRaffleById(
                      raffle.id,
                    );
                    if (context.mounted && updatedRaffle != null) {
                      context.push(
                        '/winner/${raffle.id}',
                        extra: updatedRaffle,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sorteio concluído!')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao sortear: $e')),
                      );
                    }
                  }
                },
                child: const Text('Sortear'),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
