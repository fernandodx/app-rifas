import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/raffle.dart';
import '../../repositories/raffle_repository.dart';

class RaffleListScreen extends StatefulWidget {
  const RaffleListScreen({super.key});

  @override
  State<RaffleListScreen> createState() => _RaffleListScreenState();
}

class _RaffleListScreenState extends State<RaffleListScreen> {
  final RaffleRepository _raffleRepository = RaffleRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rifas'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _raffleRepository.getOpenRaffles(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro: ${snapshot.error}'),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Nenhuma rifa disponível no momento.'),
            );
          }

          final raffles = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Raffle.fromMap(data);
          }).toList();

          return ListView.builder(
            itemCount: raffles.length,
            itemBuilder: (context, index) {
              final raffle = raffles[index];
              return ListTile(
                title: Text(raffle.titulo),
                subtitle: Text(raffle.descricao),
                trailing: Text('R\$ ${raffle.valorCota.toStringAsFixed(2)}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red, // Still red for diagnosis
        onPressed: () async {
          final mockRaffle = Raffle(
            titulo: 'Prêmio Incrível: Fone de Ouvido Sem Fio',
            slug: 'fone-de-ouvido-sem-fio-2024',
            descricao:
                'Participe da nossa rifa e concorra a um fone de ouvido de última geração! Som de alta qualidade, cancelamento de ruído e design moderno. Cada cota custa apenas R\$ 2,00. Boa sorte!',
            valorCota: 2.0,
            fotoBase64: 'mock_image_data', // Placeholder
            pixBase64: 'mock_pix_qr_code', // Placeholder
            status: 'aberta',
          );
          try {
            await _raffleRepository.addRaffle(mockRaffle);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Rifa de teste adicionada!')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Erro ao adicionar rifa: $e')),
              );
            }
          }
        },
        tooltip: 'Adicionar Rifa de Teste',
        child: const Icon(Icons.add),
      ),
    );
  }
}
