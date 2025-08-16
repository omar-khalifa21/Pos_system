class Reservation {
  final int? id;
  
  final String customerName;
  final String phoneNumber;
  final String orderDetails;
  final double totalPrice;
  final double paidAmount;
  final String pickupTime;
  final String createdBy;
  

  Reservation({
    this.id,
    
    required this.customerName,
    required this.phoneNumber,
    required this.orderDetails,
    required this.totalPrice,
    required this.paidAmount,
    required this.pickupTime,
    required this.createdBy,
   
  });

  factory Reservation.fromMap(Map<String, dynamic> map) => Reservation(
    id: map['id'],
  
    customerName: map['customerName'],
    phoneNumber: map['phoneNumber'],
    orderDetails: map['orderDetails'],
    totalPrice: map['totalPrice'],
    paidAmount: map['paidAmount'],
    pickupTime: map['pickupTime'],
    createdBy: map['CreatedBy'],
    
  );

  Map<String, dynamic> toMap() => {
    'id': id,
 
    'customerName': customerName,
    'phoneNumber': phoneNumber,
    'orderDetails': orderDetails,
    'totalPrice': totalPrice,
    'paidAmount': paidAmount,
    'pickupTime': pickupTime,
    'CreatedBy': createdBy,
    
  };
}

