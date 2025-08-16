class TourismCompany {
  final int? id;
  final String name;
  final double percentage;

  TourismCompany({this.id, required this.name, required this.percentage});

  factory TourismCompany.fromMap(Map<String, dynamic> map) => TourismCompany(
        id: map['id'],
        name: map['name'],
        percentage: map['percentage']?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'percentage': percentage,
      };
}
