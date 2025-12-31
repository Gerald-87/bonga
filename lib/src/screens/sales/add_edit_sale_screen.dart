import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';

class AddEditSaleScreen extends StatefulWidget {
  final Sale? sale;
  final Item? initialItem;
  const AddEditSaleScreen({super.key, this.sale, this.initialItem});

  @override
  State<AddEditSaleScreen> createState() => _AddEditSaleScreenState();
}

class _AddEditSaleScreenState extends State<AddEditSaleScreen> {
  final TextEditingController _customerController = TextEditingController();
  final List<SaleItem> _selectedItems = [];
  String _paymentMethod = 'Cash';
  final List<String> _paymentMethods = ['Cash', 'Card', 'Mobile Money', 'Bank Transfer'];
  
  @override
  void initState() {
    super.initState();
    if (widget.sale != null) {
      _customerController.text = widget.sale!.customerName;
      _selectedItems.addAll(widget.sale!.items);
      _paymentMethod = widget.sale!.paymentMethod;
    } else if (widget.initialItem != null) {
      _selectedItems.add(SaleItem(
        itemId: widget.initialItem!.id,
        itemName: widget.initialItem!.name,
        quantity: 1,
        price: widget.initialItem!.price,
      ));
    }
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
                  Text('Select Items', style: AppTextStyles.h2),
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
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Price: ZMW ${item.price.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                prefixIcon: Icon(Icons.numbers),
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
              setState(() {
                _selectedItems.add(SaleItem(
                  itemId: item.id,
                  itemName: item.name,
                  quantity: qty,
                  price: item.price,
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

  double get _totalAmount {
    return _selectedItems.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.sale != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Sale' : 'New Sale'),
        actions: isEditing ? [
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Sale'),
                  content: const Text('Are you sure you want to delete this sale?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final dataService = Provider.of<MockDataService>(context, listen: false);
                        dataService.deleteSale(widget.sale!.id);
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Close edit screen
                        Navigator.pop(context); // Close details screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sale deleted')),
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
        ] : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextFormField(
              controller: _customerController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                prefixIcon: Icon(Icons.person),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: const InputDecoration(
                labelText: 'Payment Method',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              items: _paymentMethods.map((method) {
                return DropdownMenuItem(
                  value: method,
                  child: Text(method),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _paymentMethod = value);
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _selectedItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text('No items added', style: AppTextStyles.bodyLarge),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _showItemPicker,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Items from Inventory'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _selectedItems.length,
                    itemBuilder: (context, index) {
                      final item = _selectedItems[index];
                      return Card(
                        child: ListTile(
                          title: Text(item.itemName),
                          subtitle: Text('${item.quantity} x ZMW ${item.price.toStringAsFixed(2)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ZMW ${(item.quantity * item.price).toStringAsFixed(2)}',
                                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: AppColors.error),
                                onPressed: () {
                                  setState(() => _selectedItems.removeAt(index));
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_selectedItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: _showItemPicker,
                icon: const Icon(Icons.add),
                label: const Text('Add More Items'),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total', style: AppTextStyles.h2),
                      Text('ZMW ${_totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h2.copyWith(color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _selectedItems.isEmpty ? null : () {
                        if (_customerController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter customer name')),
                          );
                          return;
                        }
                        
                        final dataService = Provider.of<MockDataService>(context, listen: false);
                        
                        if (isEditing) {
                          // Update
                          final updatedSale = Sale(
                            id: widget.sale!.id,
                            customerName: _customerController.text,
                            date: widget.sale!.date,
                            items: _selectedItems,
                            totalAmount: _totalAmount,
                            paymentMethod: _paymentMethod,
                          );
                          dataService.updateSale(updatedSale);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sale updated successfully')),
                          );
                        } else {
                          // Create
                          final newSale = Sale(
                            id: 's${dataService.sales.length + 1}',
                            customerName: _customerController.text,
                            date: DateTime.now(),
                            items: _selectedItems,
                            totalAmount: _totalAmount,
                            paymentMethod: _paymentMethod,
                          );
                          dataService.addSale(newSale);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sale completed successfully')),
                          );
                        }
                      },
                      child: Text(isEditing ? 'Update Sale' : 'Complete Sale'),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
