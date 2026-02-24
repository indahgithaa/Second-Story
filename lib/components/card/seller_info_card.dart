import 'package:flutter/material.dart';
import 'package:second_story/components/badge/seller_badge.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerInfoCard extends StatelessWidget {
  final SellerInfo seller;
  final VoidCallback? onVisitTap;
  final bool showVisitButton;

  const SellerInfoCard({
    super.key,
    required this.seller,
    this.onVisitTap,
    this.showVisitButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
            child: Text(
              seller.fullname[0].toUpperCase(),
              style: TextStyles.primary16Semibold,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seller.fullname,
                  style: TextStyles.dark14Medium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SellerBadge(
                      verificationLevel: seller.sellerVerificationLevel,
                      label: seller.verificationLabel,
                    ),
                    if (seller.trustScore > 0) ...[
                      const SizedBox(width: AppSpacing.s),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: AppColors.colorStar,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        seller.trustScore.toStringAsFixed(1),
                        style: TextStyles.dark12Medium,
                      ),
                    ] else ...[
                      const SizedBox(width: AppSpacing.s),
                      Text(
                        'Belum ada rating',
                        style: TextStyles.grey12Regular,
                      ),
                    ],
                  ],
                ),
                if (seller.location != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    seller.location!,
                    style: TextStyles.grey12Regular,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (showVisitButton && onVisitTap != null) ...[
            const SizedBox(width: AppSpacing.s),
            OutlinedButton(
              onPressed: onVisitTap,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                side: const BorderSide(color: AppColors.colorPrimary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Kunjungi',
                style: TextStyles.primary12Regular.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
