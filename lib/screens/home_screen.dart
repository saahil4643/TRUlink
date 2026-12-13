import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/services/demo_scanner_service.dart';
import 'package:trulink/theme/app_colors.dart';
import 'package:trulink/widgets/recent_scan_tile.dart';
import 'package:trulink/widgets/statistic_card.dart';
import 'package:trulink/widgets/trulink_logo.dart';
import 'package:trulink/widgets/url_input_card.dart';

/// Home Dashboard with quick URL scanner, security statistics, and recent scans.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.scannerService,
    required this.onScanCompleted,
    required this.onViewAllHistory,
    required this.onOpenResult,
    required this.onOpenAbout,
  });

  final DemoScannerService scannerService;
  final ValueChanged<ScanResult> onScanCompleted;
  final VoidCallback onViewAllHistory;
  final ValueChanged<ScanResult> onOpenResult;
  final VoidCallback onOpenAbout;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _urlController = TextEditingController();
  String? _errorText;
  bool _isScanning = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handleScan() async {
    final input = _urlController.text;
    final validationError = widget.scannerService.validateUrl(input);
    if (validationError != null) {
      setState(() => _errorText = validationError);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _errorText = null;
      _isScanning = true;
    });

    try {
      final result = await widget.scannerService.scanUrl(input);
      if (!mounted) return;
      _urlController.clear();
      setState(() => _isScanning = false);
      widget.onScanCompleted(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _errorText = 'Unable to scan URL. Please check the format.';
      });
    }
  }

  void _showSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text(
                      'Settings & Demo Controls',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Local Demo Mode',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Scans run locally with simulated results. Backend API integration is not active.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.threat,
                  ),
                  title: const Text(
                    'Clear Session Scan History',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Reset statistics and remove all demo scan records.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  onTap: () {
                    widget.scannerService.clearHistory();
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Session scan history cleared.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'About TRULink',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    widget.onOpenAbout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.scannerService,
      builder: (context, _) {
        final recentScans = widget.scannerService.recentScans;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    const TruLinkLogo(size: 36),
                    const SizedBox(width: 10),
                    const Text(
                      'TRULink',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: _showSettingsSheet,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.background,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Welcome Section
                const Text(
                  'Stay Safe Online.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Check suspicious links before you click.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 18),

                // Quick URL Scanner Card
                UrlInputCard(
                  controller: _urlController,
                  errorText: _errorText,
                  isScanning: _isScanning,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  onScan: _handleScan,
                ),
                const SizedBox(height: 24),

                // Security Statistics
                const Text(
                  'Security Overview',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatisticCard(
                        label: 'Total Scans',
                        value: widget.scannerService.totalScans,
                        icon: Icons.analytics_outlined,
                        accentColor: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatisticCard(
                        label: 'Safe URLs',
                        value: widget.scannerService.safeCount,
                        icon: Icons.verified_user_outlined,
                        accentColor: AppColors.safe,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatisticCard(
                        label: 'Malicious URLs',
                        value: widget.scannerService.maliciousCount,
                        icon: Icons.gpp_bad_outlined,
                        accentColor: AppColors.threat,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent Scans
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Scans',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onViewAllHistory,
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (recentScans.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'No URLs scanned yet. Paste a link above to run a demo check.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                  )
                else
                  Column(
                    children: recentScans
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RecentScanTile(
                              result: item,
                              onTap: () => widget.onOpenResult(item),
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
