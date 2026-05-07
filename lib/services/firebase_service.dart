import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import 'dart:math';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users
  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return AppUser.fromFirestore(doc);
    }
    return null;
  }

  Future<void> createUserProfile(AppUser user) async {
    await _db.collection('users').doc(user.id).set(user.toFirestore());
  }

  Future<void> updateUserProfile(AppUser user) async {
    await _db.collection('users').doc(user.id).update(user.toFirestore());
  }

  // Rifas
  Stream<List<Raffle>> getRaffles() {
    return _db.collection('raffles').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Raffle.fromFirestore(doc)).toList());
  }

  Future<void> addRaffle(Raffle raffle) {
    return _db.collection('raffles').add(raffle.toFirestore());
  }

  Future<void> updateRaffle(Raffle raffle) {
    return _db.collection('raffles').doc(raffle.id).update(raffle.toFirestore());
  }

  // Tickets
  Future<List<int>> purchaseTicket(String raffleId, Ticket ticket) {
    final raffleRef = _db.collection('raffles').doc(raffleId);

    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(raffleRef);
      if (!snapshot.exists) {
        throw Exception("Raffle does not exist!");
      }

      // Get all ticket numbers for this raffle
      final ticketsSnapshot =
          await raffleRef.collection('tickets').get();
      final existingNumbers = ticketsSnapshot.docs
          .map((doc) => doc.data()['numeros'] as List<dynamic>)
          .expand((numbers) => numbers)
          .toSet();

      // Generate unique random numbers
      final random = Random();
      final newNumbers = <int>{};
      while (newNumbers.length < ticket.quantidade) {
        final number = random.nextInt(1000);
        if (!existingNumbers.contains(number)) {
          newNumbers.add(number);
        }
      }
      
      final newTicket = Ticket(
        id: '', // Firestore will generate
        nome: ticket.nome,
        whatsapp: ticket.whatsapp,
        endereco: ticket.endereco,
        quantidade: ticket.quantidade,
        comprovanteBase64: ticket.comprovanteBase64,
        numeros: newNumbers.toList(),
        codigoVendedor: ticket.codigoVendedor,
      );

      // Add the new ticket to the subcollection
      final newTicketRef = raffleRef.collection('tickets').doc();
      transaction.set(newTicketRef, newTicket.toFirestore());
      
      return newNumbers.toList();
    });
  }
  
  Stream<List<Ticket>> getTickets(String raffleId) {
    return _db
        .collection('raffles')
        .doc(raffleId)
        .collection('tickets')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Stream<List<MapEntry<String, int>>> getRanking(String raffleId) {
    return _db
        .collection('raffles')
        .doc(raffleId)
        .collection('tickets')
        .snapshots()
        .map((snapshot) {
          final Map<String, int> counts = {};
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final codigoVendedor = data['codigoVendedor'] as String?;
            if (codigoVendedor != null && codigoVendedor.isNotEmpty) {
              final qtde = data['quantidade'] as int? ?? 0;
              counts[codigoVendedor] = (counts[codigoVendedor] ?? 0) + qtde;
            }
          }
          final sortedList = counts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return sortedList;
        });
  }
  
  Future<void> validatePayment(String raffleId, String ticketId) {
    return _db
        .collection('raffles')
        .doc(raffleId)
        .collection('tickets')
        .doc(ticketId)
        .update({'pago': true});
  }

  Future<void> drawWinner(String raffleId) {
    final raffleRef = _db.collection('raffles').doc(raffleId);

    return _db.runTransaction((transaction) async {
      final raffleSnapshot = await transaction.get(raffleRef);
      if (!raffleSnapshot.exists) {
        throw Exception("Raffle does not exist!");
      }

      final ticketsSnapshot = await raffleRef
          .collection('tickets')
          .get();
          
      if (ticketsSnapshot.docs.isEmpty) {
        throw Exception("Nenhum bilhete encontrado para o sorteio!");
      }

      final allTickets = ticketsSnapshot.docs
          .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
          .toList();
      
      final allNumbers = allTickets.expand((ticket) => ticket.numeros).toList();
      final winningNumber = allNumbers[Random().nextInt(allNumbers.length)];

      final winner = allTickets.firstWhere((ticket) => ticket.numeros.contains(winningNumber));

      String maskMiddle(String text, int keepFirst, int keepLast) {
        if (text.length <= keepFirst + keepLast) return text;
        final start = text.substring(0, keepFirst);
        final end = text.substring(text.length - keepLast);
        final masked = '*' * (text.length - keepFirst - keepLast);
        return '$start$masked$end';
      }

      transaction.update(raffleRef, {
        'status': 'fechada',
        'ganhador_nome': winner.nome,
        'numero_sorteado': winningNumber,
        'ganhador_whatsapp': maskMiddle(winner.whatsapp, 4, 4),
        'ganhador_endereco': maskMiddle(winner.endereco, 8, 8),
        'ganhador_comprovante_base64': winner.comprovanteBase64,
      });
    });
  }
}
