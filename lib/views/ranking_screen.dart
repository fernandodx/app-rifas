import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../services/firebase_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/responsive_wrapper.dart';

class RankingScreen extends StatelessWidget {
  final Raffle raffle;
  const RankingScreen({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: CustomAppBar(title: 'Ranking de Vendas'),
      body: ResponsiveWrapper(
        child: StreamBuilder<List<MapEntry<String, int>>>(
          stream: firebaseService.getRanking(raffle.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Nenhuma venda registrada ainda.'));
            }

            final sortedRanking = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedRanking.length,
              itemBuilder: (context, index) {
                final entry = sortedRanking[index];
                final sellerCode = entry.key;
                final qtdeVendida = entry.value;
                final isTop3 = index < 3;

                String sellerName = 'Desconhecido';
                if (raffle.promotores != null) {
                  try {
                    final promoter = raffle.promotores!.firstWhere((p) => p.id == sellerCode);
                    sellerName = promoter.nome;
                  } catch (_) {}
                }

                return Card(
                  elevation: 0,
                  color: isTop3 ? colorScheme.primaryContainer.withAlpha(80) : colorScheme.surfaceContainerLow,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isTop3 ? _getMedalColor(index) : colorScheme.secondaryContainer,
                      foregroundColor: isTop3 ? Colors.white : colorScheme.onSecondaryContainer,
                      child: Text('${index + 1}º'),
                    ),
                    title: Text(
                      '$sellerName (Cód: $sellerCode)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('$qtdeVendida cotas vendidas'),
                    trailing: IconButton.filledTonal(
                      onPressed: () => _showSellerSales(context, firebaseService, sellerCode, sellerName),
                      icon: const Icon(Icons.list_alt, size: 20),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Color _getMedalColor(int index) {
    switch (index) {
      case 0: return Colors.amber;
      case 1: return Colors.grey.shade400;
      case 2: return Colors.brown.shade300;
      default: return Colors.blueGrey;
    }
  }

  void _showSellerSales(BuildContext context, FirebaseService firebaseService, String sellerCode, String sellerName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          final colorScheme = Theme.of(context).colorScheme;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Text(
                      'Vendas - $sellerName',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<List<Ticket>>(
                  stream: firebaseService.getTicketsBySeller(raffle.id, sellerCode),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final tickets = snapshot.data ?? [];
                    if (tickets.isEmpty) return const Center(child: Text('Nenhuma venda encontrada.'));

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        return Card(
                          elevation: 0,
                          color: colorScheme.surfaceContainerLow,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(ticket.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${ticket.quantidade} cotas • ${ticket.pago ? "PAGO" : "PENDENTE"}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.receipt_long, color: Colors.blue),
                              onPressed: () => _showReceipt(context, ticket),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReceipt(BuildContext context, Ticket ticket) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(title: Text('Recibo - ${ticket.nome}'), leading: const CloseButton()),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(base64Decode(ticket.comprovanteBase64), fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
