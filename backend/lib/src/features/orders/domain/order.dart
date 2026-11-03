enum OrderStatus {
  pending('pending'),
  confirmed('confirmed'),
  preparing('preparing'),
  shipped('shipped'),
  delivered('delivered'),
  cancelled('cancelled');

  const OrderStatus(this.value);
  final String value;

  static OrderStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return OrderStatus.pending;
  }
}

final class OrderAddress {
  const OrderAddress({
    required this.fullName,
    required this.phoneNumber,
    required this.city,
    required this.district,
    required this.addressLine,
    this.postalCode,
    this.latitude,
    this.longitude,
  });

  final String fullName;
  final String phoneNumber;
  final String city;
  final String district;
  final String addressLine;
  final String? postalCode;
  final double? latitude;
  final double? longitude;

  Map<String, Object?> toJson() => {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'city': city,
        'district': district,
        'addressLine': addressLine,
        if (postalCode != null) 'postalCode': postalCode,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  factory OrderAddress.fromJson(Map<String, Object?> json) {
    return OrderAddress(
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      city: json['city'] as String? ?? '',
      district: json['district'] as String? ?? '',
      addressLine: json['addressLine'] as String? ?? '',
      postalCode: json['postalCode'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}

final class OrderItemSnapshot {
  const OrderItemSnapshot({
    required this.toyId,
    required this.toyName,
    required this.unitPrice,
    required this.quantity,
    required this.imageUrl,
  });

  final String toyId;
  final String toyName;
  final double unitPrice;
  final int quantity;
  final String imageUrl;

  double get totalPrice => unitPrice * quantity;

  Map<String, Object?> toJson() => {
        'toyId': toyId,
        'toyName': toyName,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'imageUrl': imageUrl,
        'totalPrice': totalPrice,
      };

  factory OrderItemSnapshot.fromJson(Map<String, Object?> json) {
    return OrderItemSnapshot(
      toyId: json['toyId'] as String? ?? '',
      toyName: json['toyName'] as String? ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: json['imageUrl'] as String? ?? '',
    );
  }
}

final class ToyOrder {
  const ToyOrder({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.totalAmount,
    required this.address,
    required this.status,
    required this.carrier,
    required this.trackingNumber,
    this.rewardClaimId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final List<OrderItemSnapshot> items;
  final double subtotal;
  final double discount;
  final double shippingFee;
  final double totalAmount;
  final OrderAddress address;
  final OrderStatus status;
  final String? carrier;
  final String? trackingNumber;
  final String? rewardClaimId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRewardOrder => rewardClaimId != null && rewardClaimId!.isNotEmpty;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'shippingFee': shippingFee,
        'totalAmount': totalAmount,
        'address': address.toJson(),
        'status': status.value,
        if (carrier != null) 'carrier': carrier,
        if (trackingNumber != null) 'trackingNumber': trackingNumber,
        if (rewardClaimId != null) 'rewardClaimId': rewardClaimId,
        'isRewardOrder': isRewardOrder,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}
