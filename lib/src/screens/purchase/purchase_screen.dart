import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'purchase_details_screen.dart';
import 'add_purchase_screen.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'all'; // all, pending, received
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(
    BuildContext context,
    List<Purchase> purchases,
  ) async {
    List<List<dynamic>> rows = [];
    rows.add(['Purchase ID', 'Supplier', 'Date', 'Total Cost', 'Status']);

    for (var p in purchases) {
      rows.add([
        p.id,
        p.supplierName,
        DateFormat.yMMMd().format(p.date),
        p.totalCost,
        p.status,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'purchases_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<MockDataService>(context);

    // Filter Logic
    final filteredPurchases = dataService.purchases.where((p) {
      final matchesSearch = p.supplierName.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesStatus = _statusFilter == 'all'
          ? true
          : p.status.toLowerCase() == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    final totalPOs = dataService.purchases.length;
    final pendingPOs = dataService.purchases
        .where((p) => p.status == 'Pending')
        .length;
    final totalValue = dataService.purchases.fold<double>(
      0,
      (sum, p) => sum + p.totalCost,
    );

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search supplier...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.black),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : const Text('Purchase Orders'),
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
            onPressed: () => _exportToCSV(context, filteredPurchases),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Export CSV',
          ),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _statusFilter = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Status')),
              const PopupMenuItem(value: 'pending', child: Text('Pending')),
              const PopupMenuItem(value: 'received', child: Text('Received')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPurchaseScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Summary Cards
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
                            title: 'Total POs',
                            value: '$totalPOs',
                            icon: Icons.assignment_outlined,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInUp(
                          child: _SummaryCard(
                            title: 'Pending',
                            value: '$pendingPOs',
                            icon: Icons.pending_actions_outlined,
                            color: Colors.orange,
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
                            title: 'Total Value',
                            value: 'ZMW ${totalValue.toStringAsFixed(0)}',
                            icon: Icons.attach_money,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInRight(
                          delay: const Duration(milliseconds: 100),
                          child: _SummaryCard(
                            title: 'Avg Cost',
                            value:
                                'ZMW ${totalPOs > 0 ? (totalValue / totalPOs).toStringAsFixed(0) : "0"}',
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

          // Filter Indicator
          if (_statusFilter != 'all')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Chip(
                    label: Text(_statusFilter.toUpperCase()),
                    onDeleted: () => setState(() => _statusFilter = 'all'),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    labelStyle: const TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),

          // Purchase List
          Expanded(
            child: filteredPurchases.isEmpty
                ? Center(
                    child: Text(
                      'No purchase orders found',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredPurchases.length,
                    itemBuilder: (context, index) {
                      final purchase = filteredPurchases[index];
                      return FadeInUp(
                        delay: Duration(
                          milliseconds: _isSearching ? 0 : index * 50,
                        ),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              purchase.supplierName,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat.yMMMd().format(purchase.date),
                                  style: AppTextStyles.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: purchase.status == 'Received'
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    purchase.status,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: purchase.status == 'Received'
                                          ? Colors.green
                                          : Colors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              'ZMW ${purchase.totalCost.toStringAsFixed(2)}',
                              style: AppTextStyles.h3,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PurchaseDetailsScreen(purchase: purchase),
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
