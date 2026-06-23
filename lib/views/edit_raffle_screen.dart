import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/raffle.dart';
import '../services/firebase_service.dart';
import '../utils/image_helper.dart';
import '../widgets/custom_app_bar.dart';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';

class EditRaffleScreen extends StatefulWidget {
  final Raffle raffle;

  const EditRaffleScreen({super.key, required this.raffle});

  @override
  State<EditRaffleScreen> createState() => _EditRaffleScreenState();
}

class _PrizeFormData {
  TextEditingController descriptionController = TextEditingController();
  String? imageBase64;
}

class _EditRaffleScreenState extends State<EditRaffleScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _slugController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _regulamentoController;
  late final TextEditingController _descricaoSorteioController;
  late final TextEditingController _chavePixController;
  late final TextEditingController _cotaController;
  final CurrencyTextInputFormatter _formatter =
      CurrencyTextInputFormatter.currency(
        locale: 'pt_BR',
        symbol: 'R\$',
        decimalDigits: 2,
      );

  final List<_PrizeFormData> _prizes = [];
  String? _logoBase64;
  String? _pixImageBase64;
  String? _imageError;
  DateTime? _dataSorteio;
  String _status = 'aberta';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.raffle.titulo);
    _slugController = TextEditingController(text: widget.raffle.slug);
    _descriptionController = TextEditingController(
      text: widget.raffle.descricao,
    );
    _regulamentoController = TextEditingController(
      text: widget.raffle.regulamento,
    );
    _descricaoSorteioController = TextEditingController(
      text: widget.raffle.descricaoSorteio,
    );
    _chavePixController = TextEditingController(text: widget.raffle.chavePix);

    // Initialise cota controller formatted using the formatter
    _cotaController = TextEditingController(
      text: _formatter.formatDouble(widget.raffle.valorCota),
    );

    _logoBase64 = widget.raffle.logoBase64;
    _pixImageBase64 = widget.raffle.pixBase64;
    _dataSorteio = widget.raffle.dataSorteio;
    _status = widget.raffle.status;

    // Populate prizes
    for (var prize in widget.raffle.prizes) {
      final formPrize = _PrizeFormData();
      formPrize.descriptionController.text = prize.descricao;
      formPrize.imageBase64 = prize.fotoBase64;
      _prizes.add(formPrize);
    }
    if (_prizes.isEmpty) {
      _prizes.add(_PrizeFormData());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _regulamentoController.dispose();
    _descricaoSorteioController.dispose();
    _chavePixController.dispose();
    _cotaController.dispose();
    for (var p in _prizes) {
      p.descriptionController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Provider.of<FirebaseService>(
      context,
      listen: false,
    );
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Admin - Editar Rifa'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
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
                            'Editar Rifa',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Título'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Campo obrigatório'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _slugController,
                      decoration: const InputDecoration(
                        labelText: 'Url-Amigavel',
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Campo obrigatório'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição Curta',
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Campo obrigatório'
                          : null,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _regulamentoController,
                      decoration: const InputDecoration(
                        labelText: 'Regulamento',
                      ),
                      maxLength: 4000,
                      maxLines: null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descricaoSorteioController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição do Sorteio (Como será feito)',
                      ),
                      maxLines: 2,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Campo obrigatório'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.image),
                            onPressed: () async {
                              final image =
                                  await ImageHelper.pickAndCompressImage();
                              if (image != null) {
                                setState(() {
                                  _logoBase64 = image;
                                });
                              }
                            },
                            label: const Text('Logo da Rifa (Opcional)'),
                          ),
                        ),
                        if (_logoBase64 != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                ImageHelper.decodeBase64Image(_logoBase64!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Premiações',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _prizes.length,
                      itemBuilder: (context, index) {
                        final prize = _prizes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${index + 1}º Prêmio',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (index > 0)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _prizes.removeAt(index);
                                          });
                                        },
                                      ),
                                  ],
                                ),
                                TextFormField(
                                  controller: prize.descriptionController,
                                  decoration: const InputDecoration(
                                    labelText: 'Descrição do Prêmio',
                                  ),
                                  validator: (value) =>
                                      value == null || value.isEmpty
                                      ? 'Campo obrigatório'
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.image),
                                        onPressed: () async {
                                          final image =
                                              await ImageHelper.pickAndCompressImage();
                                          if (image != null) {
                                            setState(() {
                                              prize.imageBase64 = image;
                                            });
                                          }
                                        },
                                        label: const Text('Foto do Prêmio'),
                                      ),
                                    ),
                                    if (prize.imageBase64 != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10.0,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.memory(
                                            ImageHelper.decodeBase64Image(
                                              prize.imageBase64!,
                                            ),
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() {
                          _prizes.add(_PrizeFormData());
                        });
                      },
                      label: const Text('Adicionar Prêmio'),
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate:
                              _dataSorteio ??
                              DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 365),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) {
                          setState(() {
                            _dataSorteio = picked;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data do Sorteio',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          _dataSorteio == null
                              ? 'Selecione a data do sorteio'
                              : '${_dataSorteio!.day.toString().padLeft(2, '0')}/${_dataSorteio!.month.toString().padLeft(2, '0')}/${_dataSorteio!.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cotaController,
                      decoration: const InputDecoration(
                        labelText: 'Valor da Cota',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [_formatter],
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Campo obrigatório';
                        if (_formatter.getUnformattedValue() <= 0) {
                          return 'Valor deve ser maior que zero';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _chavePixController,
                      decoration: const InputDecoration(labelText: 'Chave PIX'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Campo obrigatório'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.qr_code),
                            onPressed: () async {
                              final image =
                                  await ImageHelper.pickAndCompressImage();
                              if (image != null) {
                                setState(() {
                                  _pixImageBase64 = image;
                                  _imageError = null;
                                });
                              }
                            },
                            label: const Text('QR Code do PIX'),
                          ),
                        ),
                        if (_pixImageBase64 != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                ImageHelper.decodeBase64Image(_pixImageBase64!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Status da Rifa',
                      ),
                      value: _status,
                      items: const [
                        DropdownMenuItem(
                          value: 'aberta',
                          child: Text('Aberta'),
                        ),
                        DropdownMenuItem(
                          value: 'fechada',
                          child: Text('Fechada (Sorteada)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                    ),
                    if (_imageError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _imageError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () async {
                          bool hasImageError = false;

                          // Validate prizes images
                          for (var i = 0; i < _prizes.length; i++) {
                            if (_prizes[i].imageBase64 == null) {
                              setState(() {
                                _imageError =
                                    'Por favor, adicione a foto para o ${i + 1}º prêmio.';
                              });
                              hasImageError = true;
                              break;
                            }
                          }

                          if (!hasImageError && _pixImageBase64 == null) {
                            setState(() {
                              _imageError =
                                  'Por favor, adicione o QR Code do PIX.';
                            });
                            hasImageError = true;
                          }

                          if (!hasImageError && _dataSorteio == null) {
                            setState(() {
                              _imageError = 'A data do sorteio é obrigatória.';
                            });
                            hasImageError = true;
                          }

                          if (_formKey.currentState!.validate() &&
                              !hasImageError) {
                            setState(() => _isLoading = true);
                            List<Prize> parsedPrizes = [];
                            for (var i = 0; i < _prizes.length; i++) {
                              parsedPrizes.add(
                                Prize(
                                  colocacao: i + 1,
                                  descricao:
                                      _prizes[i].descriptionController.text,
                                  fotoBase64: _prizes[i].imageBase64!,
                                ),
                              );
                            }

                            final updatedRaffle = widget.raffle.copyWith(
                              titulo: _titleController.text.trim(),
                              slug: _slugController.text.trim(),
                              descricao: _descriptionController.text.trim(),
                              regulamento: _regulamentoController.text.trim(),
                              descricaoSorteio: _descricaoSorteioController.text
                                  .trim(),
                              prizes: parsedPrizes,
                              dataSorteio: _dataSorteio!,
                              valorCota: _formatter
                                  .getUnformattedValue()
                                  .toDouble(),
                              fotoBase64: parsedPrizes.first.fotoBase64,
                              logoBase64: _logoBase64,
                              pixBase64: _pixImageBase64!,
                              chavePix: _chavePixController.text.trim(),
                              status: _status,
                            );

                            try {
                              await firebaseService.updateRaffle(updatedRaffle);
                              setState(() => _isLoading = false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Rifa editada com sucesso!'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                Navigator.of(context).pop();
                              }
                            } catch (e) {
                              setState(() => _isLoading = false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Erro ao salvar rifa: $e'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          } else if (!hasImageError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Por favor, corrija os erros no formulário.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Salvar Alterações',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}
