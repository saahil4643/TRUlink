import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trulink/app.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/services/demo_scanner_service.dart';

void main() {
  group('DemoScannerService', () {
    test('validates empty, whitespace, and malformed URLs', () {
      final service = DemoScannerService(seedInitialHistory: false);

      expect(service.validateUrl(''), isNotNull);
      expect(service.validateUrl('   '), isNotNull);
      expect(service.validateUrl('https://bad url.com'), isNotNull);
      expect(service.validateUrl('notadomain'), isNotNull);
      expect(service.validateUrl('ftp://example.com'), isNotNull);

      expect(service.validateUrl('https://flutter.dev'), isNull);
      expect(service.validateUrl('example.com'), isNull);
    });

    test('produces deterministic legitimate and malicious results and updates stats',
        () async {
      final service = DemoScannerService(
        scanDelay: Duration.zero,
        seedInitialHistory: false,
      );

      final safeResult = await service.scanUrl('https://flutter.dev');
      expect(safeResult.status, ScanStatus.legitimate);
      expect(safeResult.riskLevel, RiskLevel.low);
      expect(service.totalScans, 1);
      expect(service.safeCount, 1);
      expect(service.maliciousCount, 0);

      final maliciousResult = await service.scanUrl(
        'http://secure-login-verify.xyz/update',
      );
      expect(maliciousResult.status, ScanStatus.malicious);
      expect(maliciousResult.riskLevel, RiskLevel.high);
      expect(maliciousResult.indicators, isNotEmpty);
      expect(service.totalScans, 2);
      expect(service.safeCount, 1);
      expect(service.maliciousCount, 1);
    });
  });

  group('TRULink App Navigation & Scanning Workflow', () {
    testWidgets('Splash navigates automatically to Home Dashboard',
        (tester) async {
      final service = DemoScannerService(scanDelay: Duration.zero);

      await tester.pumpWidget(
        TruLinkApp(
          scannerService: service,
          splashDuration: const Duration(milliseconds: 200),
        ),
      );

      expect(find.text('TRULink'), findsOneWidget);
      expect(find.text('Know Before You Click.'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Stay Safe Online.'), findsOneWidget);
      expect(find.text('Total Scans'), findsOneWidget);
    });

    testWidgets('Full scan workflow updates stats, history, and filters',
        (tester) async {
      final service = DemoScannerService(
        scanDelay: Duration.zero,
        seedInitialHistory: false,
      );

      await tester.pumpWidget(
        TruLinkApp(
          scannerService: service,
          skipSplash: true,
        ),
      );

      // Navigate to Scan tab
      await tester.tap(find.text('Scan'));
      await tester.pumpAndSettle();

      expect(find.text('URL Scanner'), findsOneWidget);

      // Test empty validation
      await tester.tap(find.text('Scan URL').last);
      await tester.pumpAndSettle();
      expect(find.text('Please enter a URL to scan.'), findsOneWidget);

      // Scan a legitimate URL
      await tester.enterText(find.byType(TextField).last, 'https://dart.dev');
      await tester.tap(find.text('Scan URL').last);
      await tester.pumpAndSettle();

      expect(find.text('Legitimate URL'), findsOneWidget);
      expect(find.text('Risk Level: Low'), findsOneWidget);

      // Tap Scan Another URL -> returns to Scan tab
      final scanAnotherBtn = find.text('Scan Another URL');
      await tester.ensureVisible(scanAnotherBtn);
      await tester.tap(scanAnotherBtn);
      await tester.pumpAndSettle();

      // Scan a malicious URL
      await tester.enterText(
        find.byType(TextField).last,
        'http://verify-account-login.xyz/confirm',
      );
      await tester.tap(find.text('Scan URL').last);
      await tester.pumpAndSettle();

      expect(find.text('Malicious URL Detected'), findsOneWidget);
      expect(find.text('Risk Level: High'), findsOneWidget);
      expect(find.text('Suspicious Indicators'), findsOneWidget);

      // Back to Dashboard
      final backToDashBtn = find.text('Back to Dashboard');
      await tester.ensureVisible(backToDashBtn);
      await tester.tap(backToDashBtn);
      await tester.pumpAndSettle();
      expect(find.text('Stay Safe Online.'), findsOneWidget);
      expect(service.totalScans, 2);

      // Navigate to History tab and test filters
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('All (2)'), findsOneWidget);
      expect(find.text('Safe (1)'), findsOneWidget);
      expect(find.text('Malicious (1)'), findsOneWidget);

      await tester.tap(find.text('Malicious (1)'));
      await tester.pumpAndSettle();
      expect(find.text('verify-account-login.xyz'), findsOneWidget);
      expect(find.text('dart.dev'), findsNothing);

      // Navigate to About tab
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('About TRULink'), findsOneWidget);
      expect(find.text('Random Forest'), findsOneWidget);
      expect(find.text('XGBoost'), findsOneWidget);
      expect(find.text('LightGBM'), findsOneWidget);
      expect(find.text('FastAPI'), findsOneWidget);
    });
  });
}
