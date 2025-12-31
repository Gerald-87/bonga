class Customer {
  String id;
  String name;
  String contact;
  String? email;
  String? company;
  String? tpin;
  String? address;
  String businessType;
  bool isActive;
  DateTime createdDate;

  Customer({
    required this.id,
    required this.name,
    required this.contact,
    this.email,
    this.company,
    this.tpin,
    this.address,
    this.businessType = 'Individual',
    this.isActive = true,
    DateTime? createdDate,
  }) : createdDate = createdDate ?? DateTime.now();
}
