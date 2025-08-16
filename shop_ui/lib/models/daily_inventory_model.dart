class DailyInventory {
  final int? id;
  final String date;

  DailyInventory({this.id, required this.date});

  factory DailyInventory.fromMap(Map<String, dynamic> map) => DailyInventory(
    id: map['id'],
    date: map['date'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'date': date,
  };
}