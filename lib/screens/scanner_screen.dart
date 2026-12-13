import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/services/demo_scanner_service.dart';
import 'package:trulink/theme/app_colors.dart';
import 'package:trulink/widgets/url_input_card.dart';

/// Dedicated URL scanning screen with validation, loading animation, and sample presets.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({
    super.key,
    required this.scannerService,
    required this.onScanCompleted,
  });

  final DemoScannerService scannerService;
  final ValueChanged<ScanResult> onScanCompleted;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final TextEditingController _urlController = TextEditingController();
  String? _errorText;
  bool _isScanning = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _errorText = 'Unable to scan URL. Please check the format.';
      });
    }
  }

  void _fillSampleUrl(String sampleUrl) {
    if (_isScanning) return;
    _urlController.text = sampleUrl;
    _urlController.selection = TextSelection.fromPosition(
      TextPosition(offset: sampleUrl.length),
    );
    setState(() => _errorText = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        title: const Text('URL Scanner'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Inspect a Link',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter or paste any web address to run a simulated safety check before opening it.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              UrlInputCard(
                controller: _urlController,
                errorText: _errorText,
                isScanning: _isScanning,
                showClearButton: true,
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
                onScan: _startScan,
              ),
              const SizedBox(height: 16),

              if (_isScanning)
                const _ScanningProgressCard()
              else ...[
                // Quick Demo Samples
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo Test Links',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap a sample below to populate the scanner.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: AppColors.safe,
                            ),
                            label: const Text('Legitimate Sample'),
                            backgroundColor: AppColors.safeSurface,
                            side: const BorderSide(color: AppColors.safeBorder),
                            labelStyle: const TextStyle(
                              color: AppColors.safe,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                            onPressed: () =>
                                _fillSampleUrl('https://developer.android.com'),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: AppColors.threat,
                            ),
                            label: const Text('Malicious Sample'),
                            backgroundColor: AppColors.threatSurface,
                            side: const BorderSide(color: AppColors.threatBorder),
                            labelStyle: const TextStyle(
                              color: AppColors.threat,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                            onPressed: () => _fillSampleUrl(
                              'http://verify-account-login-security.xyz/confirm',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Demo Mode: Results are generated locally using deterministic rules for presentation purposes.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanningProgressCard extends StatelessWidget {
  const _ScanningProgressCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: const Column(
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.accent,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Analyzing URL Structure...',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Running simulated lexical & domain checks',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
