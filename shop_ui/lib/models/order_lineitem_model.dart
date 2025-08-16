class OrderLineItem {
  final int? id;
  final int orderId;
  final int itemId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? createdAt;

  OrderLineItem({
    this.id,
    required this.orderId,
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'orderId': orderId,
      'itemId': itemId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
    };

    if (id != null) {
      map['id'] = id!;
    }

    if (createdAt != null) {
      map['createdAt'] = createdAt!;
    }

    return map;
  }

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      id: map['id'] as int?,
      orderId: map['orderId'] as int,
      itemId: map['itemId'] as int,
      quantity: map['quantity'] as int,
      unitPrice: map['unitPrice'] is int
          ? (map['unitPrice'] as int).toDouble()
          : map['unitPrice'] as double,
      totalPrice: map['totalPrice'] is int
          ? (map['totalPrice'] as int).toDouble()
          : map['totalPrice'] as double,
      createdAt: map['createdAt'] as String?,
    );
  }
}
