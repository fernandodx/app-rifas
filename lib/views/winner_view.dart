import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/raffle.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/image_helper.dart';
import '../widgets/responsive_wrapper.dart';

class WinnerView extends StatelessWidget {
  final Raffle raffle;
  const WinnerView({super.key, required this.raffle});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final winners = raffle.ganhadores ?? [];

    return Scaffold(
      appBar: CustomAppBar(title: 'Resultado do Sorteio'),
      body: ResponsiveWrapper(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.stars, size: 80, color: Colors.orange),
                    const SizedBox(height: 16),
                    Text(
                      winners.length > 1
                          ? 'TEMOS OS GANHADORES!'
                          : 'TEMOS UM GANHADOR!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                            letterSpacing: 2,
                          ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    if (winners.isEmpty)
                      const Text('Nenhum ganhador registrado.')
                    else
                      ...winners.map(
                        (winner) =>
                            _buildWinnerSection(context, colorScheme, winner),
                      ),
                    const SizedBox(height: 24),
                    _buildRaffleInfoCard(context, colorScheme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWinnerSection(
    BuildContext context,
    ColorScheme colorScheme,
    Winner winner,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.onPrimaryContainer,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '${winner.prizeColocacao}º PRÊMIO',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primaryContainer,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  winner.prizeDescricao,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.primaryContainer.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  winner.numeroSorteado.toString().padLeft(3, '0'),
                  style: GoogleFonts.outfit(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primary,
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    winner.ganhadorNome.isNotEmpty
                        ? winner.ganhadorNome
                        : 'Anônimo',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (winner.ganhadorWhatsapp.isNotEmpty)
                    _buildInfoRow(
                      Icons.phone,
                      _maskString(winner.ganhadorWhatsapp),
                    ),
                  if (winner.ganhadorEndereco.isNotEmpty)
                    _buildInfoRow(
                      Icons.location_on,
                      _maskString(winner.ganhadorEndereco),
                      isMultiLine: true,
                    ),
                  if (winner.ganhadorCodigoPromotor != null &&
                      winner.ganhadorCodigoPromotor!.isNotEmpty)
                    _buildInfoRow(
                      Icons.badge,
                      'Promotor: ${_getPromoterName(winner.ganhadorCodigoPromotor!)}',
                    ),
                  if (winner.ganhadorComprovanteBase64.isNotEmpty ||
                      (winner.ticketId != null &&
                          winner.ticketId!.isNotEmpty)) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _handleShowReceipt(context, winner),
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('Comprovante de Pagamento'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.secondary,
                        foregroundColor: colorScheme.onSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRaffleInfoCard(BuildContext context, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: ListTile(
        title: Text(
          raffle.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('Rifa concluída com sucesso'),
        leading: const Icon(Icons.check_circle_outline, color: Colors.green),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {bool isMultiLine = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  String _maskString(String value) {
    if (value.length <= 4) return "****";
    return "${value.substring(0, 7)}.......${value.substring(value.length - 2)}";
  }

  String _getPromoterName(String code) {
    if (raffle.promotores != null) {
      try {
        final promoter = raffle.promotores!.firstWhere((p) => p.id == code);
        return promoter.nome;
      } catch (_) {}
    }
    return code;
  }

  Future<void> _handleShowReceipt(BuildContext context, Winner winner) async {
    if (winner.ganhadorComprovanteBase64.isNotEmpty) {
      _showReceipt(context, winner.ganhadorComprovanteBase64);
      return;
    }

    if (winner.ticketId != null && winner.ticketId!.isNotEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final doc = await FirebaseFirestore.instance
            .collection('raffles')
            .doc(raffle.id)
            .collection('tickets')
            .doc(winner.ticketId)
            .get();

        if (context.mounted) {
          Navigator.of(context).pop();
        }

        final comprovante = doc.data()?['comprovanteBase64'] as String?;
        if (comprovante != null && comprovante.isNotEmpty) {
          if (context.mounted) {
            _showReceipt(context, comprovante);
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Comprovante não disponível no bilhete.'),
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao carregar comprovante: $e')),
          );
        }
      }
    }
  }

  void _showReceipt(BuildContext context, String base64) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Comprovante'),
              leading: const CloseButton(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Image.memory(
                  ImageHelper.decodeBase64Image(base64),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
