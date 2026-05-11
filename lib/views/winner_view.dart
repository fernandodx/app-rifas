import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
                      'TEMOS UM GANHADOR!',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                            letterSpacing: 2,
                          ),
                    ),
                    const SizedBox(height: 24),
                    _buildWinningNumber(context, colorScheme),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    _buildWinnerCard(context, colorScheme),
                    const SizedBox(height: 24),
                    _buildRaffleInfoCard(context, colorScheme),
                    const SizedBox(height: 32),
                    if (raffle.ganhadorComprovanteBase64 != null)
                      ElevatedButton.icon(
                        onPressed: () => _showReceipt(context),
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('Ver Comprovante de Pagamento'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.secondary,
                          foregroundColor: colorScheme.onSecondary,
                          minimumSize: const Size.fromHeight(56),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWinningNumber(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: BoxDecoration(
        color: colorScheme.onPrimaryContainer,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        raffle.numeroSorteado?.toString().padLeft(3, '0') ?? '---',
        style: GoogleFonts.outfit(
          fontSize: 64,
          fontWeight: FontWeight.w900,
          color: colorScheme.primaryContainer,
        ),
      ),
    );
  }

  Widget _buildWinnerCard(BuildContext context, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colorScheme.primary,
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              raffle.ganhadorNome ?? 'Anônimo',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (raffle.ganhadorWhatsapp != null)
              _buildInfoRow(Icons.phone, _maskString(raffle.ganhadorWhatsapp!)),
            if (raffle.ganhadorEndereco != null)
              _buildInfoRow(
                Icons.location_on,
                _maskString(raffle.ganhadorEndereco!),
                isMultiLine: true,
              ),
            if (raffle.ganhadorCodigoVendedor != null)
              _buildInfoRow(
                Icons.badge,
                'Vendedor: ${raffle.ganhadorCodigoVendedor}',
              ),
          ],
        ),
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

  void _showReceipt(BuildContext context) {
    if (raffle.ganhadorComprovanteBase64 != null) {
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
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Image.memory(
                  ImageHelper.decodeBase64Image(
                    raffle.ganhadorComprovanteBase64!,
                  ),
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
