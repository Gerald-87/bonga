class Item {
  String id;
  String name;
  String description;
  double price;
  int stockQty;
  String supplier;
  String imageUrl;

  Item({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stockQty,
    required this.supplier,
    this.imageUrl = '',
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      stockQty: json['stockQty'],
      supplier: json['supplier'],
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'stockQty': stockQty,
    'supplier': supplier,
    'imageUrl': imageUrl,
  };
}
