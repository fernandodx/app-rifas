import 'package:flutter/material.dart';
import '../models/raffle.dart';
import 'checkout_screen.dart';
import '../utils/image_helper.dart';

class RaffleDetailsScreen extends StatelessWidget {
  final Raffle raffle;

  const RaffleDetailsScreen({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(raffle.titulo)),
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckoutScreen(raffle: raffle),
                  ),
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
