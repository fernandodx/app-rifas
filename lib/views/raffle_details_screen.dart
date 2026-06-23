import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/raffle.dart';
import '../stores/auth_store.dart';
import '../utils/image_helper.dart';
import '../widgets/responsive_wrapper.dart';

class RaffleDetailsScreen extends StatelessWidget {
  final Raffle raffle;

  const RaffleDetailsScreen({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authStore = Provider.of<AuthStore>(context);
    final isAdmin = authStore.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(raffle.titulo),
        centerTitle: true,
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar Rifa',
              onPressed: () => context.push(
                '/admin/edit-raffle/${raffle.id}',
                extra: raffle,
              ),
            ),
        ],
      ),
      body: ResponsiveWrapper(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (raffle.logoBase64 != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundImage: MemoryImage(
                                ImageHelper.decodeBase64Image(
                                  raffle.logoBase64!,
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            raffle.descricao,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'VALOR DA COTA',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: colorScheme.onPrimaryContainer
                                    .withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'R\$ ${raffle.valorCota.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Premiações Disponíveis',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (raffle.prizes.isNotEmpty)
                      ...raffle.prizes.map((prize) => PrizeCard(prize: prize))
                    else
                      const Text('Informações de prêmio não disponíveis.'),
                    const SizedBox(height: 32),
                    if (raffle.regulamento.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Regulamento'),
                                content: SingleChildScrollView(
                                  child: Text(raffle.regulamento),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Fechar'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.description_outlined),
                          label: const Text(
                            'Ver Regulamento Completo',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => context.push(
                          '/ranking/${raffle.id}',
                          extra: raffle,
                        ),
                        icon: const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                        ),
                        label: const Text(
                          'Ver Ranking de Promotores',
                          style: TextStyle(color: Colors.amber),
                        ),
                      ),
                    ),
                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/checkout/${raffle.id}', extra: raffle),
        label: const Text(
          'Comprar Minha Cota',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.shopping_cart),
      ),
    );
  }
}

class PrizeCard extends StatelessWidget {
  final Prize prize;
  const PrizeCard({super.key, required this.prize});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFirstPrize = prize.colocacao == 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: isFirstPrize ? 4 : 0,
      color: isFirstPrize
          ? colorScheme.primaryContainer.withAlpha(100)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isFirstPrize
            ? BorderSide(color: colorScheme.primary, width: 1)
            : BorderSide.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (prize.fotoBase64.isNotEmpty)
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.memory(
                ImageHelper.decodeBase64Image(prize.fotoBase64),
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: isFirstPrize
                      ? colorScheme.primary
                      : colorScheme.secondary,
                  foregroundColor: isFirstPrize
                      ? colorScheme.onPrimary
                      : colorScheme.onSecondary,
                  child: Text('${prize.colocacao}º'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isFirstPrize)
                        Text(
                          'PRÊMIO PRINCIPAL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: colorScheme.primary,
                          ),
                        ),
                      Text(
                        prize.descricao,
                        style: TextStyle(
                          fontSize: isFirstPrize ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
