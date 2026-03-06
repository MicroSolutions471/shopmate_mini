import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/invoice.dart';
import '../models/shop.dart';
import '../../core/utils/currency_formatter.dart';

class PdfGenerator {
  static Future<void> generateAndPrintReceipt({
    required Invoice invoice,
    Shop? shop,
    required String footerContent,
  }) async {
    final pdf = pw.Document();

    final shopName = shop?.name ?? 'Shop Mate';
    final shopAddress = shop?.address ?? '';

    // Define subtle colors
    final primaryColor = PdfColor.fromHex('#7C3AED');
    final secondaryColor = PdfColor.fromHex('#F3F4F6');
    final textColor = PdfColor.fromHex('#374151'); // Softer than black
    final textSecondaryColor = PdfColor.fromHex('#9CA3AF');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10), // More compact margin
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Minimalist Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      shopName,
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    if (shopAddress.isNotEmpty) ...[
                      pw.SizedBox(height: 1),
                      pw.Text(
                        shopAddress,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 8,
                          color: textSecondaryColor,
                        ),
                      ),
                    ],
                    pw.SizedBox(height: 6),
                    pw.Container(
                      width: 40,
                      height: 0.5,
                      color: primaryColor.shade(0.2),
                    ),
                    pw.SizedBox(height: 8),
                  ],
                ),
              ),

              // Date & Customer (Compact)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'CUSTOMER',
                        style: pw.TextStyle(
                          fontSize: 6,
                          color: textSecondaryColor,
                        ),
                      ),
                      pw.Text(
                        invoice.customerName,
                        style: pw.TextStyle(fontSize: 8, color: textColor),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'DATE',
                        style: pw.TextStyle(
                          fontSize: 6,
                          color: textSecondaryColor,
                        ),
                      ),
                      pw.Text(
                        invoice.date,
                        style: pw.TextStyle(fontSize: 8, color: textColor),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 12),

              // Table Header (Modern & Tight)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  vertical: 3,
                  horizontal: 2,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: secondaryColor, width: 0.5),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        'Item',
                        style: pw.TextStyle(
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'Qty',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Price',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Total',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Items List (Clean)
              ...invoice.items.map((item) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 2,
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Text(
                          item.title,
                          style: pw.TextStyle(fontSize: 8, color: textColor),
                        ),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          '${item.quantity}',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(fontSize: 8, color: textColor),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          CurrencyFormatter.format(item.price),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontSize: 8, color: textColor),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          CurrencyFormatter.format(item.price * item.quantity),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontSize: 8, color: textColor),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              pw.SizedBox(height: 6),
              pw.Divider(thickness: 0.3, color: secondaryColor),
              pw.SizedBox(height: 4),

              // Total Section (Elegant)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  pw.Text(
                    'Rs. ${CurrencyFormatter.format(invoice.totalAmount)}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 24),

              // Subtle Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      footerContent.toUpperCase(),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 6.5,
                        fontWeight: pw.FontWeight.bold,
                        color: textSecondaryColor,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Generated by Shop Mate',
                      style: pw.TextStyle(
                        fontSize: 5,
                        fontStyle: pw.FontStyle.italic,
                        color: PdfColor.fromHex('#D1D5DB'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name:
          'Receipt_${invoice.customerName}_${invoice.date.replaceAll('/', '-')}',
    );
  }
}
