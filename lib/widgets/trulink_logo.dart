import 'package:flutter/material.dart';
import 'package:trulink/theme/app_colors.dart';

/// Minimal geometric shield-and-link emblem for TRULink.
class TruLinkLogo extends StatelessWidget {
  const TruLinkLogo({
    super.key,
    this.size = 36,
    this.showShadow = false,
  });

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_outlined,
            color: Colors.white.withValues(alpha: 0.92),
            size: size * 0.62,
          ),
          Icon(
            Icons.link_rounded,
            color: const Color(0xFF93C5FD),
            size: size * 0.34,
          ),
        ],
      ),
    );
  }
}
