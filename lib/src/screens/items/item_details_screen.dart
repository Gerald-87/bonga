import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import 'add_edit_item_screen.dart';
import '../sales/add_edit_sale_screen.dart';

class ItemDetailsScreen extends StatelessWidget {
  final String itemId;
  const ItemDetailsScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    return Consumer<MockDataService>(
      builder: (context, dataService, child) {
        final item = dataService.items.firstWhere(
          (i) => i.id == itemId,
          orElse: () => Item(
            id: '',
            name: 'Not Found',
            description: '',
            price: 0,
            stockQty: 0,
            supplier: '',
          ),
        );

        if (item.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Item Not Found')),
            body: const Center(child: Text('Item was deleted or not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(item.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditItemScreen(item: item),
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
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
                      : const Icon(Icons.image, size: 64, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'ZMW ${item.price.toStringAsFixed(2)}',
                        style: AppTextStyles.h1.copyWith(
                          color: AppColors.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: item.stockQty < 10
                            ? AppColors.error.withOpacity(0.1)
                            : AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Stock: ${item.stockQty}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: item.stockQty < 10
                              ? AppColors.error
                              : AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Description', style: AppTextStyles.h3),
                const SizedBox(height: 8),
                Text(item.description, style: AppTextStyles.bodyLarge),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Supplier', style: AppTextStyles.bodySmall),
                  subtitle: Text(item.supplier, style: AppTextStyles.bodyLarge),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.store, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditSaleScreen(initialItem: item),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add to Sale'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
