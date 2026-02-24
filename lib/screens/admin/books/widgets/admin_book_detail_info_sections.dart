import 'package:flutter/material.dart';
import 'package:second_story/components/badge/condition_badge.dart';
import 'package:second_story/components/card/seller_info_card.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class AdminBookDetailApprovalStatus extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailApprovalStatus({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (book.approvalStatus.value.toLowerCase()) {
      case 'approved':
        color = AppColors.colorGreen;
        label = 'Disetujui';
        icon = Icons.check_circle;
        break;
      case 'rejected':
        color = AppColors.colorRed;
        label = 'Ditolak';
        icon = Icons.cancel;
        break;
      case 'pending':
      default:
        color = AppColors.colorOrange;
        label = 'Menunggu Persetujuan';
        icon = Icons.schedule;
        break;
    }

    return Container(
      color: color.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.m,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.s),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBookDetailPriceTitleCondition extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailPriceTitleCondition({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            FormatterUtil.formatPrice(book.price),
            style: const TextStyle(
              fontSize: FontSize.s18,
              color: AppColors.colorPrimary,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              ConditionBadge(
                conditionLevel: book.conditionLevel,
                label: book.conditionLabel,
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  book.title,
                  style: TextStyles.dark16Semibold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (book.sellerInfo != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              book.sellerInfo!.fullname,
              style: TextStyles.grey12Regular,
            ),
          ],
        ],
      ),
    );
  }
}

class AdminBookDetailSellerInfo extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailSellerInfo({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final seller = book.sellerInfo;
    if (seller == null) return const SizedBox();

    return Column(
      children: [
        Container(
          color: AppColors.colorWhite,
          width: double.infinity,
          padding: const EdgeInsets.only(
            top: AppSpacing.m,
            left: AppSpacing.m,
            right: AppSpacing.m,
          ),
          child: Text('Informasi Penjual', style: TextStyles.dark14Medium),
        ),
        SellerInfoCard(
          seller: seller,
          showVisitButton: false,
        ),
      ],
    );
  }
}

class AdminBookDetailSpecifications extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailSpecifications({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spesifikasi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          _buildSpecRow('Penulis', book.author),
          if (book.genre != null && book.genre!.isNotEmpty && book.genre != 'Buku')
            _buildSpecRow('Genre', book.genre!),
          if (book.bookType != null && book.bookType!.isNotEmpty && book.bookType != 'Buku')
            _buildSpecRow('Kategori', book.bookType!),
          if (book.pages != null && book.pages! > 0)
            _buildSpecRow('Jumlah Halaman', '${book.pages!} hal'),
          _buildSpecRow('Status', book.status),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyles.grey12Regular,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.dark12Medium,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBookDetailDescription extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailDescription({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final description = book.description ?? book.notes;
    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            description,
            style: TextStyles.dark12Regular.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}

class AdminBookDetailNotes extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailNotes({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Tambahan',
            style: TextStyles.dark16Semibold,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.notes!,
            style: TextStyles.dark14Regular,
          ),
        ],
      ),
    );
  }
}

class AdminBookDetailRejectionReason extends StatelessWidget {
  final BookModel book;

  const AdminBookDetailRejectionReason({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorRed.withOpacity(0.05),
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.colorRed, size: 20),
              const SizedBox(width: AppSpacing.s),
              Text(
                'Alasan Penolakan',
                style: TextStyles.dark16Semibold.copyWith(color: AppColors.colorRed),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.rejectionReason!,
            style: TextStyles.dark14Regular,
          ),
        ],
      ),
    );
  }
}
