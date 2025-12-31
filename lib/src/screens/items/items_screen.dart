import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'item_details_screen.dart';
import 'add_edit_item_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showLowStockOnly = false;
  bool _showOutOfStockOnly = false;
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(BuildContext context, List<Item> items) async {
    List<List<dynamic>> rows = [];
    rows.add([
      'Item Name',
      'Description',
      'Price (ZMW)',
      'Stock Qty',
      'Supplier',
    ]);

    for (var item in items) {
      rows.add([
        item.name,
        item.description,
        item.price,
        item.stockQty,
        item.supplier,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'items_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<MockDataService>(context);

    // Filter logic
    List<Item> filteredItems = dataService.items.where((item) {
      final matchesSearch =
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.supplier.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFilter = _showOutOfStockOnly
          ? item.stockQty == 0
          : _showLowStockOnly
          ? item.stockQty < 10 && item.stockQty > 0
          : true;
      return matchesSearch && matchesFilter;
    }).toList();

    final totalItems = dataService.items.length;
    final totalValue = dataService.items.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.stockQty),
    );
    final lowStockCount = dataService.items
        .where((item) => item.stockQty < 10 && item.stockQty > 0)
        .length;
    final outOfStockCount = dataService.items
        .where((item) => item.stockQty == 0)
        .length;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search items...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.black),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : const Text('Inventory'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          IconButton(
            onPressed: () => _exportToCSV(context, filteredItems),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Export CSV',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                if (value == 'low_stock') {
                  _showLowStockOnly = !_showLowStockOnly;
                  _showOutOfStockOnly = false;
                } else if (value == 'out_of_stock') {
                  _showOutOfStockOnly = !_showOutOfStockOnly;
                  _showLowStockOnly = false;
                }
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'low_stock',
                child: Row(
                  children: [
                    Icon(
                      _showLowStockOnly
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('Low Stock ($lowStockCount)'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'out_of_stock',
                child: Row(
                  children: [
                    Icon(
                      _showOutOfStockOnly
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Text('Out of Stock ($outOfStockCount)'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditItemScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (!_isSearching)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FadeInLeft(
                          child: _SummaryCard(
                            title: 'Total Items',
                            value: '$totalItems',
                            icon: Icons.inventory_2_outlined,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInUp(
                          child: _SummaryCard(
                            title: 'Total Value',
                            value: 'ZMW ${totalValue.toStringAsFixed(0)}',
                            icon: Icons.attach_money_rounded,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FadeInLeft(
                          delay: const Duration(milliseconds: 100),
                          child: _SummaryCard(
                            title: 'Low Stock',
                            value: '$lowStockCount',
                            icon: Icons.warning_amber_rounded,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInRight(
                          delay: const Duration(milliseconds: 100),
                          child: _SummaryCard(
                            title: 'Avg Price',
                            value:
                                'ZMW ${totalItems > 0 ? (totalValue / totalItems).toStringAsFixed(0) : "0"}',
                            icon: Icons.analytics_outlined,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Filter indicator
          if (_showLowStockOnly || _showOutOfStockOnly)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (_showLowStockOnly)
                    Chip(
                      label: Text('Low Stock ($lowStockCount)'),
                      onDeleted: () =>
                          setState(() => _showLowStockOnly = false),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      labelStyle: const TextStyle(color: AppColors.primary),
                    ),
                  if (_showOutOfStockOnly)
                    Chip(
                      label: Text('Out of Stock ($outOfStockCount)'),
                      onDeleted: () =>
                          setState(() => _showOutOfStockOnly = false),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      backgroundColor: AppColors.error.withOpacity(0.1),
                      labelStyle: const TextStyle(color: AppColors.error),
                    ),
                ],
              ),
            ),

          // Items List
          Expanded(
            child: filteredItems.isEmpty
                ? Center(
                    child: Text(
                      'No items found',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return FadeInUp(
                        duration: const Duration(milliseconds: 300),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child:
                                  item.imageUrl.isNotEmpty &&
                                      File(item.imageUrl).existsSync()
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        File(item.imageUrl),
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.inventory_2_outlined,
                                      color: AppColors.primary,
                                      size: 30,
                                    ),
                            ),
                            title: Text(
                              item.name,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                item.supplier,
                                style: AppTextStyles.bodySmall,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'ZMW ${item.price.toStringAsFixed(2)}',
                                  style: AppTextStyles.h3.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.stockQty < 10
                                        ? AppColors.error.withOpacity(0.1)
                                        : Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${item.stockQty} left',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: item.stockQty < 10
                                          ? AppColors.error
                                          : Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ItemDetailsScreen(itemId: item.id),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(fontSize: 20, color: color),
          ),
          const SizedBox(height: 2),
          Text(title, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
