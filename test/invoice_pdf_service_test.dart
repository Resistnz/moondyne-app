import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moondyne_band/core/security/secure_storage_service.dart';
import 'package:moondyne_band/features/finances/services/invoice_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> mockSecureStorage = {};
  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('invoice_test_');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (call) async {
      if (call.method == 'read') {
        final key = call.arguments['key'] as String?;
        return mockSecureStorage[key];
      } else if (call.method == 'write') {
        final key = call.arguments['key'] as String;
        final value = call.arguments['value'] as String;
        mockSecureStorage[key] = value;
        return null;
      }
      return null;
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async {
      if (call.method == 'getTemporaryDirectory') {
        return tempDir.path;
      }
      return tempDir.path;
    });
  });

  tearDownAll(() {
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('InvoicePdfService & ATO Tax Invoice Tests', () {
    late SecureStorageService storage;
    late InvoicePdfService pdfService;

    setUp(() {
      mockSecureStorage.clear();
      storage = SecureStorageService();
      pdfService = InvoicePdfService(storage);
    });

    test('Prepares default invoice data with persistent defaults', () async {
      final data = await pdfService.prepareInvoiceData(
        recipientName: 'The Bird',
        description: 'Headline Live Performance at The Bird',
        amount: 650.0,
      );

      expect(data.bandName, 'Moondyne');
      expect(data.bandAbn, '54 812 940 312');
      expect(data.recipientName, 'The Bird');
      expect(data.amount, 650.0);
      expect(data.bsb, '066-123');
      expect(data.accountNumber, '1289 4567');
      expect(data.invoiceNumber.isNotEmpty, true);
    });

    test('Generates valid ATO-compliant PDF Tax Invoice file', () async {
      final data = InvoiceData(
        invoiceNumber: 'MD-1001',
        bandName: 'Moondyne',
        bandAbn: '54 812 940 312',
        recipientName: 'Rosemount Hotel',
        issueDate: DateTime(2026, 10, 27),
        dueDate: DateTime(2026, 11, 3),
        description: 'Headline Live Performance',
        amount: 800.0,
        bankName: 'Commonwealth Bank of Australia',
        accountName: 'Moondyne Band',
        bsb: '066-123',
        accountNumber: '1289 4567',
        paymentTerms: 'Net 7 Days',
        contactEmail: 'booking@moondyne.band',
        notes: 'Tech Contact: Toby',
      );

      final pdfFile = await pdfService.generateInvoicePdf(data);

      expect(pdfFile, isA<File>());
      expect(await pdfFile.exists(), true);
      expect(await pdfFile.length(), greaterThan(1000)); // Non-empty valid PDF bytes
      expect(pdfFile.path.endsWith('.pdf'), true);

      // Verify findExistingInvoicePdf detects the compiled file
      final found = await pdfService.findExistingInvoicePdf('MD-1001');
      expect(found, isNotNull);
      expect(found!.path, pdfFile.path);
    });
  });
}
