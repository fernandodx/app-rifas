import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as dart_math;
import '../models/raffle.dart';
import '../models/promoter.dart';
import '../services/firebase_service.dart';
import '../widgets/custom_app_bar.dart';

class PromoterConfigScreen extends StatefulWidget {
  final Raffle initialRaffle;

  const PromoterConfigScreen({super.key, required this.initialRaffle});

  @override
  State<PromoterConfigScreen> createState() => _PromoterConfigScreenState();
}

class _PromoterConfigScreenState extends State<PromoterConfigScreen> {
  late Raffle _raffle;
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _raffle = widget.initialRaffle;
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = dart_math.Random();
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  void _addPromoter(FirebaseService firebaseService) async {
    if (_nameController.text.isEmpty) return;

    final currentPromoters = _raffle.promotores ?? [];

    String newCode;
    do {
      newCode = _generateCode();
    } while (currentPromoters.any((p) => p.id == newCode));

    final newPromoter = Promoter(
      id: newCode,
      nome: _nameController.text.trim(),
    );

    // Check if code already exists (double check)
    if (currentPromoters.any((p) => p.id == newPromoter.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código de promotor já existe nesta rifa.'),
        ),
      );
      return;
    }

    final updatedPromoters = List<Promoter>.from(currentPromoters)
      ..add(newPromoter);

    final updatedRaffle = _raffle.copyWith(promotores: updatedPromoters);

    try {
      await firebaseService.updateRaffle(updatedRaffle);
      setState(() {
        _raffle = updatedRaffle;
        _nameController.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promotor adicionado com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao adicionar promotor: $e')),
        );
      }
    }
  }

  void _removePromoter(
    FirebaseService firebaseService,
    Promoter promoter,
  ) async {
    final updatedPromoters = (_raffle.promotores ?? [])
        .where((p) => p.id != promoter.id)
        .toList();

    final updatedRaffle = _raffle.copyWith(promotores: updatedPromoters);

    try {
      await firebaseService.updateRaffle(updatedRaffle);
      setState(() {
        _raffle = updatedRaffle;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao remover promotor: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(context);

    return Scaffold(
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    'Configurar Promotores',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Rifa: ${_raffle.titulo}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adicionar Promotor',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nome do Promotor',
                              prefixIcon: Icon(Icons.person_add_alt_1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: () => _addPromoter(firebaseService),
                          icon: const Icon(Icons.add),
                          label: const Text('Adicionar'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(120, 56),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Promotores Cadastrados (${_raffle.promotores?.length ?? 0})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar promotor por nome ou código...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            (() {
              final promoters = _raffle.promotores ?? [];
              final filteredPromoters = promoters.where((p) {
                if (_searchQuery.isEmpty) return true;
                return p.nome.toLowerCase().contains(_searchQuery) ||
                    p.id.toLowerCase().contains(_searchQuery);
              }).toList();

              if (promoters.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhum promotor cadastrado.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              if (filteredPromoters.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text('Nenhum promotor correspondente encontrado.'),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredPromoters.length,
                itemBuilder: (context, index) {
                  final promoter = filteredPromoters[index];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        child: const Icon(Icons.person),
                      ),
                      title: Text(
                        promoter.nome,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Código: ${promoter.id}'),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Remover Promotor',
                        onPressed: () =>
                            _removePromoter(firebaseService, promoter),
                      ),
                    ),
                  );
                },
              );
            }()),
          ],
        ),
      ),
    );
  }
}
