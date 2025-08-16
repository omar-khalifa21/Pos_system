class Order {
  final int? id;
  final int userId;
  final String timestamp;
  final double totalAmount;
  final double paidAmount;
  // Add payment method field
  final String paymentMethod;



  Order({this.id, required this.userId, required this.timestamp, required this.totalAmount, required this.paymentMethod, required this.paidAmount});

  factory Order.fromMap(Map<String, dynamic> map) => Order(
    id: map['id'],
    userId: map['userId'],
    timestamp: map['timestamp'],
    totalAmount: map['totalAmount'],
    paidAmount: map['paidAmount'],
    paymentMethod: map['payment_method'] ?? 'cash',
    // Default to 'cash' if not provided
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'timestamp': timestamp,
    'totalAmount': totalAmount,
    'paidAmount': paidAmount,
    'payment_method': paymentMethod, // Include payment method in the map
  };
}