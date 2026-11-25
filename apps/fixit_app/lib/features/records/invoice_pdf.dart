import 'dart:typed_data';

import 'package:fixit_core/fixit_core.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds the PDF invoice for a service record, client-side. English only,
/// because the built-in PDF fonts can't render Devanagari.
Future<Uint8List> buildInvoicePdf(ServiceRecord r, {required String customerName}) async {
  final doc = pw.Document(title: 'Fixit invoice ${r.invoiceNo}', author: 'Fixit');
  final green = PdfColor.fromHex('#006C49');
  final grey = PdfColor.fromHex('#44474C');
  final date = DateFormat('d MMM yyyy');
  String npr(int v) => 'NPR ${Npr.group(v)}';

  pw.Widget row(String label, String value, {bool bold = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Text(label, style: pw.TextStyle(color: bold ? null : grey)),
        ),
        pw.Text(value, style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    ),
  );

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Fixit',
                      style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: green),
                    ),
                    pw.Text('Household services, Kathmandu Valley', style: pw.TextStyle(color: grey)),
                  ],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('TAX INVOICE', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  pw.Text(r.invoiceNo),
                  pw.Text(date.format(r.completedAt)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('BILLED TO', style: pw.TextStyle(color: grey, fontSize: 9)),
                    pw.Text(customerName),
                    if (r.address != null) pw.Text('${r.address!.wardTole}, ${r.address!.landmark}'),
                  ],
                ),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('PROFESSIONAL', style: pw.TextStyle(color: grey, fontSize: 9)),
                    pw.Text(r.pro.fullName),
                    if (r.pro.isFixitTeam) pw.Text('Fixit Team (employed by Fixit)'),
                    pw.Text('Booking ${r.bookingRef}'),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(r.serviceName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          if (r.scopeChips.isNotEmpty) pw.Text(r.scopeChips.join(' · ')),
          if ((r.scopeText ?? '').isNotEmpty) pw.Text(r.scopeText!, style: pw.TextStyle(color: grey)),
          pw.SizedBox(height: 16),
          if (r.parts.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: ['Part', 'Qty', 'Unit price', 'Amount'],
              data: [
                for (final p in r.parts) [p.name, '${p.qty}', npr(p.unitPrice), npr(p.total)],
              ],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: green),
              cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
            ),
          pw.SizedBox(height: 12),
          pw.Container(
            width: 260,
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(left: 200),
            child: pw.Column(
              children: [
                row('Labour', npr(r.labourCharge)),
                if (r.visitCharge > 0) row('Visit charge', npr(r.visitCharge)),
                row('Parts', npr(r.partsTotal)),
                if (r.discount > 0) row('Discount', '- ${npr(r.discount)}'),
                pw.Divider(),
                row('Total', npr(r.total), bold: true),
                row('Paid by', r.payment.name.toUpperCase()),
              ],
            ),
          ),
          pw.SizedBox(height: 24),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: green),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Warranty',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: green),
                ),
                pw.Text(
                  '${r.warrantyDays} days, valid until ${date.format(r.warrantyExpiresAt)}. '
                  'Covers the work listed above. Claim from this record in the Fixit app.',
                ),
                if (r.warrantyByFixit) pw.Text('Warranty provided by Fixit.'),
              ],
            ),
          ),
          if ((r.proNotes ?? '').isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text("Professional's notes: ${r.proNotes}", style: pw.TextStyle(color: grey)),
          ],
          pw.Spacer(),
          pw.Text(
            'Generated by the Fixit app. Personal data is handled under the Privacy Act, 2075 (2018) of Nepal.',
            style: pw.TextStyle(color: grey, fontSize: 8),
          ),
        ],
      ),
    ),
  );
  return doc.save();
}
