import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/orders/domain/order.dart';

void main() {
  group('Order Domain Tests', () {
    test('OrderItemSnapshot calculates total price correctly', () {
      const item = OrderItemSnapshot(
        toyId: 'toy_1',
        toyName: 'Yarış Arabası',
        unitPrice: 150.0,
        quantity: 2,
        imageUrl: 'http://example.com/toy.png',
      );

      expect(item.totalPrice, equals(300.0));
    });

    test('Order calculation with shipping and discount', () {
      const item = OrderItemSnapshot(
        toyId: 'toy_1',
        toyName: 'Yarış Arabası',
        unitPrice: 200.0,
        quantity: 1,
        imageUrl: 'http://example.com/toy.png',
      );

      const discount = 50.0;
      final subtotal = item.totalPrice; // 200.0
      final shippingFee = subtotal >= 300.0 ? 0.0 : 49.90; // 49.90
      final total = subtotal - discount + shippingFee; // 199.90

      expect(subtotal, equals(200.0));
      expect(shippingFee, equals(49.90));
      expect(total, closeTo(199.90, 0.001));
    });
  });
}
