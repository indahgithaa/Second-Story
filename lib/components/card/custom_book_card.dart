import 'package:flutter/material.dart';

import '../../services/book/model/book_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/book_util.dart';
import '../../utils/formatter_util.dart';

class CustomBookCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onTap;

  const CustomBookCard({
    super.key,
    required this.book,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.large),
                ),
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColors.colorLightGrey,
                      child: book.coverImageUrl != null
                          ? Image.network(
                              book.coverImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholder();
                              },
                            )
                          : _buildPlaceholder(),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: BookUtil.getConditionColor(book.conditionLevel),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          book.conditionLabel,
                          style: TextStyles.white14Regular.copyWith(
                            fontSize: FontSize.s10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: TextStyles.dark16Semibold.copyWith(
                      fontSize: FontSize.s14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    FormatterUtil.formatPrice(book.price),
                    style: TextStyles.primary16Semibold.copyWith(
                      fontSize: FontSize.s16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (book.sellerInfo != null) ...[
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.colorPrimary,
                          child: Text(
                            book.sellerInfo!.fullname[0].toUpperCase(),
                            style: TextStyles.white14Regular.copyWith(
                              fontSize: FontSize.s10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.sellerInfo!.fullname,
                                style: TextStyles.dark16Regular.copyWith(
                                  fontSize: FontSize.s12,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  if (book.sellerInfo!.location != null)
                                    Flexible(
                                      child: Text(
                                        FormatterUtil.getCityName(book.sellerInfo!.location!),
                                        style: TextStyles.grey12Regular.copyWith(
                                          fontSize: FontSize.s10,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  if (book.sellerInfo!.location != null)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        '•',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.colorGrey,
                                        ),
                                      ),
                                    ),
                                  const Icon(
                                    Icons.star,
                                    size: 12,
                                    color: AppColors.colorStar,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    book.sellerInfo!.trustScore.toStringAsFixed(1),
                                    style: TextStyles.dark16Regular.copyWith(
                                      fontSize: FontSize.s10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Icon(
        Icons.book,
        size: 48,
        color: AppColors.colorGrey.withOpacity(0.3),
      ),
    );
  }
}
