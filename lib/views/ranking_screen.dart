import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import '../services/firebase_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/responsive_wrapper.dart';
import '../stores/auth_store.dart';

class RankingScreen extends StatefulWidget {
  final Raffle raffle;
  const RankingScreen({super.key, required this.raffle});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  late final Stream<List<MapEntry<String, int>>> _rankingStream;

  @override
  void initState() {
    super.initState();
    _rankingStream = Provider.of<FirebaseService>(
      context,
      listen: false,
    ).getRanking(widget.raffle.id);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);
    final authStore = Provider.of<AuthStore>(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isAdmin = authStore.isAdmin;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Ranking de Vendas'),
      body: ResponsiveWrapper(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar promotor por nome ou código...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<MapEntry<String, int>>>(
                stream: _rankingStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('Nenhuma venda registrada ainda.'),
                    );
                  }

                  final sortedRanking = snapshot.data!;

                  // Filter ranking based on search query
                  final filteredRanking = sortedRanking.where((entry) {
                    if (_searchQuery.isEmpty) return true;
                    final sellerCode = entry.key.toLowerCase();

                    String sellerName = 'desconhecido';
                    if (widget.raffle.promotores != null) {
                      try {
                        final promoter = widget.raffle.promotores!.firstWhere(
                          (p) => p.id == entry.key,
                        );
                        sellerName = promoter.nome.toLowerCase();
                      } catch (_) {}
                    }

                    return sellerName.contains(_searchQuery) ||
                        sellerCode.contains(_searchQuery);
                  }).toList();

                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (isAdmin) ...[
                        Card(
                          elevation: 0,
                          color: colorScheme.primaryContainer.withAlpha(60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: colorScheme.primary.withAlpha(80),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.admin_panel_settings,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Painel de Sincronização (Admin)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Se vendas recentes não estiverem aparecendo no ranking, clique abaixo para forçar o recálculo do ranking e dos números vendidos a partir dos bilhetes.',
                                  style: TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      try {
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (context) => const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                        await firebaseService
                                            .recalculateRanking(
                                              widget.raffle.id,
                                            );
                                        if (context.mounted) {
                                          Navigator.pop(
                                            context,
                                          ); // Close loader
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Ranking e números de cotas recalculados com sucesso!',
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          Navigator.pop(
                                            context,
                                          ); // Close loader
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Erro ao sincronizar: $e',
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.sync),
                                    label: const Text(
                                      'Recalcular & Sincronizar Ranking',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.primary,
                                      foregroundColor: colorScheme.onPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (filteredRanking.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text(
                              'Nenhum promotor correspondente encontrado.',
                            ),
                          ),
                        )
                      else
                        ...List.generate(filteredRanking.length, (index) {
                          final entry = filteredRanking[index];
                          final sellerCode = entry.key;
                          final qtdeVendida = entry.value;

                          // Find actual rank in the original sortedRanking
                          final originalIndex = sortedRanking.indexWhere(
                            (e) => e.key == sellerCode,
                          );
                          final isTop3 = originalIndex < 3;

                          String sellerName = 'Desconhecido';
                          if (widget.raffle.promotores != null) {
                            try {
                              final promoter = widget.raffle.promotores!
                                  .firstWhere((p) => p.id == sellerCode);
                              sellerName = promoter.nome;
                            } catch (_) {}
                          }

                          return Card(
                            elevation: 0,
                            color: isTop3
                                ? colorScheme.primaryContainer.withAlpha(80)
                                : colorScheme.surfaceContainerLow,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isTop3
                                    ? _getMedalColor(originalIndex)
                                    : colorScheme.secondaryContainer,
                                foregroundColor: isTop3
                                    ? Colors.white
                                    : colorScheme.onSecondaryContainer,
                                child: Text('${originalIndex + 1}º'),
                              ),
                              title: Text(
                                '$sellerName (Cód: $sellerCode)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text('$qtdeVendida cotas vendidas'),
                              trailing: isAdmin
                                  ? IconButton.filledTonal(
                                      onPressed: () => _showSellerSales(
                                        context,
                                        firebaseService,
                                        sellerCode,
                                        sellerName,
                                      ),
                                      icon: const Icon(
                                        Icons.list_alt,
                                        size: 20,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMedalColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey.shade400;
      case 2:
        return Colors.brown.shade300;
      default:
        return Colors.blueGrey;
    }
  }

  void _showSellerSales(
    BuildContext context,
    FirebaseService firebaseService,
    String sellerCode,
    String sellerName,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    Text(
                      'Vendas - $sellerName',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<List<Ticket>>(
                  stream: firebaseService.getTicketsBySeller(
                    widget.raffle.id,
                    sellerCode,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final tickets = snapshot.data ?? [];
                    if (tickets.isEmpty)
                      return const Center(
                        child: Text('Nenhuma venda encontrada.'),
                      );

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
                            title: Text(
                              ticket.nome,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${ticket.quantidade} cotas • ${ticket.pago ? "PAGO" : "PENDENTE"}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.receipt_long,
                                color: Colors.blue,
                              ),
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
            AppBar(
              title: Text('Recibo - ${ticket.nome}'),
              leading: const CloseButton(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(ticket.comprovanteBase64),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
