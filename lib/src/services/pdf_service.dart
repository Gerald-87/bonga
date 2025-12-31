import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/sale.dart';
import '../models/quotation.dart';

class PdfService {
  Future<void> generateSaleReceipt(Sale sale) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, 
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('BONGA ERP', style: pw.TextStyle(font: fontBold, fontSize: 18)),
              ),
              pw.Center(
                child: pw.Text('Receipt', style: pw.TextStyle(font: font, fontSize: 12)),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Sale ID: ${sale.id}', style: pw.TextStyle(font: font, fontSize: 10)),
              pw.Text('Date: ${DateFormat('yyyy-MM-dd HH:mm').format(sale.date)}', style: pw.TextStyle(font: font, fontSize: 10)),
              pw.Text('Customer: ${sale.customerName}', style: pw.TextStyle(font: font, fontSize: 10)),
              pw.Text('Payment: ${sale.paymentMethod}', style: pw.TextStyle(font: font, fontSize: 10)),
              pw.Divider(),
              pw.ListView(
                children: sale.items.map((item) {
                  return pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('${item.quantity} x ${item.itemName}', style: pw.TextStyle(font: font, fontSize: 10)),
                      pw.Text('ZMW ${(item.quantity * item.price).toStringAsFixed(2)}', style: pw.TextStyle(font: font, fontSize: 10)),
                    ],
                  );
                }).toList(),
              ),
              pw.Divider(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'TOTAL: ZMW ${sale.totalAmount.toStringAsFixed(2)}',
                  style: pw.TextStyle(font: fontBold, fontSize: 14),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Center(child: pw.Text('Thank you!', style: pw.TextStyle(font: font, fontSize: 10))),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Receipt_${sale.id}.pdf',
    );
  }

  Future<void> generateQuotationReceipt(Quotation quotation) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('QUOTATION', style: pw.TextStyle(font: fontBold, fontSize: 24)),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('To:', style: pw.TextStyle(font: fontBold)),
                      pw.Text(quotation.customerName, style: pw.TextStyle(font: font)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Date: ${DateFormat('yyyy-MM-dd').format(quotation.date)}', style: pw.TextStyle(font: font)),
                      pw.Text('Quote ID: ${quotation.id}', style: pw.TextStyle(font: font)),
                      pw.Text('Status: ${quotation.status}', style: pw.TextStyle(font: font)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Table.fromTextArray(
                headers: ['Description', 'Amount'],
                data: [
                  ['Quoted Amount', 'ZMW ${quotation.totalAmount.toStringAsFixed(2)}'],
                ],
                headerStyle: pw.TextStyle(font: fontBold),
                cellStyle: pw.TextStyle(font: font),
                cellAlignment: pw.Alignment.centerLeft,
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              ),
              pw.SizedBox(height: 20),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'TOTAL: ZMW ${quotation.totalAmount.toStringAsFixed(2)}',
                  style: pw.TextStyle(font: fontBold, fontSize: 18),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Quotation_${quotation.id}.pdf',
    );
  }

  Future<void> exportCSV(String csvData, String fileName) async {
    final bytes = Uint8List.fromList(csvData.codeUnits);
    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }
}
