import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'add_edit_sale_screen.dart';

class SaleDetailsScreen extends StatelessWidget {
  final Sale sale;
  const SaleDetailsScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sale #${sale.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditSaleScreen(sale: sale)));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
             Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Customer', style: AppTextStyles.bodySmall),
                        Text(sale.customerName, style: AppTextStyles.h3),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Date', style: AppTextStyles.bodySmall),
                        Text(DateFormat.yMMMd().add_jm().format(sale.date), style: AppTextStyles.bodyMedium),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Payment Method', style: AppTextStyles.bodySmall),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            sale.paymentMethod,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Items', style: AppTextStyles.h2),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sale.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = sale.items[index];
                return ListTile(
                  title: Text(item.itemName),
                  subtitle: Text('${item.quantity} x ZMW ${item.price.toStringAsFixed(2)}'),
                  trailing: Text('ZMW ${(item.quantity * item.price).toStringAsFixed(2)}', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                );
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: AppTextStyles.h2),
                  Text('ZMW ${sale.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h1.copyWith(color: AppColors.primary)),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => PdfService().generateSaleReceipt(sale),
                icon: const Icon(Icons.print),
                label: const Text('Print Receipt'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
