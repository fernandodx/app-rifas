import 'package:cloud_firestore/cloud_firestore.dart';
import 'promoter.dart';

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

class Winner {
  final int prizeColocacao;
  final String prizeDescricao;
  final String ganhadorNome;
  final int numeroSorteado;
  final String ganhadorWhatsapp;
  final String ganhadorEndereco;
  final String ganhadorComprovanteBase64;
  final String? ganhadorCodigoPromotor;
  final String? ticketId;

  Winner({
    required this.prizeColocacao,
    required this.prizeDescricao,
    required this.ganhadorNome,
    required this.numeroSorteado,
    required this.ganhadorWhatsapp,
    required this.ganhadorEndereco,
    required this.ganhadorComprovanteBase64,
    this.ganhadorCodigoPromotor,
    this.ticketId,
  });

  factory Winner.fromMap(Map<String, dynamic> data) {
    return Winner(
      prizeColocacao: data['prize_colocacao'] ?? 1,
      prizeDescricao: data['prize_descricao'] ?? '',
      ganhadorNome: data['ganhador_nome'] ?? '',
      numeroSorteado: data['numero_sorteado'] ?? 0,
      ganhadorWhatsapp: data['ganhador_whatsapp'] ?? '',
      ganhadorEndereco: data['ganhador_endereco'] ?? '',
      ganhadorComprovanteBase64: data['ganhador_comprovante_base64'] ?? '',
      ganhadorCodigoPromotor: data['ganhador_codigo_vendedor'],
      ticketId: data['ticket_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'prize_colocacao': prizeColocacao,
      'prize_descricao': prizeDescricao,
      'ganhador_nome': ganhadorNome,
      'numero_sorteado': numeroSorteado,
      'ganhador_whatsapp': ganhadorWhatsapp,
      'ganhador_endereco': ganhadorEndereco,
      'ganhador_comprovante_base64': ganhadorComprovanteBase64,
      'ganhador_codigo_vendedor': ganhadorCodigoPromotor,
      if (ticketId != null) 'ticket_id': ticketId,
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
  final String? logoBase64;
  final String pixBase64;
  final String chavePix;
  final List<Prize> prizes;
  final String regulamento;
  final String descricaoSorteio;
  final DateTime dataSorteio;
  final String status;
  final List<Winner>? ganhadores;
  final List<Promoter>? promotores;
  final List<int>? numerosVendidos;
  final Map<String, int>? ranking;

  Raffle({
    required this.id,
    required this.slug,
    required this.titulo,
    required this.descricao,
    required this.valorCota,
    required this.fotoBase64,
    this.logoBase64,
    required this.pixBase64,
    this.chavePix = '', // default empty for backward compatibility
    required this.prizes,
    required this.regulamento,
    this.descricaoSorteio = '',
    required this.dataSorteio,
    this.status = 'aberta',
    this.ganhadores,
    this.promotores,
    this.numerosVendidos,
    this.ranking,
  });

  Raffle copyWith({
    String? id,
    String? slug,
    String? titulo,
    String? descricao,
    double? valorCota,
    String? fotoBase64,
    String? logoBase64,
    String? pixBase64,
    String? chavePix,
    List<Prize>? prizes,
    String? regulamento,
    String? descricaoSorteio,
    DateTime? dataSorteio,
    String? status,
    List<Winner>? ganhadores,
    List<Promoter>? promotores,
    List<int>? numerosVendidos,
    Map<String, int>? ranking,
  }) {
    return Raffle(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      valorCota: valorCota ?? this.valorCota,
      fotoBase64: fotoBase64 ?? this.fotoBase64,
      logoBase64: logoBase64 ?? this.logoBase64,
      pixBase64: pixBase64 ?? this.pixBase64,
      chavePix: chavePix ?? this.chavePix,
      prizes: prizes ?? this.prizes,
      regulamento: regulamento ?? this.regulamento,
      descricaoSorteio: descricaoSorteio ?? this.descricaoSorteio,
      dataSorteio: dataSorteio ?? this.dataSorteio,
      status: status ?? this.status,
      ganhadores: ganhadores ?? this.ganhadores,
      promotores: promotores ?? this.promotores,
      numerosVendidos: numerosVendidos ?? this.numerosVendidos,
      ranking: ranking ?? this.ranking,
    );
  }

  factory Raffle.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;

    List<Prize> parsedPrizes = [];
    if (data.containsKey('prizes') && data['prizes'] is List) {
      parsedPrizes = (data['prizes'] as List)
          .map((p) => Prize.fromMap(p))
          .toList();
    } else if (data.containsKey('premiacao')) {
      parsedPrizes = [
        Prize(
          colocacao: 1,
          descricao: data['premiacao'] ?? '',
          fotoBase64: data['foto_base64'] ?? '',
        ),
      ];
    }

    List<Winner>? parsedWinners;
    if (data.containsKey('ganhadores') && data['ganhadores'] is List) {
      parsedWinners = (data['ganhadores'] as List)
          .map((w) => Winner.fromMap(w))
          .toList();
    } else if (data['ganhador_nome'] != null) {
      // Backward compatibility for old single winner structure
      parsedWinners = [
        Winner(
          prizeColocacao: 1,
          prizeDescricao: parsedPrizes.isNotEmpty
              ? parsedPrizes.first.descricao
              : 'Prêmio Principal',
          ganhadorNome: data['ganhador_nome'],
          numeroSorteado: data['numero_sorteado'] ?? 0,
          ganhadorWhatsapp: data['ganhador_whatsapp'] ?? '',
          ganhadorEndereco: data['ganhador_endereco'] ?? '',
          ganhadorComprovanteBase64: data['ganhador_comprovante_base64'] ?? '',
          ganhadorCodigoPromotor: data['ganhador_codigo_vendedor'],
        ),
      ];
    }

    List<Promoter>? parsedPromotores;
    if (data.containsKey('promotores') && data['promotores'] is List) {
      parsedPromotores = (data['promotores'] as List)
          .map((p) => Promoter.fromMap(p))
          .toList();
    }

    List<int>? parsedNumerosVendidos;
    if (data.containsKey('numerosVendidos') &&
        data['numerosVendidos'] is List) {
      parsedNumerosVendidos = List<int>.from(data['numerosVendidos']);
    }

    Map<String, int>? parsedRanking;
    if (data.containsKey('ranking') && data['ranking'] is Map) {
      parsedRanking = (data['ranking'] as Map).map(
        (k, v) => MapEntry(k as String, v as int),
      );
    }

    return Raffle(
      id: doc.id,
      slug: data['slug'] ?? '',
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      valorCota: (data['valor_cota'] ?? 0).toDouble(),
      fotoBase64: data['foto_base64'] ?? '',
      logoBase64: data['logo_base64'],
      pixBase64: data['pix_base64'] ?? '',
      chavePix: data['chave_pix'] ?? '',
      prizes: parsedPrizes,
      regulamento: data['regulamento'] ?? '',
      descricaoSorteio: data['descricao_sorteio'] ?? '',
      dataSorteio:
          (data['data_sorteio'] as Timestamp?)?.toDate() ??
          DateTime.now().add(const Duration(days: 7)),
      status: data['status'] ?? 'aberta',
      ganhadores: parsedWinners,
      promotores: parsedPromotores,
      numerosVendidos: parsedNumerosVendidos,
      ranking: parsedRanking,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'slug': slug,
      'titulo': titulo,
      'descricao': descricao,
      'valor_cota': valorCota,
      'foto_base64': fotoBase64,
      if (logoBase64 != null) 'logo_base64': logoBase64,
      'pix_base64': pixBase64,
      'chave_pix': chavePix,
      'prizes': prizes.map((p) => p.toMap()).toList(),
      'regulamento': regulamento,
      'descricao_sorteio': descricaoSorteio,
      'data_sorteio': Timestamp.fromDate(dataSorteio),
      'status': status,
      if (ganhadores != null)
        'ganhadores': ganhadores!.map((w) => w.toMap()).toList(),
      if (promotores != null)
        'promotores': promotores!.map((p) => p.toMap()).toList(),
      'numerosVendidos': numerosVendidos ?? <int>[],
      'ranking': ranking ?? <String, int>{},
    };
  }
}
