import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../utils/image_helper.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Painel do Admin')),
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
  final _cotaController = TextEditingController();
  String? _raffleImageBase64;
  String? _pixImageBase64;

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context, listen: false);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Adicionar Nova Rifa', style: Theme.of(context).textTheme.titleLarge),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _slugController,
            decoration: const InputDecoration(labelText: 'Slug'),
            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Descrição'),
            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
          ),
          TextFormField(
            controller: _cotaController,
            decoration: const InputDecoration(labelText: 'Valor da Cota'),
            keyboardType: TextInputType.number,
            validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              final image = await ImageHelper.pickAndCompressImage();
              if (image != null) {
                setState(() {
                  _raffleImageBase64 = image;
                });
              }
            },
            child: const Text('Foto do Prêmio'),
          ),
          ElevatedButton(
            onPressed: () async {
              final image = await ImageHelper.pickAndCompressImage();
              if (image != null) {
                setState(() {
                  _pixImageBase64 = image;
                });
              }
            },
            child: const Text('QR Code do PIX'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate() &&
                  _raffleImageBase64 != null &&
                  _pixImageBase64 != null) {
                final raffle = Raffle(
                  id: '',
                  titulo: _titleController.text,
                  slug: _slugController.text,
                  descricao: _descriptionController.text,
                  valorCota: double.parse(_cotaController.text),
                  fotoBase64: _raffleImageBase64!,
                  pixBase64: _pixImageBase64!,
                );
                firebaseService.addRaffle(raffle);
                _formKey.currentState!.reset();
              }
            },
            child: const Text('Adicionar Rifa'),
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
