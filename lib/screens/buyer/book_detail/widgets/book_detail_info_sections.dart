import 'package:flutter/material.dart';
import 'package:second_story/components/badge/condition_badge.dart';
import 'package:second_story/components/card/seller_info_card.dart';
import 'package:second_story/controllers/buyer/book_detail/book_detail_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class BookDetailPriceSection extends StatelessWidget {
  final dynamic book;

  const BookDetailPriceSection({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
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
          )
        ],
      ),
    );
  }
}

class BookDetailSellerInfo extends StatelessWidget {
  final BookDetailController controller;
  final dynamic book;

  const BookDetailSellerInfo({
    super.key,
    required this.controller,
    required this.book,
  });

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
          onVisitTap: controller.navigateToSellerProfile,
          showVisitButton: true,
        ),
      ],
    );
  }
}

class BookDetailSpecifications extends StatelessWidget {
  final dynamic book;

  const BookDetailSpecifications({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spesifikasi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.m),
          _buildSpecRow('Penulis', book.author),
          if (book.bookType != null && book.bookType!.isNotEmpty && book.bookType != 'Buku')
            _buildSpecRow('Kategori', book.bookType!),
          if (book.genre != null && book.genre!.isNotEmpty && book.genre != 'Buku')
            _buildSpecRow('Genre', book.genre!),
          if (book.pages != null && book.pages! > 0)
            _buildSpecRow('Jumlah Halaman', '${book.pages!} halaman'),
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

class BookDetailDescription extends StatelessWidget {
  final dynamic book;

  const BookDetailDescription({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final description = book.description ?? book.notes;
    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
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

class BookDetailNotes extends StatelessWidget {
  final dynamic book;

  const BookDetailNotes({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi',
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.notes!,
            style: const TextStyle(
              fontSize: FontSize.s12,
              color: AppColors.colorDark,
              height: 1.5,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ],
      ),
    );
  }
}
