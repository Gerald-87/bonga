import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import 'edit_purchase_screen.dart';

class PurchaseDetailsScreen extends StatelessWidget {
  final Purchase purchase;
  const PurchaseDetailsScreen({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Order'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => EditPurchaseScreen(purchase: purchase)));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Supplier', style: AppTextStyles.bodySmall),
                        Text(purchase.supplierName, style: AppTextStyles.h3),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status', style: AppTextStyles.bodySmall),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (purchase.status == 'Received' ? AppColors.success : AppColors.primary).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            purchase.status,
                            style: TextStyle(
                              color: purchase.status == 'Received' ? AppColors.success : AppColors.primary,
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
            const SizedBox(height: 24),
            Text('Items', style: AppTextStyles.h2),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: purchase.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = purchase.items[index];
                return ListTile(
                  title: Text(item.itemName),
                  subtitle: Text('${item.quantity} x ZMW ${item.costPrice.toStringAsFixed(2)}'),
                  trailing: Text(
                    'ZMW ${(item.quantity * item.costPrice).toStringAsFixed(2)}',
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Cost', style: AppTextStyles.h2),
                Text(
                  'ZMW ${purchase.totalCost.toStringAsFixed(2)}',
                  style: AppTextStyles.h1.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
