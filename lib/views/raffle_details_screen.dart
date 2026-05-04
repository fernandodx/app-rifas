import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/raffle.dart';
import '../utils/image_helper.dart';
import '../widgets/custom_app_bar.dart';

class RaffleDetailsScreen extends StatelessWidget {
  final Raffle raffle;

  const RaffleDetailsScreen({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: raffle.titulo),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (raffle.fotoBase64.isNotEmpty)
              Image.memory(
                ImageHelper.decodeBase64Image(raffle.fotoBase64),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            const SizedBox(height: 16),
            Text(raffle.descricao, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text('Valor da cota: R\$${raffle.valorCota.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.push(
                  '/checkout/${raffle.id}',
                  extra: raffle,
                );
              },
              child: const Text('Comprar Cota'),
            ),
          ],
        ),
      ),
    );
  }
}
