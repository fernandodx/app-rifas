class Promoter {
  final String id;
  final String nome;

  Promoter({
    required this.id,
    required this.nome,
  });

  factory Promoter.fromMap(Map<String, dynamic> data) {
    return Promoter(
      id: data['id'] ?? '',
      nome: data['nome'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
    };
  }
}
