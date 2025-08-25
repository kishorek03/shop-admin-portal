class Expense {
  final int? id;
  final String? item;
  final double? quantity;
  final double? amount;
  final int? unitId;
  final String? unitName;
  final int? categoryId;
  final String? categoryName;
  final int? paymentMethodId;
  final String? paymentMethodName;
  final String? remarks;
  final DateTime? createdAt;

  Expense({
    this.id,
    this.item,
    this.quantity,
    this.amount,
    this.unitId,
    this.unitName,
    this.categoryId,
    this.categoryName,
    this.paymentMethodId,
    this.paymentMethodName,
    this.remarks,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as int?,
      item: json['item'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble(),
      amount: (json['amount'] as num?)?.toDouble(),
      unitId: json['unitId'] as int?,
      unitName: json['unitName'] as String?,
      categoryId: json['categoryId'] as int?,
      categoryName: json['categoryName'] as String?,
      paymentMethodId: json['paymentMethodId'] as int?,
      paymentMethodName: json['paymentMethodName'] as String?,
      remarks: json['remarks'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item': item,
      'quantity': quantity,
      'amount': amount,
      'unitId': unitId,
      'unitName': unitName,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'paymentMethodId': paymentMethodId,
      'paymentMethodName': paymentMethodName,
      'remarks': remarks,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Expense copyWith({
    int? id,
    String? item,
    double? quantity,
    double? amount,
    int? unitId,
    String? unitName,
    int? categoryId,
    String? categoryName,
    int? paymentMethodId,
    String? paymentMethodName,
    String? remarks,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      unitId: unitId ?? this.unitId,
      unitName: unitName ?? this.unitName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentMethodName: paymentMethodName ?? this.paymentMethodName,
      remarks: remarks ?? this.remarks,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
