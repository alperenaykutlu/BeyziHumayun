import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/diamond_wallet.dart';
import '../domain/repositories/diamond_repository.dart';

final class FirestoreDiamondRepository implements DiamondRepository {
  const FirestoreDiamondRepository(this._firestore);

  final Firestore _firestore;

  DocumentReference<Map<String, Object?>> _walletDoc(String userId) =>
      _firestore.collection('users').doc(userId).collection('wallet').doc('current');

  CollectionReference<Map<String, Object?>> _ledgerCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('diamondLedger');

  @override
  Future<DiamondWallet> getOrCreateWallet(String userId) async {
    final docRef = _walletDoc(userId);
    final snapshot = await docRef.get();
    if (snapshot.exists && snapshot.data() != null) {
      return _parseWallet(userId, snapshot.data()!);
    }

    // İlk defa cüzdan açıldığında şartname gereği 25 başlangıç elması tanımlanır.
    return await _firestore.runTransaction<DiamondWallet>((transaction) async {
      final snap = await transaction.get(docRef);
      if (snap.exists && snap.data() != null) {
        return _parseWallet(userId, snap.data()!);
      }

      const initialBalance = 25;
      final now = DateTime.now().toUtc();
      final initialTxId = const Uuid().v4();

      transaction.set(docRef, {
        'userId': userId,
        'balance': initialBalance,
        'version': 1,
        'updatedAt': FieldValue.serverTimestamp,
      });

      final ledgerRef = _ledgerCol(userId).doc(initialTxId);
      transaction.set(ledgerRef, {
        'id': initialTxId,
        'userId': userId,
        'amount': initialBalance,
        'type': DiamondTransactionType.initialGrant.value,
        'description': 'Hoş geldin hediyesi (25 Elmas)',
        'referenceId': 'initial_grant',
        'balanceAfter': initialBalance,
        'createdAt': FieldValue.serverTimestamp,
      });

      return DiamondWallet(
        userId: userId,
        balance: initialBalance,
        updatedAt: now,
        version: 1,
      );
    });
  }

  @override
  Future<List<DiamondLedgerEntry>> getLedger(String userId, {int limit = 50}) async {
    final snapshot = await _ledgerCol(userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => _parseLedgerEntry(doc.id, doc.data())).toList();
  }

  @override
  Future<DiamondWallet> credit({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  }) async {
    if (amount <= 0) {
      throw const ValidationException('Yüklenecek miktar 0 dan büyük olmalıdır.');
    }

    final docRef = _walletDoc(userId);
    return await _firestore.runTransaction<DiamondWallet>((transaction) async {
      final snap = await transaction.get(docRef);
      var currentBalance = 0;
      var version = 1;

      if (!snap.exists || snap.data() == null) {
        // Cüzdan henüz oluşturulmamışsa başlangıç 25 + credit miktarı
        currentBalance = 25;
      } else {
        final data = snap.data()!;
        currentBalance = (data['balance'] as num).toInt();
        version = ((data['version'] as num?)?.toInt() ?? 1) + 1;
      }

      // Idempotency kontrolü: Aynı referenceId daha önce eklenmiş mi?
      if (referenceId != null && referenceId.isNotEmpty) {
        final existingLedger = await _ledgerCol(userId)
            .where('referenceId', isEqualTo: referenceId)
            .limit(1)
            .get();
        if (existingLedger.docs.isNotEmpty) {
          // Zaten işlenmiş, güncel cüzdanı dön
          return DiamondWallet(
            userId: userId,
            balance: currentBalance,
            updatedAt: DateTime.now().toUtc(),
            version: version - 1,
          );
        }
      }

      final newBalance = currentBalance + amount;
      final txId = const Uuid().v4();

      transaction.set(
        docRef,
        {
          'userId': userId,
          'balance': newBalance,
          'version': version,
          'updatedAt': FieldValue.serverTimestamp,
        },
        SetOptions(merge: true),
      );

      final ledgerRef = _ledgerCol(userId).doc(txId);
      transaction.set(ledgerRef, {
        'id': txId,
        'userId': userId,
        'amount': amount,
        'type': type.value,
        'description': description,
        if (referenceId != null) 'referenceId': referenceId,
        'balanceAfter': newBalance,
        'createdAt': FieldValue.serverTimestamp,
      });

      return DiamondWallet(
        userId: userId,
        balance: newBalance,
        updatedAt: DateTime.now().toUtc(),
        version: version,
      );
    });
  }

  @override
  Future<DiamondWallet> debit({
    required String userId,
    required int amount,
    required DiamondTransactionType type,
    required String description,
    String? referenceId,
  }) async {
    if (amount <= 0) {
      throw const ValidationException('Harcama miktarı 0 dan büyük olmalıdır.');
    }

    final docRef = _walletDoc(userId);
    return await _firestore.runTransaction<DiamondWallet>((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw const ConflictException('Cüzdan bulunamadı veya yetersiz bakiye.');
      }

      final data = snap.data()!;
      final currentBalance = (data['balance'] as num).toInt();
      final version = ((data['version'] as num?)?.toInt() ?? 1) + 1;

      if (currentBalance < amount) {
        throw const ConflictException('Yetersiz elmas bakiyesi.');
      }

      // Idempotency: harcama referenceId tekrarı
      if (referenceId != null && referenceId.isNotEmpty) {
        final existingLedger = await _ledgerCol(userId)
            .where('referenceId', isEqualTo: referenceId)
            .limit(1)
            .get();
        if (existingLedger.docs.isNotEmpty) {
          return DiamondWallet(
            userId: userId,
            balance: currentBalance,
            updatedAt: DateTime.now().toUtc(),
            version: version - 1,
          );
        }
      }

      final newBalance = currentBalance - amount;
      final txId = const Uuid().v4();

      transaction.update(docRef, {
        'balance': newBalance,
        'version': version,
        'updatedAt': FieldValue.serverTimestamp,
      });

      final ledgerRef = _ledgerCol(userId).doc(txId);
      transaction.set(ledgerRef, {
        'id': txId,
        'userId': userId,
        'amount': -amount,
        'type': type.value,
        'description': description,
        if (referenceId != null) 'referenceId': referenceId,
        'balanceAfter': newBalance,
        'createdAt': FieldValue.serverTimestamp,
      });

      return DiamondWallet(
        userId: userId,
        balance: newBalance,
        updatedAt: DateTime.now().toUtc(),
        version: version,
      );
    });
  }

  DiamondWallet _parseWallet(String userId, Map<String, Object?> data) {
    return DiamondWallet(
      userId: userId,
      balance: (data['balance'] as num).toInt(),
      updatedAt: _toDateTime(data['updatedAt']),
      version: ((data['version'] as num?)?.toInt()) ?? 1,
    );
  }

  DiamondLedgerEntry _parseLedgerEntry(String id, Map<String, Object?> data) {
    return DiamondLedgerEntry(
      id: id,
      userId: data['userId'] as String,
      amount: (data['amount'] as num).toInt(),
      type: DiamondTransactionType.parse(data['type']),
      description: (data['description'] as String?) ?? '',
      referenceId: data['referenceId'] as String?,
      balanceAfter: (data['balanceAfter'] as num).toInt(),
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
