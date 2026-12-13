import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/theme/app_colors.dart';

/// Displays the detailed outcome for either a Legitimate or Malicious URL scan.
class ScanResultCard extends StatelessWidget {
  const ScanResultCard({
    super.key,
    required this.result,
  });

  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final isMalicious = result.status.isMalicious;
    final statusColor = isMalicious ? AppColors.threat : AppColors.safe;
    final statusBg =
        isMalicious ? AppColors.threatSurface : AppColors.safeSurface;
    final statusBorder =
        isMalicious ? AppColors.threatBorder : AppColors.safeBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Demo disclaimer banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.science_outlined,
                size: 16,
                color: AppColors.accent,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Simulated Demo Result — For academic demonstration only.',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Primary Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: statusBorder, width: 1.5),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: statusBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isMalicious
                      ? Icons.gpp_bad_rounded
                      : Icons.verified_user_rounded,
                  size: 34,
                  color: statusColor,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isMalicious ? 'Malicious URL Detected' : 'Legitimate URL',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _MetaPill(
                    label: 'Risk Level: ${result.riskLevel.label}',
                    color: statusColor,
                    background: statusBg,
                  ),
                  _MetaPill(
                    label:
                        'Confidence: ${result.confidenceScore.toStringAsFixed(1)}% (Demo)',
                    color: AppColors.primary,
                    background: AppColors.secondaryBackground,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Submitted URL Card
        _SectionCard(
          title: 'Submitted URL',
          child: SelectableText(
            result.url,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Malicious Indicators or Safe Explanation
        if (isMalicious && result.indicators.isNotEmpty) ...[
          _SectionCard(
            title: 'Suspicious Indicators',
            child: Column(
              children: result.indicators
                  .map(
                    (indicator) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: AppColors.threat,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              indicator,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
        ] else ...[
          _SectionCard(
            title: 'Analysis Summary',
            child: Text(
              result.explanation,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Safety Recommendation
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: statusBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: statusBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isMalicious
                    ? Icons.shield_outlined
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: statusColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safety Recommendation',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.recommendation,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
