import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';

class EditQuotationScreen extends StatefulWidget {
  final Quotation quotation;
  const EditQuotationScreen({super.key, required this.quotation});

  @override
  State<EditQuotationScreen> createState() => _EditQuotationScreenState();
}

class _EditQuotationScreenState extends State<EditQuotationScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _customerController;
  late TextEditingController _totalAmountController;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _customerController = TextEditingController(text: widget.quotation.customerName);
    _totalAmountController = TextEditingController(text: widget.quotation.totalAmount.toString());
    _selectedStatus = widget.quotation.status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Quotation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Quotation'),
                  content: const Text('Are you sure you want to delete this quotation?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final dataService = Provider.of<MockDataService>(context, listen: false);
                        dataService.deleteQuotation(widget.quotation.id);
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Close edit screen
                        Navigator.pop(context); // Close details screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Quotation deleted')),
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _customerController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) => v!.isEmpty ? 'Please enter customer name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _totalAmountController,
              decoration: const InputDecoration(
                labelText: 'Total Amount (ZMW)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Please enter total amount' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.info_outline),
              ),
              items: ['Pending', 'Accepted', 'Rejected']
                  .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedStatus = value!),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final dataService = Provider.of<MockDataService>(context, listen: false);
                    final updatedQuotation = Quotation(
                      id: widget.quotation.id,
                      customerName: _customerController.text,
                      date: widget.quotation.date,
                      totalAmount: double.tryParse(_totalAmountController.text) ?? 0,
                      status: _selectedStatus,
                    );
                    dataService.updateQuotation(updatedQuotation);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Quotation updated')),
                    );
                  }
                },
                child: const Text('Update Quotation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
