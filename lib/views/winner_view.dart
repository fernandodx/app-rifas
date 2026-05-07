import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/raffle.dart';

class WinnerView extends StatelessWidget {
  final Raffle raffle;

  const WinnerView({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ganhador!')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Parabéns!',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 20),
            Text(
              'O ganhador da rifa "${raffle.titulo}" é:',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Text(
              raffle.ganhadorNome ?? 'Aguardando sorteio',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (raffle.ganhadorWhatsapp != null) ...[
              const SizedBox(height: 10),
              Text(
                'WhatsApp: ${raffle.ganhadorWhatsapp}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
            if (raffle.ganhadorEndereco != null) ...[
              const SizedBox(height: 10),
              Text(
                'Endereço: ${raffle.ganhadorEndereco}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Com o número da sorte:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text(
              raffle.numeroSorteado?.toString() ?? '',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            if (raffle.ganhadorComprovanteBase64 != null) ...[
              const SizedBox(height: 40),
              ElevatedButton.icon(
                icon: const Icon(Icons.receipt),
                label: const Text('Ver Comprovante de Pagamento'),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Comprovante do Ganhador'),
                      content: Image.memory(
                        base64Decode(raffle.ganhadorComprovanteBase64!),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
