class Ticket {
  final String id;
  final String nome;
  final String whatsapp;
  final String endereco;
  final int quantidade;
  final String comprovanteBase64;
  final bool pago;
  final List<int> numeros;
  final String? codigoVendedor;

  Ticket({
    required this.id,
    required this.nome,
    required this.whatsapp,
    required this.endereco,
    required this.quantidade,
    required this.comprovanteBase64,
    this.pago = false,
    required this.numeros,
    this.codigoVendedor,
  });

 factory Ticket.fromFirestore(Map<String, dynamic> data, String id) {
    return Ticket(
      id: id,
      nome: data['nome'] ?? '',
      whatsapp: data['whatsapp'] ?? '',
      endereco: data['endereco'] ?? '',
      quantidade: data['quantidade'] ?? 0,
      comprovanteBase64: data['comprovante_base64'] ?? '',
      pago: data['pago'] ?? false,
      numeros: List<int>.from(data['numeros'] ?? []),
      codigoVendedor: data['codigoVendedor'],
    );
  }


  Map<String, dynamic> toFirestore() {
    return {
      'nome': nome,
      'whatsapp': whatsapp,
      'endereco': endereco,
      'quantidade': quantidade,
      'comprovante_base64': comprovanteBase64,
      'pago': pago,
      'numeros': numeros,
      if (codigoVendedor != null && codigoVendedor!.isNotEmpty) 'codigoVendedor': codigoVendedor,
    };
  }
}
