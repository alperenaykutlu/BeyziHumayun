import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/orders/application/order_service.dart';
import 'package:pinyata_backend/src/features/orders/domain/order.dart';
import 'package:pinyata_backend/src/features/orders/domain/repositories/order_repository.dart';

final class _MockOrderRepo implements OrderRepository {
  @override
  Future<ToyOrder> createOrder({
    required String userId,
    required List<OrderItemSnapshot> items,
    required OrderAddress address,
    double discount = 0.0,
    String? rewardClaimId,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ToyOrder?> getOrderById(String orderId, String userId) async => null;

  @override
  Future<List<ToyOrder>> getUserOrders(String userId) async => [];
}

void main() {
  group('Order Reward and Pricing Tests', () {
    test('previewOrder with isRewardOrder sets totalAmount to 0 and free shipping', () {
      final service = OrderService(_MockOrderRepo());
      final preview = service.previewOrder(
        items: const [
          OrderItemSnapshot(
            toyId: 'toy_1',
            toyName: 'Özel Peluş',
            unitPrice: 250.0,
            quantity: 1,
            imageUrl: 'http://example.com/toy.png',
          ),
        ],
        isRewardOrder: true,
      );

      expect(preview['subtotal'], equals(250.0));
      expect(preview['discount'], equals(250.0));
      expect(preview['shippingFee'], equals(0.0));
      expect(preview['totalAmount'], equals(0.0));
      expect(preview['isRewardOrder'], isTrue);
      expect(preview['isFreeShipping'], isTrue);
    });

    test('previewOrder standard under 300 TL applies 49.90 shipping', () {
      final service = OrderService(_MockOrderRepo());
      final preview = service.previewOrder(
        items: const [
          OrderItemSnapshot(
            toyId: 'toy_1',
            toyName: 'Araba',
            unitPrice: 150.0,
            quantity: 1,
            imageUrl: 'http://example.com/toy.png',
          ),
        ],
        isRewardOrder: false,
      );

      expect(preview['subtotal'], equals(150.0));
      expect(preview['shippingFee'], equals(49.90));
      expect(preview['totalAmount'], closeTo(199.90, 0.01));
    });
  });
}
