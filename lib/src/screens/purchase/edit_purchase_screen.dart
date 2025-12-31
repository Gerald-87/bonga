import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';

class EditPurchaseScreen extends StatefulWidget {
  final Purchase purchase;
  const EditPurchaseScreen({super.key, required this.purchase});

  @override
  State<EditPurchaseScreen> createState() => _EditPurchaseScreenState();
}

class _EditPurchaseScreenState extends State<EditPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _supplierController;
  late String _selectedStatus;
  late List<PurchaseItem> _selectedItems;

  @override
  void initState() {
    super.initState();
    _supplierController = TextEditingController(text: widget.purchase.supplierName);
    _selectedStatus = widget.purchase.status;
    _selectedItems = List.from(widget.purchase.items);
  }

  void _showItemPicker() {
    final dataService = Provider.of<MockDataService>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Select Equipment/Items', style: AppTextStyles.h2),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: dataService.items.length,
                itemBuilder: (context, index) {
                  final item = dataService.items[index];
                  return ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                    ),
                    title: Text(item.name),
                    subtitle: Text('ZMW ${item.price.toStringAsFixed(2)} • ${item.stockQty} in stock'),
                    trailing: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                    onTap: () {
                      Navigator.pop(context);
                      _showQuantityDialog(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuantityDialog(Item item) {
    final quantityController = TextEditingController(text: '1');
    final costController = TextEditingController(text: (item.price * 0.7).toStringAsFixed(2));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Purchase ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: costController,
              decoration: const InputDecoration(
                labelText: 'Cost Price per Unit (ZMW)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(quantityController.text) ?? 1;
              final cost = double.tryParse(costController.text) ?? 0;
              setState(() {
                _selectedItems.add(PurchaseItem(
                  itemId: item.id,
                  itemName: item.name,
                  quantity: qty,
                  costPrice: cost,
                ));
              });
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  double get _totalCost {
    return _selectedItems.fold(0, (sum, item) => sum + (item.costPrice * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Purchase Order'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Purchase Order'),
                  content: const Text('Are you sure you want to delete this purchase order?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final dataService = Provider.of<MockDataService>(context, listen: false);
                        dataService.deletePurchase(widget.purchase.id);
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Close edit screen
                        Navigator.pop(context); // Close details screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Purchase order deleted')),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _supplierController,
                    decoration: const InputDecoration(
                      labelText: 'Supplier Name',
                      prefixIcon: Icon(Icons.business),
                    ),
                    validator: (v) => v!.isEmpty ? 'Please enter supplier name' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(Icons.info_outline),
                    ),
                    items: ['Pending', 'Received', 'Cancelled']
                        .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedStatus = value!),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Selected Items', style: AppTextStyles.h3),
                      TextButton.icon(
                        onPressed: _showItemPicker,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Items'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._selectedItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(item.itemName),
                        subtitle: Text('${item.quantity} x ZMW ${item.costPrice.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ZMW ${(item.quantity * item.costPrice).toStringAsFixed(2)}',
                              style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                              onPressed: () => setState(() => _selectedItems.removeAt(index)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Cost', style: AppTextStyles.h3),
                        Text(
                          'ZMW ${_totalCost.toStringAsFixed(2)}',
                          style: AppTextStyles.h2.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _selectedItems.isEmpty ? null : () {
                          if (_formKey.currentState!.validate()) {
                            final dataService = Provider.of<MockDataService>(context, listen: false);
                            final updatedPurchase = Purchase(
                              id: widget.purchase.id,
                              supplierName: _supplierController.text,
                              date: widget.purchase.date,
                              items: List.from(_selectedItems),
                              totalCost: _totalCost,
                              status: _selectedStatus,
                            );
                            dataService.updatePurchase(updatedPurchase);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Purchase order updated')),
                            );
                          }
                        },
                        child: const Text('Update Purchase Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
