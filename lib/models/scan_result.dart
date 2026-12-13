/// Classification outcome of a URL scan.
enum ScanStatus {
  legitimate,
  malicious;

  bool get isMalicious => this == ScanStatus.malicious;
  bool get isSafe => this == ScanStatus.legitimate;
}

/// Risk level derived from the scan classification.
enum RiskLevel {
  low,
  high;

  String get label => switch (this) {
        RiskLevel.low => 'Low',
        RiskLevel.high => 'High',
      };
}

/// Represents a single URL scan record (simulated in demo mode).
class ScanResult {
  const ScanResult({
    required this.id,
    required this.url,
    required this.domain,
    required this.scannedAt,
    required this.status,
    required this.riskLevel,
    required this.confidenceScore,
    required this.explanation,
    required this.recommendation,
    this.indicators = const [],
    this.isSimulated = true,
  });

  final String id;
  final String url;
  final String domain;
  final DateTime scannedAt;
  final ScanStatus status;
  final RiskLevel riskLevel;
  final double confidenceScore;
  final String explanation;
  final String recommendation;
  final List<String> indicators;
  final bool isSimulated;
}
