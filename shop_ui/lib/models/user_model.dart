class User {
  final int? id;
  final String username;
  final String password;
  final bool isAdmin;
  final double? salary;
  final double? revenueThisMonth;
  final double? deduction;
  final double? bonus;       // ✅ Added
  final double? totalPay;    // ✅ Added

  User({
    this.id,
    required this.username,
    required this.password,
    required this.isAdmin,
    this.salary,
    this.revenueThisMonth,
    this.deduction,
    this.bonus,
    this.totalPay,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'],
        username: map['username'],
        password: map['password'],
        isAdmin: map['isAdmin'] == 1,
        salary: map['salary']?.toDouble(),
        revenueThisMonth: map['revenueThisMonth']?.toDouble(),
        deduction: map['deduction']?.toDouble(),
        bonus: map['bonus']?.toDouble(),           // ✅ Added
        totalPay: map['totalPay']?.toDouble(),     // ✅ Added
      );

  Map<String, dynamic> toMap() {
    double calculatedBonus = (revenueThisMonth != null && revenueThisMonth! >= 200000)
        ? revenueThisMonth! / 100
        : 0.0;

    double calculatedTotalPay = (salary ?? 0) + calculatedBonus - (deduction ?? 0);

    return {
      'id': id,
      'username': username,
      'password': password,
      'isAdmin': isAdmin ? 1 : 0,
      'salary': salary ?? 0,
      'revenueThisMonth': revenueThisMonth ?? 0,
      'deduction': deduction ?? 0,
      'bonus': calculatedBonus,
      'totalPay': calculatedTotalPay,
    };
  }
}
