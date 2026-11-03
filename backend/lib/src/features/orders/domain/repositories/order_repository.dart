import '../order.dart';

abstract interface class OrderRepository {
  Future<ToyOrder> createOrder({
    required String userId,
    required List<OrderItemSnapshot> items,
    required OrderAddress address,
    double discount = 0.0,
    String? rewardClaimId,
  });
  Future<List<ToyOrder>> getUserOrders(String userId);
  Future<ToyOrder?> getOrderById(String orderId, String userId);
}
