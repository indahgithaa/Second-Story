import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/components/input/custom_search_bar.dart';
import 'package:second_story/controllers/buyer/book_detail/book_detail_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';

class BookDetailAppBar extends StatelessWidget {
  final BookDetailController controller;

  const BookDetailAppBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.colorWhite,
      elevation: 0,
      pinned: true,
      leadingWidth: 48,
      titleSpacing: 0,
      leading: InkWell(
        onTap: () => Get.back(),
        borderRadius: BorderRadius.circular(24),
        child: const Icon(Icons.arrow_back, color: AppColors.colorPrimary, size: 24),
      ),
      title: CustomSearchBar(
        hintText: 'Cari judul atau penulis...',
        onTap: () => Get.toNamed(AppRoutes.search),
        enabled: false,
      ),
      actions: [
        SizedBox(width: AppSpacing.m),
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(24),
          child: Icon(Icons.share, color: AppColors.colorPrimary, size: 24),
        ),
        const SizedBox(width: AppSpacing.m),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: AppColors.colorPrimary, size: 24),
          onSelected: (value) {
            if (value == 'report') {
              final book = controller.book.value;
              if (book != null) {
                final bookInfo = ReportBookInfo(
                  bookId: book.id,
                  title: book.title,
                  price: book.price,
                  coverImageUrl: book.coverImageUrl,
                  sellerName: book.sellerInfo?.fullname ?? 'Penjual',
                  sellerId: book.sellerId,
                );
                Get.toNamed(AppRoutes.reportBook, arguments: bookInfo);
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem<String>(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, size: 20, color: AppColors.colorRed),
                  SizedBox(width: 8),
                  Text('Laporkan'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: AppSpacing.s),
      ],
    );
  }
}
