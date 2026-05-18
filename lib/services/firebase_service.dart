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
    return _db
        .collection('raffles')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Raffle.fromFirestore(doc)).toList(),
        );
  }

  Future<void> addRaffle(Raffle raffle) {
    return _db.collection('raffles').add(raffle.toFirestore());
  }

  Future<Raffle?> getRaffleById(String id) async {
    final doc = await _db.collection('raffles').doc(id).get();
    if (doc.exists) {
      return Raffle.fromFirestore(doc);
    }
    return null;
  }

  Future<Raffle?> getRaffleBySlug(String slug) async {
    final query = await _db
        .collection('raffles')
        .where('slug', isEqualTo: slug)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      return Raffle.fromFirestore(query.docs.first);
    }
    return null;
  }

  Future<void> updateRaffle(Raffle raffle) {
    return _db
        .collection('raffles')
        .doc(raffle.id)
        .update(raffle.toFirestore());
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
      final ticketsSnapshot = await raffleRef.collection('tickets').get();
      final existingNumbers = ticketsSnapshot.docs
          .map((doc) => doc.data()['numeros'] as List<dynamic>)
          .expand((numbers) => numbers)
          .toSet();

      // Generate unique random numbers
      final random = Random();
      final newNumbers = <int>{};
      const int maxNumbers = 10000; // Increased range to 10.000

      if (existingNumbers.length + ticket.quantidade > maxNumbers) {
        throw Exception(
          "Desculpe, não há números suficientes disponíveis para esta rifa.",
        );
      }

      while (newNumbers.length < ticket.quantidade) {
        final number = random.nextInt(maxNumbers);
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
        codigoPromotor: ticket.codigoPromotor,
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
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Ticket>> getTicketsBySeller(String raffleId, String sellerCode) {
    return _db
        .collection('raffles')
        .doc(raffleId)
        .collection('tickets')
        .where('codigoVendedor', isEqualTo: sellerCode)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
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

      final ticketsSnapshot = await raffleRef.collection('tickets').get();

      if (ticketsSnapshot.docs.isEmpty) {
        throw Exception("Nenhum bilhete encontrado para o sorteio!");
      }

      final data = raffleSnapshot.data() as Map<String, dynamic>?;
      final List<dynamic> rawPrizes = data?['prizes'] ?? [];
      final int numPrizes = rawPrizes.isEmpty ? 1 : rawPrizes.length;

      final allTickets = ticketsSnapshot.docs
          .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
          .toList();

      final allNumbers = allTickets.expand((ticket) => ticket.numeros).toList();
      if (allNumbers.isEmpty) {
        throw Exception("Nenhum número foi vendido para esta rifa!");
      }

      final random = Random();
      final Set<int> drawnNumbers = {};
      final int winnersToDraw = min(numPrizes, allNumbers.length);

      while (drawnNumbers.length < winnersToDraw) {
        drawnNumbers.add(allNumbers[random.nextInt(allNumbers.length)]);
      }

      final List<Map<String, dynamic>> ganhadores = [];
      final drawnList = drawnNumbers.toList();

      for (int i = 0; i < winnersToDraw; i++) {
        final winningNumber = drawnList[i];
        final winnerTicket = allTickets.firstWhere(
          (ticket) => ticket.numeros.contains(winningNumber),
        );

        final prizeData = i < rawPrizes.length
            ? (rawPrizes[i] as Map<String, dynamic>)
            : {};
        final prizeDescricao = prizeData['descricao'] ?? 'Prêmio ${i + 1}';
        final prizeColocacao = prizeData['colocacao'] ?? i + 1;

        ganhadores.add({
          'prize_colocacao': prizeColocacao,
          'prize_descricao': prizeDescricao,
          'ganhador_nome': winnerTicket.nome,
          'numero_sorteado': winningNumber,
          'ganhador_whatsapp': winnerTicket.whatsapp,
          'ganhador_endereco': winnerTicket.endereco,
          'ganhador_comprovante_base64': winnerTicket.comprovanteBase64,
          'ganhador_codigo_vendedor': winnerTicket.codigoPromotor,
        });
      }

      transaction.update(raffleRef, {
        'status': 'fechada',
        'ganhadores': ganhadores,
      });
    });
  }
}
