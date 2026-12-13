import 'package:flutter/material.dart';
import 'package:trulink/theme/app_colors.dart';
import 'package:trulink/widgets/trulink_logo.dart';

/// Displays project overview, objectives, core technologies, and ML algorithms.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<String> _coreTechnologies = [
    'Flutter',
    'Python',
    'FastAPI',
    'PostgreSQL',
  ];

  static const List<String> _mlAlgorithms = [
    'Random Forest',
    'XGBoost',
    'LightGBM',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        title: const Text('About TRULink'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    TruLinkLogo(size: 60),
                    SizedBox(height: 14),
                    Text(
                      'TRULink',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Know Before You Click.',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Detection and Classification of Malicious URLs Using Hybrid Machine Learning Techniques',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Project Description
              const _InfoCard(
                title: 'Project Description',
                body:
                    'TRULink is a machine-learning-based malicious URL detection system designed to identify potentially harmful and phishing URLs using URL feature extraction and hybrid classification techniques.',
              ),
              const SizedBox(height: 14),

              // Project Objective
              const _InfoCard(
                title: 'Project Objective',
                body:
                    'To provide users with a fast, accessible, and reliable pre-click verification tool that analyzes suspicious web links and reduces exposure to phishing, credential theft, and malware distribution.',
              ),
              const SizedBox(height: 14),

              // Core Technologies
              const _TagListCard(
                title: 'Core Technologies',
                icon: Icons.layers_outlined,
                items: _coreTechnologies,
              ),
              const SizedBox(height: 14),

              // Machine Learning Algorithms
              const _TagListCard(
                title: 'Machine Learning Algorithms',
                icon: Icons.hub_outlined,
                items: _mlAlgorithms,
              ),
              const SizedBox(height: 14),

              // Demo Note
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
                      Icons.science_outlined,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Frontend Demonstration Build: Scans currently use local simulated data. Backend FastAPI and ML model integration will connect in the next phase.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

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
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagListCard extends StatelessWidget {
  const _TagListCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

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
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
