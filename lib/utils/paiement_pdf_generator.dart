// lib/utils/paiement_pdf_generator.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';            // ← Nécessaire pour BuildContext
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Génère un PDF contenant les paiements
Future<Uint8List> generatePaiementPdf(
  List<Map<String, dynamic>> paiements, {
  String title = "Relevé des Paiements",
  String entreprise = "Bintakhim Immo",
}) async {
  final doc = pw.Document();
  final dateFormatter = DateFormat('dd/MM/yyyy');
  final currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

  // 🔹 Chargement du logo par défaut
  pw.ImageProvider? logo;
  try {
    logo = await networkImage("https://via.placeholder.com/150");
  } catch (_) {
    logo = null;
  }

  // 🔹 Calcul du total (CORRIGÉ)
  num totalMontant = 0;
  for (var p in paiements) {
    if (p["montant"] is num) {
      totalMontant += p["montant"] as num;
    }
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      header: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(children: [
            if (logo != null)
              pw.Container(width: 50, height: 50, child: pw.Image(logo!))
            else
              pw.Container(
                width: 50,
                height: 50,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Center(child: pw.Text("LOGO")),
              ),
            pw.SizedBox(width: 12),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(entreprise,
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Text(title, style: pw.TextStyle(fontSize: 12)),
              ],
            ),
          ]),
          pw.Text(dateFormatter.format(DateTime.now()),
              style: pw.TextStyle(fontSize: 11)),
        ],
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          "Page ${context.pageNumber} / ${context.pagesCount}",
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
        ),
      ),
      build: (context) => [
        pw.SizedBox(height: 20),

        pw.Text("Liste des paiements",
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),

        pw.SizedBox(height: 10),

        pw.Table.fromTextArray(
          headers: ["#", "Locataire", "Montant", "Date", "Mode"],
          data: [
            for (int i = 0; i < paiements.length; i++)
              [
                "${i + 1}",
                paiements[i]["locataire"]?.toString() ?? "—",
                currency.format(
                  (paiements[i]["montant"] is num) ? paiements[i]["montant"] : 0,
                ),
                (paiements[i]["date"] is DateTime)
                    ? dateFormatter.format(paiements[i]["date"])
                    : "—",
                paiements[i]["mode"]?.toString() ?? "—",
              ]
          ],
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignment: pw.Alignment.centerLeft,
        ),

        pw.SizedBox(height: 20),

        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              "Total : ${currency.format(totalMontant)}",
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
            )
          ],
        ),

        pw.SizedBox(height: 30),

        pw.Text("Observations :", style: pw.TextStyle(fontSize: 13)),
        pw.SizedBox(height: 6),
        pw.Text("— RAS", style: pw.TextStyle(color: PdfColors.grey700)),
      ],
    ),
  );

  return doc.save();
}

/// Ouvre un aperçu PDF (corrigé)
Future<void> previewPaiementPdf(
    BuildContext context, List<Map<String, dynamic>> paiements) async {
  final pdfData = await generatePaiementPdf(paiements);
  await Printing.layoutPdf(onLayout: (_) async => pdfData);
}
