import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'quotation_details_screen.dart';
import 'add_quotation_screen.dart';

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({super.key});

  @override
  State<QuotationsScreen> createState() => _QuotationsScreenState();
}

class _QuotationsScreenState extends State<QuotationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'all'; // all, pending, accepted, rejected
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(
    BuildContext context,
    List<Quotation> quotations,
  ) async {
    List<List<dynamic>> rows = [];
    rows.add(['Quote ID', 'Customer', 'Date', 'Total Amount', 'Status']);

    for (var q in quotations) {
      rows.add([
        q.id,
        q.customerName,
        DateFormat.yMMMd().format(q.date),
        q.totalAmount,
        q.status,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'quotations_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<MockDataService>(context);

    // Filter Logic
    final filteredQuotations = dataService.quotations.where((q) {
      final matchesSearch = q.customerName.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesStatus = _statusFilter == 'all'
          ? true
          : q.status.toLowerCase() == _statusFilter.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();

    final totalQuotes = dataService.quotations.length;
    final pendingQuotes = dataService.quotations
        .where((q) => q.status == 'Pending')
        .length;
    final totalValue = dataService.quotations.fold<double>(
      0,
      (sum, q) => sum + q.totalAmount,
    );
    final avgQuote = totalQuotes > 0 ? totalValue / totalQuotes : 0.0;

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
            : const Text('Quotations'),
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
            onPressed: () => _exportToCSV(context, filteredQuotations),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Export CSV',
          ),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _statusFilter = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Status')),
              const PopupMenuItem(value: 'Pending', child: Text('Pending')),
              const PopupMenuItem(value: 'Accepted', child: Text('Accepted')),
              const PopupMenuItem(value: 'Rejected', child: Text('Rejected')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddQuotationScreen()),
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
                            title: 'Total Quotes',
                            value: '$totalQuotes',
                            icon: Icons.description_outlined,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInUp(
                          child: _SummaryCard(
                            title: 'Pending',
                            value: '$pendingQuotes',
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
                            color: Colors.purple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FadeInRight(
                          delay: const Duration(milliseconds: 100),
                          child: _SummaryCard(
                            title: 'Avg Quote',
                            value: 'ZMW ${avgQuote.toStringAsFixed(0)}',
                            icon: Icons.analytics_outlined,
                            color: Colors.green,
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
                    label: Text(_statusFilter),
                    onDeleted: () => setState(() => _statusFilter = 'all'),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    labelStyle: const TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),

          // Quotation List
          Expanded(
            child: filteredQuotations.isEmpty
                ? Center(
                    child: Text(
                      'No quotations found',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredQuotations.length,
                    itemBuilder: (context, index) {
                      final quotation = filteredQuotations[index];
                      return FadeInUp(
                        delay: Duration(
                          milliseconds: _isSearching ? 0 : index * 50,
                        ),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              quotation.customerName,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat.yMMMd().format(quotation.date),
                                  style: AppTextStyles.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: quotation.status == 'Accepted'
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    quotation.status,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: quotation.status == 'Accepted'
                                          ? Colors.green
                                          : Colors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              'ZMW ${quotation.totalAmount.toStringAsFixed(2)}',
                              style: AppTextStyles.h3,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuotationDetailsScreen(
                                    quotation: quotation,
                                  ),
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
