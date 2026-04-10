import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:gd_library_2416/invoice/model/product.dart';
import 'package:gd_library_2416/invoice/model/custom_row_invoice.dart';
import 'package:gd_library_2416/invoice/item_doc.dart';
import 'package:gd_library_2416/invoice/get_total_invoice.dart';

Future<void> createPDF(
  TextEditingController nameController,
  TextEditingController phoneController,
  TextEditingController addressController,
  String id,
  File image,
  BuildContext context,
  List<Product> soldProducts,
) async {

  final doc = pw.Document();

  final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

  final imageLogo = (await rootBundle.load('assets/logo.png')).buffer.asUint8List();
  final imageInvoice = pw.MemoryImage(imageLogo);

  final imageBytes = await image.readAsBytes();

  final List<CustomRow> elements = [
    CustomRow("itemName", "itemPrice", "amount", "subTotalProduct"),
    for (var product in soldProducts)
      CustomRow(
        product.name,
        product.price.toStringAsFixed(2),
        product.amount.toString(),
        (product.price * product.amount).toStringAsFixed(2),
      ),
    CustomRow("Sub Total", "", "", "Rp ${getSubTotal(soldProducts)}"),
    CustomRow(
      "Total",
      "",
      "",
      "Rp ${(double.parse(getSubTotal(soldProducts)) + double.parse(getPPNTotal(soldProducts))).toStringAsFixed(2)}",
    ),
  ];

  pw.Widget table = itemColumn(elements);

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context contextPdf) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [

            headerPDF(),

            pw.SizedBox(height: 20),

            imageFromInput(imageBytes),

            personalDataFromInput(
              nameController,
              phoneController,
              addressController,
            ),

            pw.SizedBox(height: 20),

            topOfInvoice(imageInvoice),

            pw.SizedBox(height: 10),

            table,

            pw.SizedBox(height: 10),

            barcodeKotak(id),

            barcodeGaris(id),

            pw.SizedBox(height: 20),

            footerPDF(formattedDate),

          ],
        );
      },
    ),
  );

  if (!context.mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PreviewScreen(doc: doc),
    ),
  );
}

pw.Header headerPDF() {
  return pw.Header(
    level: 0,
    child: pw.Text(
      "Modul Week 6 Library",
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 16,
      ),
    ),
  );
}

pw.Padding imageFromInput(Uint8List imageBytes) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(10),
    child: pw.Image(
      pw.MemoryImage(imageBytes),
      height: 100,
    ),
  );
}

pw.Padding personalDataFromInput(
  TextEditingController nameController,
  TextEditingController phoneController,
  TextEditingController addressController,
) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(10),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text("Name : ${nameController.text}"),
        pw.Text("Phone : ${phoneController.text}"),
        pw.Text("Address : ${addressController.text}"),
      ],
    ),
  );
}

pw.Padding topOfInvoice(pw.MemoryImage imageInvoice) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(8),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Image(imageInvoice, height: 40),
        pw.Text(
          "Awesome Product",
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

pw.Padding contentOfInvoice(String id) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(8),
    child: pw.Text("Invoice ID : $id"),
  );
}

pw.Padding barcodeKotak(String id) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(10),
    child: pw.BarcodeWidget(
      barcode: pw.Barcode.qrCode(),
      data: id,
      width: 60,
      height: 60,
    ),
  );
}

pw.Container barcodeGaris(String id) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(10),
    child: pw.BarcodeWidget(
      barcode: pw.Barcode.code128(),
      data: id,
      width: 200,
      height: 50,
    ),
  );
}

pw.Center footerPDF(String formattedDate) {
  return pw.Center(
    child: pw.Text(
      formattedDate,
      style: const pw.TextStyle(fontSize: 10),
    ),
  );
}

class PreviewScreen extends StatelessWidget {

  final pw.Document doc;

  const PreviewScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Preview"),
      ),
      body: PdfPreview(
        build: (format) => doc.save(),
      ),
    );
  }
}