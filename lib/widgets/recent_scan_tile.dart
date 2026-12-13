import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/theme/app_colors.dart';

/// Compact list tile displaying a recent or historical URL scan entry.
class RecentScanTile extends StatelessWidget {
  const RecentScanTile({
    super.key,
    required this.result,
    required this.onTap,
    this.showFullUrl = false,
    this.showRiskLevel = false,
  });

  final ScanResult result;
  final VoidCallback onTap;
  final bool showFullUrl;
  final bool showRiskLevel;

  String _formatDateTime(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final isToday = now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day;

    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    if (isToday) {
      return 'Today, $hour:$minute';
    }
    return '${months[dateTime.month - 1]} ${dateTime.day}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isMalicious = result.status.isMalicious;
    final statusColor = isMalicious ? AppColors.threat : AppColors.safe;
    final statusBg =
        isMalicious ? AppColors.threatSurface : AppColors.safeSurface;
    final statusBorder =
        isMalicious ? AppColors.threatBorder : AppColors.safeBorder;

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.domain,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (showFullUrl) ...[
                      const SizedBox(height: 2),
                      Text(
                        result.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _formatDateTime(result.scannedAt),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (showRiskLevel) ...[
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Risk: ${result.riskLevel.label}',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusBorder),
                ),
                child: Text(
                  isMalicious ? 'Malicious' : 'Safe',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
