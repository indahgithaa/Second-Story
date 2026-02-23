import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/books/book_management_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'admin_books_card.dart';

class AdminBooksBody {
  static Widget buildBooksList(BookManagementController controller) {
    return Obx(() {
      final ctrl = controller;

      if (ctrl.isInitialLoad.value) {
        return Container(
          color: AppColors.colorBackground,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (ctrl.errorMessage.value.isNotEmpty && ctrl.books.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => ctrl.loadBooks(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              height: Get.height * 0.6,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.colorGrey,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    ctrl.errorMessage.value,
                    style: TextStyles.dark16Regular,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  ElevatedButton(
                    onPressed: () => controller.loadBooks(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.l,
                        vertical: AppSpacing.m,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text('Coba Lagi', style: TextStyles.white14SemiBold),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      if (ctrl.filteredBooks.isEmpty) {
        return RefreshIndicator(
          onRefresh: ctrl.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              height: Get.height * 0.6,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.book_outlined,
                    size: 64,
                    color: AppColors.colorGrey,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'Belum ada buku',
                    style: TextStyles.dark18Semibold,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    controller.searchQuery.value.isNotEmpty
                        ? 'Tidak ada hasil untuk "${controller.searchQuery.value}"'
                        : 'Buku yang diupload seller akan muncul di sini',
                    style: TextStyles.grey14Regular,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Stack(
        children: [
          RefreshIndicator(
            onRefresh: ctrl.refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.m),
              itemCount: ctrl.filteredBooks.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.m),
              itemBuilder: (context, index) {
                final book = ctrl.filteredBooks[index];
                return AdminBooksCard(
                  book: book,
                  controller: ctrl,
                );
              },
            ),
          ),
          if (ctrl.isLoading.value && !ctrl.isInitialLoad.value)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.colorWhite,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.colorBlack.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
