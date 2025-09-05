// lib/pdf_invoice.dart
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'models.dart';

Future<String> generateInvoicePdf(Invoice invoice, Company company) async {
  final pdf = pw.Document();
  final font = await PdfGoogleFonts.robotoRegular();
  final boldFont = await PdfGoogleFonts.robotoBold();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(32),
      build: (pw.Context context) => [
        pw.Header(
          level: 0,
          child: pw.Text(
            company.name,
            style: pw.TextStyle(
                font: boldFont, fontSize: 24, color: PdfColors.blue900),
          ),
        ),
        pw.Text('NIT: ${company.nit}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Resolución: ${company.resolution}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Dirección: ${company.address}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Teléfono: ${company.phone}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Correo: ${company.email}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Divider(color: PdfColors.blue900),
        pw.SizedBox(height: 20),
        pw.Text(
          'Factura #${invoice.number}',
          style: pw.TextStyle(
              font: boldFont, fontSize: 18, color: PdfColors.blue900),
        ),
        pw.Text(
          'Fecha: ${invoice.date.toString().substring(0, 16)}',
          style: pw.TextStyle(font: font, fontSize: 14),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Cliente: ${invoice.client.name}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('NIT/Cédula: ${invoice.client.id}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Dirección: ${invoice.client.address}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.Text('Teléfono: ${invoice.client.phone}',
            style: pw.TextStyle(font: font, fontSize: 14)),
        pw.SizedBox(height: 20),
        pw.Table.fromTextArray(
          headers: [
            'Producto',
            'Cantidad',
            'Unidad',
            'Precio Unitario',
            'Total'
          ],
          headerStyle: pw.TextStyle(
              font: boldFont,
              fontWeight: pw.FontWeight.bold,
              fontSize: 12,
              color: PdfColors.blue900),
          cellStyle: pw.TextStyle(font: font, fontSize: 12),
          cellAlignment: pw.Alignment.centerLeft,
          data: invoice.items
              .map((item) => [
                    item.productName,
                    item.quantity.toStringAsFixed(2),
                    item.unit,
                    '\$${item.pricePerUnit.toStringAsFixed(2)}',
                    '\$${(item.quantity * item.pricePerUnit).toStringAsFixed(2)}'
                  ])
              .toList(),
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          'Total: \$${invoice.total.toStringAsFixed(2)}',
          style: pw.TextStyle(
              font: boldFont, fontSize: 16, color: PdfColors.blue900),
        ),
        pw.Text(
          'Método de Pago: ${invoice.paymentMethod}',
          style: pw.TextStyle(font: font, fontSize: 14),
        ),
      ],
    ),
  );

  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/factura_${invoice.number}.pdf');
  await file.writeAsBytes(await pdf.save());
  return file.path;
}
