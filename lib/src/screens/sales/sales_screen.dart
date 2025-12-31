import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bonga/src/services/pdf_service.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import 'sale_details_screen.dart';
import 'add_edit_sale_screen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _timeFilter = 'all'; // all, today, week, month
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(BuildContext context, List<Sale> sales) async {
    List<List<dynamic>> rows = [];
    rows.add(['Sale ID', 'Customer', 'Date', 'Total (ZMW)']);

    for (var sale in sales) {
      rows.add([
        sale.id,
        sale.customerName,
        DateFormat.yMMMd().format(sale.date),
        sale.totalAmount,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'sales_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<MockDataService>(context);

    // Filtering Logic
    final filteredSales = dataService.sales.where((sale) {
      final matchesSearch = sale.customerName.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      bool matchesTime = true;
      final now = DateTime.now();
      if (_timeFilter == 'today') {
        matchesTime =
            sale.date.year == now.year &&
            sale.date.month == now.month &&
            sale.date.day == now.day;
      } else if (_timeFilter == 'week') {
        // Simple week approximation
        final diff = now.difference(sale.date);
        matchesTime = diff.inDays <= 7;
      } else if (_timeFilter == 'month') {
        matchesTime =
            sale.date.year == now.year && sale.date.month == now.month;
      }

      return matchesSearch && matchesTime;
    }).toList();

    final totalSales = dataService.sales.length;
    final totalRevenue = dataService.sales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );
    final todaySales = dataService.sales
        .where(
          (s) =>
              s.date.year == DateTime.now().year &&
              s.date.month == DateTime.now().month &&
              s.date.day == DateTime.now().day,
        )
        .length;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search customer...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.black),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : const Text('Sales'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          IconButton(
            onPressed: () => _exportToCSV(context, filteredSales),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Export CSV',
          ),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _timeFilter = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Time')),
              const PopupMenuItem(value: 'today', child: Text('Today')),
              const PopupMenuItem(value: 'week', child: Text('This Week')),
              const PopupMenuItem(value: 'month', child: Text('This Month')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditSaleScreen()),
          );
        },
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add_shopping_cart, color: Colors.white),
      ),
      body: Column(
        children: [
          // Summary Cards - Hide in search mode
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
                            title: 'Total Sales',
                            value: '$totalSales',
                            icon: Icons.receipt_long_outlined,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInUp(
                          child: _SummaryCard(
                            title: 'Revenue',
                            value: 'ZMW ${totalRevenue.toStringAsFixed(0)}',
                            icon: Icons.trending_up_rounded,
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
                            title: 'Today',
                            value: '$todaySales',
                            icon: Icons.today_outlined,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInRight(
                          delay: const Duration(milliseconds: 100),
                          child: _SummaryCard(
                            title: 'Avg Sale',
                            value:
                                'ZMW ${totalSales > 0 ? (totalRevenue / totalSales).toStringAsFixed(0) : "0"}',
                            icon: Icons.analytics_outlined,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Filter Indicator
          if (_timeFilter != 'all')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Chip(
                    label: Text(_timeFilter.toUpperCase()),
                    onDeleted: () => setState(() => _timeFilter = 'all'),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    backgroundColor: AppColors.secondary.withOpacity(0.1),
                  ),
                ],
              ),
            ),

          // Sales List
          Expanded(
            child: filteredSales.isEmpty
                ? Center(
                    child: Text(
                      'No sales found',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredSales.length,
                    itemBuilder: (context, index) {
                      final sale = filteredSales[index];
                      return FadeInUp(
                        delay: Duration(
                          milliseconds: _isSearching ? 0 : index * 50,
                        ),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            title: Text(
                              sale.customerName,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              DateFormat.yMMMd().format(sale.date),
                              style: AppTextStyles.bodySmall,
                            ),
                            trailing: Text(
                              'ZMW ${sale.totalAmount.toStringAsFixed(2)}',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            children: [
                              ...sale.items.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              SaleDetailsScreen(sale: sale),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${item.quantity}x ${item.itemName}',
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                        Text(
                                          'ZMW ${(item.price * item.quantity).toStringAsFixed(2)}',
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Add detail navigation entry
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            SaleDetailsScreen(sale: sale),
                                      ),
                                    ),
                                    child: const Text('View Details'),
                                  ),
                                ),
                              ),
                            ],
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
