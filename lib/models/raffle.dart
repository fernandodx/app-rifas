import 'package:cloud_firestore/cloud_firestore.dart';

class Raffle {
  final String id;
  final String slug;
  final String titulo;
  final String descricao;
  final double valorCota;
  final String fotoBase64;
  final String pixBase64;
  final String premiacao;
  final DateTime dataSorteio;
  final String status;
  final String? ganhadorNome;
  final int? numeroSorteado;

  Raffle({
    required this.id,
    required this.slug,
    required this.titulo,
    required this.descricao,
    required this.valorCota,
    required this.fotoBase64,
    required this.pixBase64,
    required this.premiacao,
    required this.dataSorteio,
    this.status = 'aberta',
    this.ganhadorNome,
    this.numeroSorteado,
  });

  factory Raffle.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Raffle(
      id: doc.id,
      slug: data['slug'] ?? '',
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      valorCota: (data['valor_cota'] ?? 0).toDouble(),
      fotoBase64: data['foto_base64'] ?? '',
      pixBase64: data['pix_base64'] ?? '',
      premiacao: data['premiacao'] ?? '',
      dataSorteio: (data['data_sorteio'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 7)),
      status: data['status'] ?? 'aberta',
      ganhadorNome: data['ganhador_nome'],
      numeroSorteado: data['numero_sorteado'],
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
      'premiacao': premiacao,
      'data_sorteio': Timestamp.fromDate(dataSorteio),
      'status': status,
      'ganhador_nome': ganhadorNome,
      'numero_sorteado': numeroSorteado,
    };
  }
}
