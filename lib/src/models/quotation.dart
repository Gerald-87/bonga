class Quotation {
  String id;
  String customerName;
  DateTime date;
  double totalAmount;
  String status; // Pending, Accepted, Rejected

  Quotation({
    required this.id,
    required this.customerName,
    required this.date,
    required this.totalAmount,
    required this.status,
  });
}
