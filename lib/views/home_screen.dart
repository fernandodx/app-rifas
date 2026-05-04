import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import '../stores/raffle_store.dart';
import '../widgets/custom_app_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final raffleStore = Provider.of<RaffleStore>(context);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Rifas'),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Buscar rifa por título ou slug',
                prefixIcon: Icon(Icons.search),
              ),
              // onChanged: (value) {
              //   // Implement search logic
              // },
            ),
          ),
          Expanded(
            child: Observer(
              builder: (_) {
                if (raffleStore.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (raffleStore.errorMessage != null) {
                  return Center(child: Text('Erro: ${raffleStore.errorMessage}'));
                }

                final raffles = raffleStore.openRaffles;

                if (raffles.isEmpty) {
                  return const Center(child: Text('Nenhuma rifa encontrada.'));
                }

                return ListView.builder(
                  itemCount: raffles.length,
                  itemBuilder: (context, index) {
                    final raffle = raffles[index];
                    return ListTile(
                      title: Text(raffle.titulo),
                      subtitle: Text(raffle.descricao),
                      onTap: () => context.push(
                        '/raffle/${raffle.id}',
                        extra: raffle,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
