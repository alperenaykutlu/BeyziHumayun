import '../domain/order.dart';
import '../domain/repositories/order_repository.dart';

final class OrderService {
  const OrderService(this._repository);

  final OrderRepository _repository;

  Future<ToyOrder> createOrder({
    required String userId,
    required List<OrderItemSnapshot> items,
    required OrderAddress address,
    double discount = 0.0,
    String? rewardClaimId,
  }) {
    return _repository.createOrder(
      userId: userId,
      items: items,
      address: address,
      discount: discount,
      rewardClaimId: rewardClaimId,
    );
  }

  Future<List<ToyOrder>> getUserOrders(String userId) =>
      _repository.getUserOrders(userId);

  Future<ToyOrder?> getOrderById(String orderId, String userId) =>
      _repository.getOrderById(orderId, userId);

  Map<String, Object?> previewOrder({
    required List<OrderItemSnapshot> items,
    double discount = 0.0,
    bool isRewardOrder = false,
  }) {
    double subtotal = 0.0;
    for (final item in items) {
      subtotal += item.totalPrice;
    }

    final effectiveDiscount = isRewardOrder ? subtotal : discount;
    final shippingFee = (subtotal >= 300.0 || isRewardOrder) ? 0.0 : 49.90;
    final totalAmount = (subtotal - effectiveDiscount + shippingFee).clamp(0.0, 999999.0);

    return {
      'subtotal': subtotal,
      'discount': effectiveDiscount,
      'shippingFee': shippingFee,
      'totalAmount': totalAmount,
      'isFreeShipping': shippingFee == 0.0,
      'isRewardOrder': isRewardOrder,
      'itemCount': items.fold<int>(0, (sum, i) => sum + i.quantity),
    };
  }
}
