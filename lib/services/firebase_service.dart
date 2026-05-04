import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/raffle.dart';
import '../models/ticket.dart';
import 'dart:math';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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
  Future<void> purchaseTicket(String raffleId, Ticket ticket) {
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
      );

      // Add the new ticket to the subcollection
      final newTicketRef = raffleRef.collection('tickets').doc();
      transaction.set(newTicketRef, newTicket.toFirestore());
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
          .where('pago', isEqualTo: true)
          .get();
          
      if (ticketsSnapshot.docs.isEmpty) {
        throw Exception("No paid tickets to draw from!");
      }

      final paidTickets = ticketsSnapshot.docs
          .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
          .toList();
      
      final allNumbers = paidTickets.expand((ticket) => ticket.numeros).toList();
      final winningNumber = allNumbers[Random().nextInt(allNumbers.length)];

      final winner = paidTickets.firstWhere((ticket) => ticket.numeros.contains(winningNumber));

      transaction.update(raffleRef, {
        'status': 'fechada',
        'ganhador_nome': winner.nome,
        'numero_sorteado': winningNumber,
      });
    });
  }
}
