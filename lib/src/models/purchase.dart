class Purchase {
  String id;
  String supplierName;
  DateTime date;
  List<PurchaseItem> items;
  double totalCost;
  String status; // Pending, Received, Cancelled

  Purchase({
    required this.id,
    required this.supplierName,
    required this.date,
    required this.items,
    required this.totalCost,
    required this.status,
  });
}

class PurchaseItem {
  String itemId;
  String itemName;
  int quantity;
  double costPrice;

  PurchaseItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.costPrice,
  });
}
