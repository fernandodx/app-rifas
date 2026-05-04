import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/raffle.dart';
import '../services/firebase_service.dart';
import '../widgets/custom_app_bar.dart';

class RankingScreen extends StatelessWidget {
  final Raffle raffle;

  const RankingScreen({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context, listen: false);

    return Scaffold(
      appBar: CustomAppBar(title: 'Ranking: ${raffle.titulo}'),
      body: StreamBuilder<List<MapEntry<String, int>>>(
        stream: firebaseService.getRanking(raffle.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar o ranking: ${snapshot.error}'));
          }

          final rankingList = snapshot.data ?? [];

          if (rankingList.isEmpty) {
            return const Center(child: Text('Nenhuma rifa vendida com código de vendedor.'));
          }

          return ListView.builder(
            itemCount: rankingList.length,
            itemBuilder: (context, index) {
              final entry = rankingList[index];
              final codigoVendedor = entry.key;
              final qtdeVendida = entry.value;

              // Design for Top 3
              Widget? leadingIcon;
              if (index == 0) {
                leadingIcon = const Icon(Icons.emoji_events, color: Colors.amber, size: 30);
              } else if (index == 1) {
                leadingIcon = const Icon(Icons.emoji_events, color: Colors.grey, size: 30);
              } else if (index == 2) {
                leadingIcon = const Icon(Icons.emoji_events, color: Colors.brown, size: 30);
              } else {
                leadingIcon = CircleAvatar(
                  backgroundColor: Colors.blueGrey,
                  child: Text('${index + 1}º', style: const TextStyle(color: Colors.white)),
                );
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: leadingIcon,
                  title: Text('Vendedor: $codigoVendedor', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$qtdeVendida cotas',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
