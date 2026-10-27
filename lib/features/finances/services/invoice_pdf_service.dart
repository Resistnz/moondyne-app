import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../../core/security/secure_storage_service.dart';

class InvoiceData {
  final String invoiceNumber;
  final String bandName;
  final String bandAbn;
  final String recipientName;
  final String? recipientEmail;
  final String? recipientAddress;
  final DateTime issueDate;
  final DateTime dueDate;
  final String description;
  final double amount;
  final String bankName;
  final String accountName;
  final String bsb;
  final String accountNumber;
  final String paymentTerms;
  final String contactEmail;
  final String? notes;

  InvoiceData({
    required this.invoiceNumber,
    required this.bandName,
    required this.bandAbn,
    required this.recipientName,
    this.recipientEmail,
    this.recipientAddress,
    required this.issueDate,
    required this.dueDate,
    required this.description,
    required this.amount,
    required this.bankName,
    required this.accountName,
    required this.bsb,
    required this.accountNumber,
    required this.paymentTerms,
    required this.contactEmail,
    this.notes,
  });
}
class InvoicePdfService {
  final SecureStorageService _storage;

  InvoicePdfService(this._storage);

  SecureStorageService get storage => _storage;

  /// Check if a generated invoice PDF file exists for a given invoice number
  Future<File?> findExistingInvoicePdf(String invoiceNumber) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final safeNum = invoiceNumber.replaceAll(RegExp(r'[^\w\-]'), '_');
      final file = File('${tempDir.path}/invoices/Invoice_$safeNum.pdf');
      if (await file.exists()) {
        return file;
      }
    } catch (_) {}
    return null;
  }

  /// Load current default invoice details from persistent settings
  Future<InvoiceData> prepareInvoiceData({
    required String recipientName,
    required String description,
    required double amount,
    DateTime? issueDate,
    DateTime? dueDate,
    String? recipientEmail,
    String? recipientAddress,
    String? customInvoiceNumber,
    String? notes,
  }) async {
    final bandName = await _storage.getInvoiceBandName();
    final bandAbn = await _storage.getInvoiceBandAbn();
    final bankName = await _storage.getInvoiceBankName();
    final accountName = await _storage.getInvoiceAccountName();
    final bsb = await _storage.getInvoiceBsb();
    final accountNumber = await _storage.getInvoiceAccountNumber();
    final paymentTerms = await _storage.getInvoicePaymentTerms();
    final contactEmail = await _storage.getInvoiceEmail();
    final prefix = await _storage.getInvoicePrefix();
    final nextNum = await _storage.getInvoiceNextNumber();

    final actualIssueDate = issueDate ?? DateTime.now();
    final actualDueDate = dueDate ?? actualIssueDate.add(const Duration(days: 7));
    final invoiceNumber = customInvoiceNumber != null && customInvoiceNumber.trim().isNotEmpty
        ? customInvoiceNumber.trim()
        : '$prefix$nextNum';

    return InvoiceData(
      invoiceNumber: invoiceNumber,
      bandName: bandName,
      bandAbn: bandAbn,
      recipientName: recipientName.trim().isNotEmpty ? recipientName.trim() : 'Venue / Client',
      recipientEmail: recipientEmail,
      recipientAddress: recipientAddress,
      issueDate: actualIssueDate,
      dueDate: actualDueDate,
      description: description.trim().isNotEmpty ? description.trim() : 'Live Musical Performance',
      amount: amount,
      bankName: bankName,
      accountName: accountName,
      bsb: bsb,
      accountNumber: accountNumber,
      paymentTerms: paymentTerms,
      contactEmail: contactEmail,
      notes: notes,
    );
  }

  /// Builds ATO-compliant Tax Invoice PDF and saves to local temporary storage
  Future<File> generateInvoicePdf(InvoiceData data) async {
    final pdf = pw.Document();

    final dateFormat = DateFormat('d MMMM yyyy');
    final currencyFormat = NumberFormat('\$#,##0.00');

    final primaryColor = PdfColor.fromHex('#1E293B'); // Slate 800
    final accentColor = PdfColor.fromHex('#6366F1'); // Indigo Accent
    final lightBgColor = PdfColor.fromHex('#F8FAFC'); // Slate 50
    final borderColor = PdfColor.fromHex('#E2E8F0'); // Slate 200
    final textDark = PdfColor.fromHex('#0F172A'); // Slate 900
    final textMuted = PdfColor.fromHex('#64748B'); // Slate 500

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Top Header with Band Name & TAX INVOICE title
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        data.bandName.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 26,
                          fontWeight: pw.FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'ABN: ${data.bandAbn}',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: textMuted,
                        ),
                      ),
                      pw.Text(
                        'Email: ${data.contactEmail}',
                        style: pw.TextStyle(fontSize: 10, color: textMuted),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: pw.BoxDecoration(
                          color: primaryColor,
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                        ),
                        child: pw.Text(
                          'TAX INVOICE',
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Invoice #: ${data.invoiceNumber}',
                        style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      pw.Text(
                        'Date: ${dateFormat.format(data.issueDate)}',
                        style: pw.TextStyle(fontSize: 10, color: textMuted),
                      ),
                      pw.Text(
                        'Due Date: ${dateFormat.format(data.dueDate)}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 24),
              pw.Divider(color: borderColor, thickness: 1),
              pw.SizedBox(height: 16),

              // "BILL TO" Box
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: lightBgColor,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: borderColor),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BILL TO:',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: textMuted,
                              letterSpacing: 0.8,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            data.recipientName,
                            style: pw.TextStyle(
                              fontSize: 15,
                              fontWeight: pw.FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          if (data.recipientAddress != null && data.recipientAddress!.isNotEmpty)
                            pw.Text(
                              data.recipientAddress!,
                              style: pw.TextStyle(fontSize: 10, color: textMuted),
                            ),
                          if (data.recipientEmail != null && data.recipientEmail!.isNotEmpty)
                            pw.Text(
                              data.recipientEmail!,
                              style: pw.TextStyle(fontSize: 10, color: textMuted),
                            ),
                        ],
                      ),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'PAYMENT TERMS:',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: textMuted,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          data.paymentTerms,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Line Items Table
              pw.Table(
                border: pw.TableBorder(
                  horizontalInside: pw.BorderSide(color: borderColor, width: 0.5),
                  bottom: pw.BorderSide(color: borderColor, width: 1),
                ),
                columnWidths: {
                  0: const pw.FlexColumnWidth(5),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2),
                },
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: primaryColor),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: pw.Text(
                          'DESCRIPTION',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: pw.Text(
                          'QTY',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: pw.Text(
                          'RATE (AUD)',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: pw.Text(
                          'AMOUNT (AUD)',
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Item Row
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              data.description,
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: textDark,
                              ),
                            ),
                            if (data.notes != null && data.notes!.isNotEmpty) ...[
                              pw.SizedBox(height: 4),
                              pw.Text(
                                data.notes!,
                                style: pw.TextStyle(fontSize: 10, color: textMuted),
                              ),
                            ],
                          ],
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        child: pw.Text(
                          '1',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(fontSize: 11, color: textDark),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        child: pw.Text(
                          currencyFormat.format(data.amount),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontSize: 11, color: textDark),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        child: pw.Text(
                          currencyFormat.format(data.amount),
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 12),

              // Total Calculation Row
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 220,
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Subtotal:', style: pw.TextStyle(fontSize: 11, color: textMuted)),
                            pw.Text(currencyFormat.format(data.amount), style: pw.TextStyle(fontSize: 11, color: textDark)),
                          ],
                        ),
                        pw.SizedBox(height: 4),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('GST (0%):', style: pw.TextStyle(fontSize: 11, color: textMuted)),
                            pw.Text('\$0.00', style: pw.TextStyle(fontSize: 11, color: textDark)),
                          ],
                        ),
                        pw.SizedBox(height: 6),
                        pw.Divider(color: borderColor),
                        pw.SizedBox(height: 4),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              'TOTAL DUE:',
                              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: textDark),
                            ),
                            pw.Text(
                              currencyFormat.format(data.amount),
                              style: pw.TextStyle(
                                fontSize: 15,
                                fontWeight: pw.FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 2),
                        pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            'GST Not Applicable (Not Registered)',
                            style: pw.TextStyle(fontSize: 8, color: textMuted, fontStyle: pw.FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // Payment Details & Direct Deposit Box
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: lightBgColor,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: borderColor),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'HOW TO PAY (DIRECT EFT / BANK TRANSFER):',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: textDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('Bank: ${data.bankName}', style: pw.TextStyle(fontSize: 10, color: textDark)),
                              pw.SizedBox(height: 2),
                              pw.Text('Account Name: ${data.accountName}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: textDark)),
                            ],
                          ),
                        ),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('BSB: ${data.bsb}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: textDark)),
                              pw.SizedBox(height: 2),
                              pw.Text('Account #: ${data.accountNumber}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: textDark)),
                              pw.SizedBox(height: 2),
                              pw.Text('Reference: ${data.invoiceNumber}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: accentColor)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 16),

              // Footer Note
              pw.Center(
                child: pw.Text(
                  'Thank you for supporting Western Australian live rock music! | Queries: ${data.contactEmail}',
                  style: pw.TextStyle(fontSize: 9, color: textMuted),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Save to temp directory
    final tempDir = await getTemporaryDirectory();
    final invoiceDir = Directory('${tempDir.path}/invoices');
    if (!await invoiceDir.exists()) {
      await invoiceDir.create(recursive: true);
    }

    final safeNum = data.invoiceNumber.replaceAll(RegExp(r'[^\w\-]'), '_');
    final filePath = '${invoiceDir.path}/Invoice_$safeNum.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  /// 1-Tap Share / Send Invoice PDF via native share sheet (email, files, messaging)
  Future<void> shareInvoicePdf(File pdfFile, {required String invoiceNumber, required String recipientName}) async {
    // ignore: deprecated_member_use
    await Share.shareXFiles(
      [XFile(pdfFile.path, mimeType: 'application/pdf')],
      text: 'Tax Invoice $invoiceNumber for $recipientName - Moondyne Band',
      subject: 'Tax Invoice $invoiceNumber - Moondyne Band',
    );
  }
}
