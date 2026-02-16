import 'package:flutter/material.dart';

import '../../styles/app_colors.dart';

class SellerBadge extends StatelessWidget {
  final int verificationLevel;
  final String? label;
  final double iconSize;
  final double fontSize;
  final EdgeInsets padding;

  const SellerBadge({
    super.key,
    required this.verificationLevel,
    this.label,
    this.iconSize = 10,
    this.fontSize = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  });

  Color _getBadgeColor() {
    switch (verificationLevel) {
      case 2: // Trusted Seller
        return const Color(0xFF4CAF50);
      case 1: // Verified
        return const Color(0xFF2196F3);
      default: // Unverified
        return AppColors.colorGrey;
    }
  }

  String _getLabel() {
    if (label != null) return label!;
    
    switch (verificationLevel) {
      case 2:
        return 'Trusted Seller';
      case 1:
        return 'Verified';
      default:
        return 'Unverified';
    }
  }

  IconData _getIcon() {
    switch (verificationLevel) {
      case 2:
        return Icons.verified;
      case 1:
        return Icons.verified_user;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _getBadgeColor();
    
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(),
            size: iconSize,
            color: badgeColor,
          ),
          const SizedBox(width: 2),
          Text(
            _getLabel(),
            style: TextStyle(
              fontSize: fontSize,
              color: badgeColor,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ],
      ),
    );
  }
}
