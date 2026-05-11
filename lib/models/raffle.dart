import 'package:cloud_firestore/cloud_firestore.dart';

class Prize {
  final int colocacao;
  final String descricao;
  final String fotoBase64;

  Prize({
    required this.colocacao,
    required this.descricao,
    required this.fotoBase64,
  });

  factory Prize.fromMap(Map<String, dynamic> data) {
    return Prize(
      colocacao: data['colocacao'] ?? 1,
      descricao: data['descricao'] ?? '',
      fotoBase64: data['foto_base64'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'colocacao': colocacao,
      'descricao': descricao,
      'foto_base64': fotoBase64,
    };
  }
}

class Raffle {
  final String id;
  final String slug;
  final String titulo;
  final String descricao;
  final double valorCota;
  final String fotoBase64;
  final String pixBase64;
  final String chavePix;
  final List<Prize> prizes;
  final String regulamento;
  final String descricaoSorteio;
  final DateTime dataSorteio;
  final String status;
  final String? ganhadorNome;
  final int? numeroSorteado;
  final String? ganhadorWhatsapp;
  final String? ganhadorEndereco;
  final String? ganhadorComprovanteBase64;
  final String? ganhadorCodigoVendedor;

  Raffle({
    required this.id,
    required this.slug,
    required this.titulo,
    required this.descricao,
    required this.valorCota,
    required this.fotoBase64,
    required this.pixBase64,
    this.chavePix = '', // default empty for backward compatibility
    required this.prizes,
    required this.regulamento,
    this.descricaoSorteio = '',
    required this.dataSorteio,
    this.status = 'aberta',
    this.ganhadorNome,
    this.numeroSorteado,
    this.ganhadorWhatsapp,
    this.ganhadorEndereco,
    this.ganhadorComprovanteBase64,
    this.ganhadorCodigoVendedor,
  });

  factory Raffle.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    
    List<Prize> parsedPrizes = [];
    if (data.containsKey('prizes') && data['prizes'] is List) {
      parsedPrizes = (data['prizes'] as List).map((p) => Prize.fromMap(p)).toList();
    } else if (data.containsKey('premiacao')) {
      parsedPrizes = [
        Prize(
          colocacao: 1, 
          descricao: data['premiacao'] ?? '', 
          fotoBase64: data['foto_base64'] ?? '',
        )
      ];
    }

    return Raffle(
      id: doc.id,
      slug: data['slug'] ?? '',
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      valorCota: (data['valor_cota'] ?? 0).toDouble(),
      fotoBase64: data['foto_base64'] ?? '',
      pixBase64: data['pix_base64'] ?? '',
      chavePix: data['chave_pix'] ?? '',
      prizes: parsedPrizes,
      regulamento: data['regulamento'] ?? '',
      descricaoSorteio: data['descricao_sorteio'] ?? '',
      dataSorteio: (data['data_sorteio'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 7)),
      status: data['status'] ?? 'aberta',
      ganhadorNome: data['ganhador_nome'],
      numeroSorteado: data['numero_sorteado'],
      ganhadorWhatsapp: data['ganhador_whatsapp'],
      ganhadorEndereco: data['ganhador_endereco'],
      ganhadorComprovanteBase64: data['ganhador_comprovante_base64'],
      ganhadorCodigoVendedor: data['ganhador_codigo_vendedor'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'slug': slug,
      'titulo': titulo,
      'descricao': descricao,
      'valor_cota': valorCota,
      'foto_base64': fotoBase64,
      'pix_base64': pixBase64,
      'chave_pix': chavePix,
      'prizes': prizes.map((p) => p.toMap()).toList(),
      'regulamento': regulamento,
      'descricao_sorteio': descricaoSorteio,
      'data_sorteio': Timestamp.fromDate(dataSorteio),
      'status': status,
      'ganhador_nome': ganhadorNome,
      'numero_sorteado': numeroSorteado,
      'ganhador_whatsapp': ganhadorWhatsapp,
      'ganhador_endereco': ganhadorEndereco,
      'ganhador_comprovante_base64': ganhadorComprovanteBase64,
      'ganhador_codigo_vendedor': ganhadorCodigoVendedor,
    };
  }
}
