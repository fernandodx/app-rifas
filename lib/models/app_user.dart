import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String email;
  final String nome;
  final String telefone;
  final String role; // 'user' or 'admin'

  AppUser({
    required this.id,
    required this.email,
    this.nome = '',
    this.telefone = '',
    this.role = 'user',
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      email: data['email'] ?? '',
      nome: data['nome'] ?? '',
      telefone: data['telefone'] ?? '',
      role: data['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'nome': nome,
      'telefone': telefone,
      'role': role,
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? nome,
    String? telefone,
    String? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      nome: nome ?? this.nome,
      telefone: telefone ?? this.telefone,
      role: role ?? this.role,
    );
  }
}
