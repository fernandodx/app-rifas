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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(raffle.descricao, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Text(
              'Valor da cota: R\$${raffle.valorCota.toStringAsFixed(2)}', 
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Text('Premiações', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            if (raffle.prizes.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: raffle.prizes.length,
                itemBuilder: (context, index) {
                  final prize = raffle.prizes[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (prize.fotoBase64.isNotEmpty)
                          Image.memory(
                            ImageHelper.decodeBase64Image(prize.fotoBase64),
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            '${prize.colocacao}º Prêmio: ${prize.descricao}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            else if (raffle.fotoBase64.isNotEmpty) ...[
              // Fallback for old raffles without prizes list
              Image.memory(
                ImageHelper.decodeBase64Image(raffle.fotoBase64),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.push(
                    '/checkout/${raffle.id}',
                    extra: raffle,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Comprar Cota', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
