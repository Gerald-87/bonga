import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'edit_quotation_screen.dart';

class QuotationDetailsScreen extends StatelessWidget {
  final Quotation quotation;
  const QuotationDetailsScreen({super.key, required this.quotation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => EditQuotationScreen(quotation: quotation)));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Customer: ${quotation.customerName}', style: AppTextStyles.h2),
             const SizedBox(height: 8),
             Text('Total: ZMW ${quotation.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h3),
             const SizedBox(height: 8),
             Text('Status: ${quotation.status}', style: AppTextStyles.bodyMedium),
             const SizedBox(height: 32),
             SizedBox(
               width: double.infinity,
               child: OutlinedButton.icon(
                 onPressed: () => PdfService().generateQuotationReceipt(quotation),
                 icon: const Icon(Icons.print),
                 label: const Text('Print Quotation'),
               ),
             ),
          ],
        ),
      ),
    );
  }
}
