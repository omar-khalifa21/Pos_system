class Item{
  final int id;
  final String name;
   final String? nameAr; 

  final double price;

  Item({
    required this.id,
    required this.name,
     this.nameAr,
    required this.price,
  });


  factory Item.fromMap(Map<String, dynamic> map) => Item(
    id: map['id'],
    name: map['name'],
    nameAr: map['name_ar'],
    price: map['price'],

  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'name_ar': nameAr,
    'price': price,
  };

  @override
  String toString() {
    return 'Item{id: $id, name: $name, description: , price: $price}';
  }
}