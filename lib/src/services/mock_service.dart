import 'package:flutter/foundation.dart';
import '../models/item.dart';
import '../models/sale.dart';
import '../models/purchase.dart';
import '../models/quotation.dart';
import '../models/user.dart';
import '../models/customer.dart';
import '../models/supplier.dart';

export '../models/item.dart';
export '../models/sale.dart';
export '../models/purchase.dart';
export '../models/quotation.dart';
export '../models/user.dart';
export '../models/customer.dart';
export '../models/supplier.dart';

class MockDataService extends ChangeNotifier {
  final List<Item> _items = [];
  final List<Sale> _sales = [];
  final List<Purchase> _purchases = [];
  final List<Quotation> _quotations = [];
  final List<Supplier> _suppliers = [];
  final List<Customer> _customers = [];
  final List<User> _users = [];
  final User _currentUser = User(
    name: 'Gerald Limbando',
    email: 'gerald@erp.com',
    role: 'Admin',
  );

  MockDataService() {
    _initMockData();
  }

  List<Item> get items => _items;
  List<Sale> get sales => _sales;
  List<Purchase> get purchases => _purchases;
  List<Quotation> get quotations => _quotations;
  List<Supplier> get suppliers => _suppliers;
  List<Customer> get customers => _customers;
  List<User> get users => _users;
  User get currentUser => _currentUser;

  void _initMockData() {
    _items.addAll([
      Item(
        id: '1',
        name: 'MacBook Pro M2',
        description: 'Laptop 14 inch',
        price: 2000,
        stockQty: 15,
        supplier: 'Apple Dist',
      ),
      Item(
        id: '2',
        name: 'iPhone 15',
        description: 'Smartphone',
        price: 999,
        stockQty: 40,
        supplier: 'Apple Dist',
      ),
      Item(
        id: '3',
        name: 'Dell XPS 13',
        description: 'Laptop Windows',
        price: 1500,
        stockQty: 8,
        supplier: 'Dell Dist',
      ),
      Item(
        id: '4',
        name: 'Logitech Mouse',
        description: 'Wireless Mouse',
        price: 50,
        stockQty: 100,
        supplier: 'Logitech',
      ),
      Item(
        id: '5',
        name: 'Samsung Monitor',
        description: '4K 27 inch',
        price: 300,
        stockQty: 5,
        supplier: 'Samsung',
      ),
    ]);

    _sales.addAll([
      Sale(
        id: 's1',
        customerName: 'Acme Corp',
        date: DateTime.now().subtract(const Duration(days: 1)),
        totalAmount: 4999,
        items: [
          SaleItem(
            itemId: '1',
            itemName: 'MacBook Pro M2',
            quantity: 2,
            price: 2000,
          ),
          SaleItem(itemId: '2', itemName: 'iPhone 15', quantity: 1, price: 999),
        ],
        paymentMethod: 'Card',
      ),
      Sale(
        id: 's2',
        customerName: 'Jane Smith',
        date: DateTime.now().subtract(const Duration(hours: 4)),
        totalAmount: 999,
        items: [
          SaleItem(itemId: '2', itemName: 'iPhone 15', quantity: 1, price: 999),
        ],
        paymentMethod: 'Mobile Money',
      ),
    ]);

    _purchases.addAll([
      Purchase(
        id: 'p1',
        supplierName: 'Apple Dist',
        date: DateTime.now().subtract(const Duration(days: 3)),
        totalCost: 15000,
        status: 'Received',
        items: [
          PurchaseItem(
            itemId: '1',
            itemName: 'MacBook Pro M2',
            quantity: 5,
            costPrice: 1500,
          ),
          PurchaseItem(
            itemId: '2',
            itemName: 'iPhone 15',
            quantity: 10,
            costPrice: 750,
          ),
        ],
      ),
      Purchase(
        id: 'p2',
        supplierName: 'Dell Dist',
        date: DateTime.now().add(const Duration(days: 2)),
        totalCost: 5000,
        status: 'Pending',
        items: [
          PurchaseItem(
            itemId: '3',
            itemName: 'Dell XPS 13',
            quantity: 4,
            costPrice: 1250,
          ),
        ],
      ),
    ]);

    _quotations.addAll([
      Quotation(
        id: 'q2',
        customerName: 'Local School',
        date: DateTime.now().subtract(const Duration(days: 5)),
        totalAmount: 4500,
        status: 'Accepted',
      ),
    ]);

    _users.addAll([
      User(name: 'Gerald Limbando', email: 'Gerald@erp.com', role: 'Admin'),
      User(name: 'Jane Smith', email: 'jane@erp.com', role: 'Manager'),
      User(name: 'Bob Wilson', email: 'bob@erp.com', role: 'Sales Rep'),
    ]);

    _suppliers.addAll([
      Supplier(
        id: 'sup1',
        name: 'Apple Dist',
        contact: '+260 97 123 4567',
        email: 'apple@dist.com',
      ),
      Supplier(
        id: 'sup2',
        name: 'Dell Dist',
        contact: '+260 97 234 5678',
        email: 'dell@dist.com',
      ),
      Supplier(
        id: 'sup3',
        name: 'Logitech',
        contact: '+260 97 345 6789',
        email: 'logitech@supply.com',
      ),
    ]);

    _customers.addAll([
      Customer(
        id: 'c1',
        name: 'Zed farmer',
        contact: '+260 97 111 1111',
        email: 'zed@business.com',
        company: 'Zed Farms',
        tpin: '2300010100',
        address: '1004 MUSJ',
        businessType: 'Individual',
        isActive: true,
        createdDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Customer(
        id: 'c2',
        name: 'Ministry Of Health',
        contact: '+260 97 222 2222',
        email: 'health@gov.zm',
        company: 'Government',
        tpin: '5020000202',
        address: '1005 road street 4',
        businessType: 'Government',
        isActive: true,
        createdDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Customer(
        id: 'c3',
        name: 'Green tech solutions',
        contact: '+260 97 333 3333',
        email: 'info@greentech.com',
        company: 'Green Tech Ltd',
        tpin: '2030000000',
        address: 'to',
        businessType: 'Company',
        isActive: true,
        createdDate: DateTime.now(),
      ),
      Customer(
        id: 'c4',
        name: 'jay 1013',
        contact: '+260 97 444 4444',
        email: 'jay@business.com',
        company: 'Simwawa Enterprises',
        tpin: '1200000000',
        address: 'Flex address',
        businessType: 'Individual',
        isActive: true,
        createdDate: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ]);
  }

  void addItem(Item item) {
    _items.add(item);
    notifyListeners();
  }

  void updateItem(Item item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }

  void deleteItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void addSale(Sale sale) {
    _sales.add(sale);

    for (var soldItem in sale.items) {
      final index = _items.indexWhere((i) => i.id == soldItem.itemId);
      if (index != -1) {
        _items[index].stockQty -= soldItem.quantity;
      }
    }
    notifyListeners();
  }

  void updateSale(Sale sale) {
    final index = _sales.indexWhere((s) => s.id == sale.id);
    if (index != -1) {
      _sales[index] = sale;
      notifyListeners();
    }
  }

  void deleteSale(String id) {
    _sales.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void addPurchase(Purchase purchase) {
    _purchases.add(purchase);

    if (purchase.status == 'Received') {
      for (var item in purchase.items) {
        final index = _items.indexWhere((i) => i.id == item.itemId);
        if (index != -1) {
          _items[index].stockQty += item.quantity;
        }
      }
    }
    notifyListeners();
  }

  void updatePurchase(Purchase purchase) {
    final index = _purchases.indexWhere((p) => p.id == purchase.id);
    if (index != -1) {
      _purchases[index] = purchase;
      notifyListeners();
    }
  }

  void deletePurchase(String id) {
    _purchases.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void addQuotation(Quotation quote) {
    _quotations.add(quote);
    notifyListeners();
  }

  void updateQuotation(Quotation quote) {
    final index = _quotations.indexWhere((q) => q.id == quote.id);
    if (index != -1) {
      _quotations[index] = quote;
      notifyListeners();
    }
  }

  void deleteQuotation(String id) {
    _quotations.removeWhere((q) => q.id == id);
    notifyListeners();
  }

  void addSupplier(Supplier supplier) {
    _suppliers.add(supplier);
    notifyListeners();
  }

  void updateSupplier(Supplier supplier) {
    final index = _suppliers.indexWhere((s) => s.id == supplier.id);
    if (index != -1) {
      _suppliers[index] = supplier;
      notifyListeners();
    }
  }

  void deleteSupplier(String id) {
    _suppliers.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void addUser(User user) {
    _users.add(user);
    notifyListeners();
  }

  void updateUser(User user, String originalEmail) {
    final index = _users.indexWhere((u) => u.email == originalEmail);
    if (index != -1) {
      _users[index] = user;
      notifyListeners();
    }
  }

  void deleteUser(String email) {
    _users.removeWhere((u) => u.email == email);
    notifyListeners();
  }

  void addCustomer(Customer customer) {
    _customers.add(customer);
    notifyListeners();
  }

  void updateCustomer(Customer customer) {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      notifyListeners();
    }
  }

  void deleteCustomer(String id) {
    _customers.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
