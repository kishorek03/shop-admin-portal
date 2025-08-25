class Order {
  final int? id;
  final int? paymentMethodId;
  final double? totalAmount;
  final List<OrderItem>? items;

  Order({
    this.id,
    this.paymentMethodId,
    this.totalAmount,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final double? totalAmount = (json['totalAmount'] ?? json['amount'])?.toDouble();
    final List<dynamic>? sales = json['sales'] as List<dynamic>?;
    final List<OrderItem>? parsedItems = sales
        ?.map((x) => OrderItem.fromJson(x as Map<String, dynamic>))
        .toList();
    return Order(
      id: json['id'] as int?,
      paymentMethodId: json['paymentMethodId'] as int?,
      totalAmount: totalAmount,
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'paymentMethodId': paymentMethodId,
      'totalAmount': totalAmount,
      'sales': items?.map((x) => x.toJson()).toList(),
    };
  }

  Order copyWith({
    int? id,
    int? paymentMethodId,
    double? totalAmount,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
    );
  }
}

class OrderItem {
  final int? id;
  final int? productId;
  final int? flavourId;
  final int? addOnId;
  final int? quantity;
  final double? amount;
  final double? salePrice;
  final bool? parcel;
  final int? orderId;
  final DateTime? createdAt;

  OrderItem({
    this.id,
    this.productId,
    this.flavourId,
    this.addOnId,
    this.quantity,
    this.amount,
    this.salePrice,
    this.parcel,
    this.orderId,
    this.createdAt,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final String? createdAtStr = json['createdAt'] as String?;
    return OrderItem(
      id: json['id'] as int?,
      productId: json['productId'] as int?,
      flavourId: json['flavourId'] as int?,
      addOnId: json['addOnId'] as int?,
      quantity: json['quantity'] as int?,
      amount: (json['amount'] ?? json['totalAmount'])?.toDouble(),
      salePrice: (json['salePrice'] ?? json['price'])?.toDouble(),
      parcel: json['parcel'] as bool?,
      orderId: json['orderId'] as int?,
      createdAt: createdAtStr != null ? DateTime.parse(createdAtStr) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'flavourId': flavourId,
      'addOnId': addOnId,
      'quantity': quantity,
      'amount': amount,
      'salePrice': salePrice,
      'parcel': parcel,
      'orderId': orderId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
