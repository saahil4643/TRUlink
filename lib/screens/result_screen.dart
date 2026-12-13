import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/theme/app_colors.dart';
import 'package:trulink/widgets/scan_result_card.dart';

/// Displays the simulated scan result for a legitimate or malicious URL.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.onScanAnother,
    required this.onBackToDashboard,
  });

  final ScanResult result;
  final VoidCallback onScanAnother;
  final VoidCallback onBackToDashboard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        title: const Text('Scan Result'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScanResultCard(result: result),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: onScanAnother,
                icon: const Icon(Icons.radar_rounded, size: 19),
                label: const Text('Scan Another URL'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onBackToDashboard,
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
