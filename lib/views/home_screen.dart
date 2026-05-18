import 'package:flutter/material.dart';
import 'package:myapp/models/raffle.dart';
import 'package:provider/provider.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import '../stores/raffle_store.dart';
import '../stores/auth_store.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/image_helper.dart';
import '../widgets/responsive_wrapper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final raffleStore = Provider.of<RaffleStore>(context);
    final authStore = Provider.of<AuthStore>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Encontre Rifas para ajudar!'),
      body: ResponsiveWrapper(
        child: Observer(
          builder: (_) {
            if (raffleStore.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final openRaffles = raffleStore.openRaffles;
            final closedRaffles = raffleStore.closedRaffles;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: SearchBar(
                      hintText: 'Buscar rifas...',
                      leading: const Icon(Icons.search),
                      elevation: WidgetStateProperty.all(0),
                      backgroundColor: WidgetStateProperty.all(
                        colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      ),
                      // onChanged: (value) => ...
                    ),
                  ),
                ),
                if (openRaffles.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: ListHeader(title: 'Rifas Abertas'),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RaffleCard(raffle: openRaffles[index]),
                        ),
                        childCount: openRaffles.length,
                      ),
                    ),
                  ),
                ],
                if (authStore.isAdmin && closedRaffles.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: ListHeader(title: 'Sorteios Realizados'),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RaffleCard(
                            raffle: closedRaffles[index],
                            isAdmin: true,
                          ),
                        ),
                        childCount: closedRaffles.length,
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ListHeader extends StatelessWidget {
  final String title;
  const ListHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class RaffleCard extends StatelessWidget {
  final Raffle raffle;
  final bool isAdmin;
  const RaffleCard({super.key, required this.raffle, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isClosed = raffle.status == 'fechada';

    return Card(
      elevation: 0,
      color: isClosed
          ? colorScheme.surfaceContainerLow
          : colorScheme.surfaceContainerHighest.withOpacity(0.3),
      child: InkWell(
        onTap: () => context.push(
          isClosed ? '/winner/${raffle.id}' : '/raffle/${raffle.id}',
          extra: raffle,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (raffle.fotoBase64.isNotEmpty)
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.memory(
                      ImageHelper.decodeBase64Image(raffle.fotoBase64),
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                  if (isClosed)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.emoji_events,
                              size: 16,
                              color: colorScheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Encerrada',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  if (raffle.logoBase64 != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundImage: MemoryImage(
                          ImageHelper.decodeBase64Image(raffle.logoBase64!),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          raffle.titulo,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isClosed
                              ? 'Veja quem foi o grande vencedor!'
                              : raffle.descricao,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isAdmin)
                    IconButton.filledTonal(
                      icon: const Icon(Icons.leaderboard),
                      onPressed: () =>
                          context.push('/ranking/${raffle.id}', extra: raffle),
                    )
                  else if (!isClosed)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
