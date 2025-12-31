class Sale {
  String id;
  String customerName;
  DateTime date;
  List<SaleItem> items;
  double totalAmount;

  String paymentMethod;

  Sale({
    required this.id,
    required this.customerName,
    required this.date,
    required this.items,
    required this.totalAmount,
    this.paymentMethod = 'Cash',
  });
}

class SaleItem {
  String itemId;
  String itemName;
  int quantity;
  double price;

  SaleItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.price,
  });
}
