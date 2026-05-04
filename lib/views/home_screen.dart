import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../models/raffle.dart';
import 'raffle_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rifas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () => Navigator.pushNamed(context, '/admin'),
          ),
        ],
      ),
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
            child: StreamBuilder<List<Raffle>>(
              stream: firebaseService.getRaffles(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Erro: ${snapshot.error}');
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final raffles = snapshot.data ?? [];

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
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RaffleDetailsScreen(raffle: raffle),
                        ),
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
