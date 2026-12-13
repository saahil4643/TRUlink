import 'package:flutter/foundation.dart';
import 'package:trulink/models/scan_result.dart';

/// Local demonstration scanner service.
///
/// Simulates URL feature checks and classification deterministically so the
/// UI, statistics, and scan history can be demonstrated without a backend.
/// Replace [scanUrl] with an HTTP client call to the FastAPI backend once ready.
class DemoScannerService extends ChangeNotifier {
  DemoScannerService({
    this.scanDelay = const Duration(milliseconds: 1300),
    bool seedInitialHistory = true,
  }) {
    if (seedInitialHistory) {
      _history.addAll(_buildInitialDemoScans());
    }
  }

  final Duration scanDelay;
  final List<ScanResult> _history = [];

  static const List<String> _suspiciousKeywords = [
    'login',
    'verify',
    'secure',
    'account',
    'update',
    'bank',
    'paypal',
    'signin',
    'confirm',
    'wallet',
    'free',
    'bonus',
    'urgent',
    'suspended',
    'password',
    'credential',
    'token',
    'gift',
    'claim',
  ];

  static const List<String> _suspiciousTlds = [
    '.xyz',
    '.tk',
    '.ml',
    '.ga',
    '.cf',
    '.top',
    '.click',
    '.zip',
    '.gq',
  ];

  static final RegExp _ipv4HostRegex = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

  List<ScanResult> get history => List.unmodifiable(_history);

  List<ScanResult> get recentScans => _history.take(3).toList(growable: false);

  int get totalScans => _history.length;

  int get safeCount => _history.where((item) => item.status.isSafe).length;

  int get maliciousCount =>
      _history.where((item) => item.status.isMalicious).length;

  /// Normalizes user input by trimming whitespace and prepending `https://`
  /// when no scheme is provided.
  String normalizeUrl(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains('://')) return trimmed;
    return 'https://$trimmed';
  }

  /// Validates basic URL formatting. Returns `null` when valid, or a
  /// user-facing error message when invalid.
  String? validateUrl(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return 'Please enter a URL to scan.';
    }
    if (trimmed.contains(RegExp(r'\s'))) {
      return 'URLs cannot contain spaces.';
    }

    final normalized = normalizeUrl(trimmed);
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Please enter a valid URL (e.g., https://example.com).';
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return 'Only http:// and https:// URLs are supported.';
    }

    final host = uri.host;
    final hasValidDot = host.contains('.') &&
        !host.startsWith('.') &&
        !host.endsWith('.') &&
        !host.contains('..');
    if (!hasValidDot && host != 'localhost') {
      return 'Please enter a valid domain name (e.g., example.com).';
    }

    return null;
  }

  /// Simulates scanning [rawInput] and records the deterministic demo result
  /// in the session history.
  Future<ScanResult> scanUrl(String rawInput) async {
    final validationError = validateUrl(rawInput);
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final normalized = normalizeUrl(rawInput);
    final uri = Uri.parse(normalized);

    await Future<void>.delayed(scanDelay);

    final result = _evaluateDeterministically(normalized, uri);
    _history.insert(0, result);
    notifyListeners();
    return result;
  }

  void clearHistory() {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
  }

  ScanResult _evaluateDeterministically(String normalizedUrl, Uri uri) {
    final lowerUrl = normalizedUrl.toLowerCase();
    final lowerHost = uri.host.toLowerCase();

    final hasLongUrl = normalizedUrl.length > 60;
    final hasSuspiciousKeyword = _suspiciousKeywords.any(
      (kw) => lowerUrl.contains(kw),
    );
    final hasSuspiciousTld = _suspiciousTlds.any(
      (tld) => lowerHost.endsWith(tld),
    );
    final hasIpHost = _ipv4HostRegex.hasMatch(lowerHost);
    final hasManyHyphens = '-'.allMatches(lowerHost).length >= 2;
    final hasManySubdomains = '.'.allMatches(lowerHost).length >= 3;
    final hasAtSymbol = uri.userInfo.isNotEmpty || normalizedUrl.contains('@');
    final usesInsecureHttp = uri.scheme.toLowerCase() == 'http';

    final unusualDomain =
        hasSuspiciousTld || hasIpHost || hasManyHyphens || hasManySubdomains || hasAtSymbol;

    final isMalicious = hasSuspiciousKeyword ||
        unusualDomain ||
        (hasLongUrl && usesInsecureHttp);

    final indicators = <String>[];
    if (isMalicious) {
      if (hasLongUrl) {
        indicators.add('Unusual URL length');
      }
      if (hasSuspiciousKeyword) {
        indicators.add('Suspicious keywords');
      }
      if (unusualDomain) {
        indicators.add('Unusual domain structure');
      }
      // Ensure standard demonstration indicators are present for malicious links
      if (indicators.isEmpty) {
        indicators.addAll([
          'Unusual URL length',
          'Suspicious keywords',
          'Unusual domain structure',
        ]);
      }
    }

    final hash = normalizedUrl.codeUnits.fold<int>(
      0,
      (acc, unit) => (acc * 31 + unit) & 0x7FFFFFFF,
    );

    final confidence = isMalicious
        ? 87.5 + (hash % 110) / 10.0 // 87.5% - 98.4%
        : 92.0 + (hash % 72) / 10.0; // 92.0% - 99.1%

    final now = DateTime.now();

    return ScanResult(
      id: '${now.microsecondsSinceEpoch}-$hash',
      url: normalizedUrl,
      domain: uri.host,
      scannedAt: now,
      status: isMalicious ? ScanStatus.malicious : ScanStatus.legitimate,
      riskLevel: isMalicious ? RiskLevel.high : RiskLevel.low,
      confidenceScore: double.parse(confidence.toStringAsFixed(1)),
      explanation: isMalicious
          ? 'Simulated analysis detected lexical and structural patterns commonly associated with phishing or deceptive URLs.'
          : 'Simulated analysis found standard domain formatting with no common phishing keywords or structural anomalies.',
      recommendation: isMalicious
          ? 'Do not open this link or enter personal information on this website.'
          : 'This URL appears safe based on the available analysis. Always remain cautious when visiting websites.',
      indicators: indicators,
      isSimulated: true,
    );
  }

  List<ScanResult> _buildInitialDemoScans() {
    final now = DateTime.now();
    return [
      ScanResult(
        id: 'demo-1',
        url: 'https://docs.flutter.dev/ui',
        domain: 'docs.flutter.dev',
        scannedAt: now.subtract(const Duration(minutes: 18)),
        status: ScanStatus.legitimate,
        riskLevel: RiskLevel.low,
        confidenceScore: 97.4,
        explanation:
            'Simulated analysis found standard domain formatting with no common phishing keywords or structural anomalies.',
        recommendation:
            'This URL appears safe based on the available analysis. Always remain cautious when visiting websites.',
      ),
      ScanResult(
        id: 'demo-2',
        url: 'http://secure-login-verify-account.xyz/auth/update',
        domain: 'secure-login-verify-account.xyz',
        scannedAt: now.subtract(const Duration(hours: 2)),
        status: ScanStatus.malicious,
        riskLevel: RiskLevel.high,
        confidenceScore: 95.8,
        explanation:
            'Simulated analysis detected lexical and structural patterns commonly associated with phishing or deceptive URLs.',
        recommendation:
            'Do not open this link or enter personal information on this website.',
        indicators: const [
          'Unusual URL length',
          'Suspicious keywords',
          'Unusual domain structure',
        ],
      ),
      ScanResult(
        id: 'demo-3',
        url: 'https://github.com/flutter/flutter',
        domain: 'github.com',
        scannedAt: now.subtract(const Duration(hours: 5)),
        status: ScanStatus.legitimate,
        riskLevel: RiskLevel.low,
        confidenceScore: 98.2,
        explanation:
            'Simulated analysis found standard domain formatting with no common phishing keywords or structural anomalies.',
        recommendation:
            'This URL appears safe based on the available analysis. Always remain cautious when visiting websites.',
      ),
    ];
  }
}
