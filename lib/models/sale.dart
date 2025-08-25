class Sale {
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

  Sale({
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

  factory Sale.fromJson(Map<String, dynamic> json) {
    final String? createdAtStr = json['createdAt'] as String?;
    return Sale(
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

  Sale copyWith({
    int? id,
    int? productId,
    int? flavourId,
    int? addOnId,
    int? quantity,
    double? amount,
    double? salePrice,
    bool? parcel,
    int? orderId,
    DateTime? createdAt,
  }) {
    return Sale(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      flavourId: flavourId ?? this.flavourId,
      addOnId: addOnId ?? this.addOnId,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      salePrice: salePrice ?? this.salePrice,
      parcel: parcel ?? this.parcel,
      orderId: orderId ?? this.orderId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
