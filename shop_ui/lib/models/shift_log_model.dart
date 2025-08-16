class ShiftLog {
  final int? id;
  final int userId;
  final String shiftDate;
  final String filePath;

  ShiftLog({this.id, required this.userId, required this.shiftDate, required this.filePath});

  factory ShiftLog.fromMap(Map<String, dynamic> map) => ShiftLog(
    id: map['id'],
    userId: map['userId'],
    shiftDate: map['shiftDate'],
    filePath: map['filePath'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'shiftDate': shiftDate,
    'filePath': filePath,
  };
}
