import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/books/book_management_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_books_body.dart';
import 'widgets/admin_books_filter_tabs.dart';

export 'widgets/admin_books_filter_tabs.dart' show BookFilterStatus;

class AdminBooksScreen extends StatelessWidget {
  const AdminBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookManagementController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          scrolledUnderElevation: 0,
          shadowColor: AppColors.colorTransparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.colorPrimary,
            ),
            onPressed: () => Get.back(),
          ),
          toolbarHeight: 56,
          title: Obx(() {
            if (controller.isSearchVisible.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.colorWhite,
                          borderRadius: BorderRadius.circular(AppRadius.large),
                          border: Border.all(
                            color: AppColors.colorPrimary,
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          autofocus: true,
                          onChanged: (value) => controller.searchBooks(value),
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: 'Cari buku...',
                            hintStyle: TextStyles.grey14Regular,
                            isDense: true,
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppColors.colorPrimary,
                              size: 20,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.m,
                            ),
                          ),
                          style: TextStyles.dark14Regular,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.colorPrimary,
                      ),
                      onPressed: () => controller.toggleSearchVisibility(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            } else {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kelola Buku',
                    style: TextStyles.dark18Semibold,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.colorPrimary,
                        ),
                        onPressed: () => controller.toggleSearchVisibility(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      IconButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.colorPrimary,
                        ),
                        onPressed: () {
                          _showOptionsMenu(context, controller);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              );
            }
          }),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(44),
            child: _buildFilterTabs(controller),
          ),
        ),
        body: AdminBooksBody.buildBooksList(controller),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, BookManagementController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.colorWhite,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.filter_list),
              title: const Text('Filter'),
              onTap: () {
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Urutkan'),
              onTap: () {
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Muat Ulang'),
              onTap: () {
                Get.back();
                controller.refresh();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(BookManagementController controller) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.colorLightGrey,
            width: 1,
          ),
        ),
      ),
      child: AdminBooksFilterTabs(controller: controller),
    );
  }
}
