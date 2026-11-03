import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/orders/application/order_service.dart';
import '../../features/orders/domain/order.dart';

Handler createOrderRoutes(OrderService orderService) {
  final router = Router();

  router.post('/preview', (Request request) async {
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final rawItems = (json['items'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    final items = rawItems.map((e) => OrderItemSnapshot.fromJson(e)).toList();
    final discount = (json['discount'] as num?)?.toDouble() ?? 0.0;
    final isRewardOrder = json['isRewardOrder'] == true || json['rewardClaimId'] != null;

    final preview = orderService.previewOrder(
      items: items,
      discount: discount,
      isRewardOrder: isRewardOrder,
    );
    return jsonResponse(preview);
  });

  router.post('/', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final rawItems = (json['items'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    final items = rawItems.map((e) => OrderItemSnapshot.fromJson(e)).toList();

    final rawAddress = json['address'] as Map<String, Object?>?;
    if (rawAddress == null) throw const ValidationException('Teslimat adresi zorunludur.');
    final address = OrderAddress.fromJson(rawAddress);

    final discount = (json['discount'] as num?)?.toDouble() ?? 0.0;
    final rewardClaimId = json['rewardClaimId'] as String?;

    final order = await orderService.createOrder(
      userId: user.uid,
      items: items,
      address: address,
      discount: discount,
      rewardClaimId: rewardClaimId,
    );
    return jsonResponse(order.toJson(), statusCode: 201);
  });

  router.get('/', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final orders = await orderService.getUserOrders(user.uid);
    return jsonResponse({'orders': orders.map((o) => o.toJson()).toList()});
  });

  router.get('/<orderId>', (Request request, String orderId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final order = await orderService.getOrderById(orderId, user.uid);
    if (order == null) throw const NotFoundException('Sipariş bulunamadı.');
    return jsonResponse(order.toJson());
  });

  router.get('/<orderId>/summary', (Request request, String orderId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final order = await orderService.getOrderById(orderId, user.uid);
    if (order == null) throw const NotFoundException('Sipariş bulunamadı.');
    return jsonResponse({
      'id': order.id,
      'status': order.status.value,
      'itemCount': order.items.length,
      'totalAmount': order.totalAmount,
      'isRewardOrder': order.isRewardOrder,
      'recipient': order.address.fullName,
      'city': order.address.city,
      'createdAt': order.createdAt.toIso8601String(),
    });
  });

  router.get('/<orderId>/tracking', (Request request, String orderId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final order = await orderService.getOrderById(orderId, user.uid);
    if (order == null) throw const NotFoundException('Sipariş bulunamadı.');
    return jsonResponse({
      'orderId': order.id,
      'carrier': order.carrier ?? 'Yurtiçi Kargo',
      'trackingNumber': order.trackingNumber ?? 'Henüz kargolanmadı',
      'status': order.status.value,
      'estimatedDelivery': order.createdAt.add(const Duration(days: 3)).toIso8601String(),
    });
  });

  return router.call;
}
