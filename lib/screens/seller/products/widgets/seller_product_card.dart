import 'package:flutter/material.dart';
import 'package:second_story/controllers/seller/products/seller_product_controller.dart';
import 'package:second_story/services/seller/products/model/seller_product_model.dart';
import 'package:second_story/components/badge/condition_badge.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class SellerProductCard extends StatelessWidget {
  final SellerProductModel product;
  final SellerProductController controller;

  const SellerProductCard({
    super.key,
    required this.product,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPending = product.productStatus == ProductStatus.underReview;
    final bool isActive = product.productStatus == ProductStatus.active;
    final bool isArchived = product.productStatus == ProductStatus.archived;
    final bool isRejected = product.productStatus == ProductStatus.rejected;
    final bool isOrdered = product.productStatus == ProductStatus.ordered;
    final bool isSold = product.productStatus == ProductStatus.sold;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.colorBackground,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  image: product.coverImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(product.coverImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: product.coverImageUrl == null
                    ? const Icon(
                        Icons.image,
                        color: AppColors.colorGrey,
                        size: 32,
                      )
                    : null,
              ),

              const SizedBox(width: AppSpacing.m),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatusBadge(product.productStatus),
                        const SizedBox(width: AppSpacing.xs),
                        ConditionBadge(conditionLevel: product.conditionLevel),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      product.title,
                      style: TextStyles.dark14Semibold,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      FormatterUtil.formatPrice(product.price),
                      style: TextStyles.dark14Semibold,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.m),

          if (isActive)
            Row(
              children: [
                _buildStatItem(Icons.favorite_border, 'Favorit ${product.favoriteCount}'),
                const SizedBox(width: AppSpacing.l),
                _buildStatItem(Icons.visibility_outlined, 'Dilihat ${product.viewsCount}'),
              ],
            ),

          if (isActive)
            const SizedBox(height: AppSpacing.m),

          if (isOrdered || isSold)
            _buildOrderedSoldButtons()
          else if (isRejected)
            _buildRejectedButtons()
          else if (isArchived)
            _buildArchivedButtons()
          else
            _buildDefaultButtons(isPending: isPending, isActive: isActive, isArchived: isArchived),
        ],
      ),
    );
  }

  Widget _buildOrderedSoldButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.viewBookDetail(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorPrimary,
              side: const BorderSide(color: AppColors.colorPrimary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Lihat Detail', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorPrimary)),
          ),
        ),
      ],
    );
  }

  Widget _buildRejectedButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.showRejectionInfo(product),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorOrange,
              side: const BorderSide(color: AppColors.colorOrange),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Detail', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorOrange)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.editProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorPrimary,
              side: const BorderSide(color: AppColors.colorPrimary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Ubah', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorPrimary)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(),
      ],
    );
  }

  Widget _buildArchivedButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: ElevatedButton(
            onPressed: () => controller.activateProduct(product),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              foregroundColor: AppColors.colorWhite,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Aktifkan', style: TextStyles.white14SemiBold),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(),
      ],
    );
  }

  Widget _buildDefaultButtons({required bool isPending, required bool isActive, required bool isArchived}) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        if (!isArchived) ...[
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: OutlinedButton(
              onPressed: () => controller.archiveProduct(product.id),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.colorGrey,
                side: const BorderSide(color: AppColors.colorLightGrey),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: Text('Arsipkan', style: TextStyles.grey14Regular),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: isPending
                ? () => controller.editProduct(product.id)
                : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: isPending ? AppColors.colorPrimary : AppColors.colorGrey,
              side: BorderSide(
                color: isPending ? AppColors.colorPrimary : AppColors.colorLightGrey,
              ),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text(
              'Ubah',
              style: isPending
                  ? TextStyles.grey14Regular.copyWith(color: AppColors.colorPrimary)
                  : TextStyles.grey14Regular.copyWith(color: AppColors.colorLightGrey),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(),
      ],
    );
  }

  Widget _buildMoreButton() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'view') {
          controller.viewBookDetail(product.id);
        }
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      color: AppColors.colorWhite,
      surfaceTintColor: AppColors.colorWhite,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              const Icon(Icons.visibility_outlined, color: AppColors.colorPrimary, size: 20),
              const SizedBox(width: AppSpacing.s),
              Text('Lihat Buku', style: TextStyles.dark14Regular),
            ],
          ),
        ),
      ],
      child: OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.colorGrey,
          side: const BorderSide(color: AppColors.colorLightGrey),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s, horizontal: AppSpacing.m),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          minimumSize: const Size(0, 0),
        ),
        child: const Icon(Icons.more_horiz, size: 20, color: AppColors.colorGrey),
      ),
    );
  }

  Widget _buildStatusBadge(ProductStatus status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case ProductStatus.active:
        bgColor = AppColors.colorGreen.withOpacity(0.15);
        textColor = AppColors.colorGreen;
        label = 'Aktif';
        break;
      case ProductStatus.underReview:
        bgColor = AppColors.colorAmber.withOpacity(0.15);
        textColor = AppColors.colorAmber;
        label = 'Sedang Diperiksa';
        break;
      case ProductStatus.archived:
        bgColor = AppColors.colorGrey.withOpacity(0.15);
        textColor = AppColors.colorGrey;
        label = 'Diarsipkan';
        break;
      case ProductStatus.rejected:
        bgColor = AppColors.colorRed.withOpacity(0.15);
        textColor = AppColors.colorRed;
        label = 'Ditolak';
        break;
      case ProductStatus.ordered:
        bgColor = AppColors.colorOrange.withOpacity(0.15);
        textColor = AppColors.colorOrange;
        label = 'Dipesan';
        break;
      case ProductStatus.sold:
        bgColor = AppColors.colorPurple.withOpacity(0.15);
        textColor = AppColors.colorPurple;
        label = 'Terjual';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.w600,
          fontFamily: 'Plus Jakarta Sans',
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.colorGrey,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: TextStyles.grey12Regular,
        ),
      ],
    );
  }
}
