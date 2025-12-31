import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'add_edit_supplier_screen.dart';

class SuppliesScreen extends StatefulWidget {
  const SuppliesScreen({super.key});

  @override
  State<SuppliesScreen> createState() => _SuppliesScreenState();
}

class _SuppliesScreenState extends State<SuppliesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(
    BuildContext context,
    List<Supplier> suppliers,
  ) async {
    List<List<dynamic>> rows = [];
    rows.add(['Name', 'Contact', 'Email']);

    for (var s in suppliers) {
      rows.add([s.name, s.contact, s.email]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'suppliers_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MockDataService>(
      builder: (context, dataService, child) {
        // Filter Logic
        final filteredSuppliers = dataService.suppliers.where((s) {
          final query = _searchQuery.toLowerCase();
          return s.name.toLowerCase().contains(query) ||
              s.contact.toLowerCase().contains(query) ||
              s.email.toLowerCase().contains(query);
        }).toList();

        final suppliers = dataService.suppliers;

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
                : const Text('Suppliers'),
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
                onPressed: () => _exportToCSV(context, filteredSuppliers),
                icon: const Icon(Icons.download_outlined),
                tooltip: 'Export CSV',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditSupplierScreen(),
                ),
              );
            },
            child: const Icon(Icons.add_business),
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
                                title: 'Total Suppliers',
                                value: '${suppliers.length}',
                                icon: Icons.business_outlined,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FadeInUp(
                              child: _SummaryCard(
                                title: 'Active',
                                value: '${suppliers.length}',
                                icon: Icons.check_circle_outline,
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
                                title: 'Categories',
                                value: '3', // Mock
                                icon: Icons.category_outlined,
                                color: Colors.purple,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FadeInRight(
                              delay: const Duration(milliseconds: 100),
                              child: _SummaryCard(
                                title: 'This Month',
                                value: '1', // Mock
                                icon: Icons.calendar_today_outlined,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              // Suppliers List
              Expanded(
                child: filteredSuppliers.isEmpty
                    ? Center(
                        child: Text(
                          'No suppliers found',
                          style: AppTextStyles.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filteredSuppliers.length,
                        itemBuilder: (context, index) {
                          final s = filteredSuppliers[index];
                          // Map Supplier to Map for AddEditSupplierScreen compatibility
                          final supplierMap = {
                            'name': s.name,
                            'contact': s.contact,
                            'email': s.email,
                          };

                          return FadeInUp(
                            delay: Duration(
                              milliseconds: _isSearching ? 0 : index * 50,
                            ),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.store,
                                    color: AppColors.primary,
                                  ),
                                ),
                                title: Text(
                                  s.name,
                                  style: AppTextStyles.bodyLarge,
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    '${s.contact} • ${s.email}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddEditSupplierScreen(
                                          supplier: supplierMap,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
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
