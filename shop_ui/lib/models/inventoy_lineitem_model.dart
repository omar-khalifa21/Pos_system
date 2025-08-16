class InventoryLineItem {
  final int? id;
  final int dailyInventoryId;
  final int itemId;
  final int startingQty;
  final int endingQty;

  InventoryLineItem({
    this.id,
    required this.dailyInventoryId,
    required this.itemId,
    required this.startingQty,
    required this.endingQty,
  });

  factory InventoryLineItem.fromMap(Map<String, dynamic> map) => InventoryLineItem(
    id: map['id'],
    dailyInventoryId: map['dailyInventoryId'],
    itemId: map['itemId'],
    startingQty: map['startingQty'],
    endingQty: map['endingQty'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'dailyInventoryId': dailyInventoryId,
    'itemId': itemId,
    'startingQty': startingQty,
    'endingQty': endingQty,
  };
}