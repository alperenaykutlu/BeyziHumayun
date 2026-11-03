import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/order.dart';
import '../domain/repositories/order_repository.dart';

final class FirestoreOrderRepository implements OrderRepository {
  const FirestoreOrderRepository(this._firestore);

  final Firestore _firestore;

  CollectionReference<Map<String, Object?>> get _ordersCol =>
      _firestore.collection('orders');

  CollectionReference<Map<String, Object?>> _userOrdersCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('orders');

  CollectionReference<Map<String, Object?>> _claimsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('rewardClaims');

  CollectionReference<Map<String, Object?>> get _inventoryCol =>
      _firestore.collection('inventory');

  CollectionReference<Map<String, Object?>> get _outboxCol =>
      _firestore.collection('outbox');

  @override
  Future<ToyOrder> createOrder({
    required String userId,
    required List<OrderItemSnapshot> items,
    required OrderAddress address,
    double discount = 0.0,
    String? rewardClaimId,
  }) async {
    if (items.isEmpty) {
      throw const ValidationException('Sipariş için en az bir ürün seçilmelidir.');
    }
    if (address.fullName.trim().isEmpty || address.addressLine.trim().isEmpty) {
      throw const ValidationException('Teslimat adı ve adresi eksiksiz doldurulmalıdır.');
    }

    final orderId = const Uuid().v4();
    final now = DateTime.now().toUtc();

    double subtotal = 0.0;
    for (final item in items) {
      subtotal += item.totalPrice;
    }

    var effectiveDiscount = discount;
    var shippingFee = subtotal >= 300.0 ? 0.0 : 49.90;

    // 100 yumurta ücretsiz oyuncak ödül hakkı kullanımı
    final isRewardOrder = rewardClaimId != null && rewardClaimId.isNotEmpty;
    if (isRewardOrder) {
      effectiveDiscount = subtotal;
      shippingFee = 0.0;
    }

    final totalAmount = (subtotal - effectiveDiscount + shippingFee).clamp(0.0, 999999.0);

    final order = ToyOrder(
      id: orderId,
      userId: userId,
      items: items,
      subtotal: subtotal,
      discount: effectiveDiscount,
      shippingFee: shippingFee,
      totalAmount: totalAmount,
      address: address,
      status: OrderStatus.confirmed,
      carrier: 'Yurtiçi Kargo',
      trackingNumber: 'YK${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      rewardClaimId: rewardClaimId,
      createdAt: now,
      updatedAt: now,
    );

    final orderData = {
      'id': order.id,
      'userId': order.userId,
      'items': order.items.map((i) => i.toJson()).toList(),
      'subtotal': order.subtotal,
      'discount': order.discount,
      'shippingFee': order.shippingFee,
      'totalAmount': order.totalAmount,
      'address': order.address.toJson(),
      'status': order.status.value,
      'carrier': order.carrier,
      'trackingNumber': order.trackingNumber,
      if (order.rewardClaimId != null) 'rewardClaimId': order.rewardClaimId,
      'isRewardOrder': order.isRewardOrder,
      'createdAt': FieldValue.serverTimestamp,
      'updatedAt': FieldValue.serverTimestamp,
    };

    final orderDoc = _ordersCol.doc(orderId);
    final userOrderDoc = _userOrdersCol(userId).doc(orderId);
    final timelineDoc = orderDoc.collection('timeline').doc(const Uuid().v4());
    final outboxDoc = _outboxCol.doc(const Uuid().v4());

    await _firestore.runTransaction((transaction) async {
      // 1. Ödül hakkı kontrolü
      if (isRewardOrder) {
        final claimDoc = _claimsCol(userId).doc(rewardClaimId);
        final claimSnap = await transaction.get(claimDoc);
        if (!claimSnap.exists || claimSnap.data() == null) {
          throw const NotFoundException('Ödül hakkı bulunamadı.');
        }
        final claimData = claimSnap.data()!;
        if (claimData['rewardType'] != 'free_toy_100_eggs' ||
            claimData['status'] == 'fulfilled') {
          throw const ConflictException('Bu ödül hakkı geçersiz veya daha önce kullanılmış.');
        }

        // Ödül hakkını fulfilled yap
        transaction.update(claimDoc, {
          'status': 'fulfilled',
          'orderId': orderId,
          'fulfilledAt': FieldValue.serverTimestamp,
        });
      }

      // 2. Stok kontrolleri ve rezervasyonu
      for (final item in items) {
        final invDoc = _inventoryCol.doc(item.toyId);
        final invSnap = await transaction.get(invDoc);
        if (invSnap.exists && invSnap.data() != null) {
          final currentStock = (invSnap.data()!['stock'] as num?)?.toInt() ?? 0;
          if (currentStock < item.quantity) {
            throw ConflictException('${item.toyName} için yeterli stok bulunmuyor (Kalan: $currentStock).');
          }
          transaction.update(invDoc, {
            'stock': currentStock - item.quantity,
            'updatedAt': FieldValue.serverTimestamp,
          });
        }
      }

      // 3. Sipariş kayıtları
      transaction.set(orderDoc, orderData);
      transaction.set(userOrderDoc, orderData);
      transaction.set(timelineDoc, {
        'status': order.status.value,
        'title': 'Sipariş Alındı',
        'description': isRewardOrder
            ? '100 Yumurta Hediyesi siparişiniz başarıyla oluşturuldu.'
            : 'Siparişiniz başarıyla oluşturuldu ve onaylandı.',
        'createdAt': FieldValue.serverTimestamp,
      });

      // 4. Outbox Event
      transaction.set(outboxDoc, {
        'aggregateId': orderId,
        'eventType': 'OrderCreated',
        'payload': {
          'orderId': orderId,
          'userId': userId,
          'totalAmount': totalAmount,
          'itemCount': items.length,
          'isRewardOrder': isRewardOrder,
        },
        'status': 'pending',
        'retryCount': 0,
        'createdAt': FieldValue.serverTimestamp,
      });
    });

    return order;
  }

  @override
  Future<List<ToyOrder>> getUserOrders(String userId) async {
    final snapshot = await _userOrdersCol(userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _parseOrder(doc.id, doc.data())).toList();
  }

  @override
  Future<ToyOrder?> getOrderById(String orderId, String userId) async {
    final doc = await _ordersCol.doc(orderId).get();
    final data = doc.data();
    if (data == null) return null;
    if (data['userId'] != userId) throw const UnauthorizedException();
    return _parseOrder(doc.id, data);
  }

  ToyOrder _parseOrder(String id, Map<String, Object?> data) {
    final rawItems = (data['items'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    final items = rawItems.map((e) => OrderItemSnapshot.fromJson(e)).toList();
    final rawAddress = (data['address'] as Map<String, Object?>? ?? const {});
    final address = OrderAddress.fromJson(rawAddress);

    return ToyOrder(
      id: id,
      userId: data['userId'] as String,
      items: items,
      subtotal: (data['subtotal'] as num).toDouble(),
      discount: (data['discount'] as num).toDouble(),
      shippingFee: (data['shippingFee'] as num).toDouble(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      address: address,
      status: OrderStatus.parse(data['status']),
      carrier: data['carrier'] as String?,
      trackingNumber: data['trackingNumber'] as String?,
      rewardClaimId: data['rewardClaimId'] as String?,
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
