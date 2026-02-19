import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/admin/book_management_controller.dart';
import '../../services/book/model/book_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class AdminBooksScreen extends StatelessWidget {
  const AdminBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookManagementController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(controller),
              _buildFilterChips(controller),
              Expanded(
                child: _buildBooksList(controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BookManagementController controller) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Buku',
                      style: TextStyles.white24Bold,
                    ),
                    const SizedBox(height: 4),
                    Obx(() => Text(
                          '${controller.books.length} Buku',
                          style: TextStyles.white14Regular.copyWith(
                            color: AppColors.colorWhite.withOpacity(0.9),
                          ),
                        )),
                  ],
                ),
                IconButton(
                  onPressed: controller.refresh,
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.colorWhite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(BookManagementController controller) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Obx(() => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  isSelected: controller.selectedFilter.value == BookFilterStatus.all,
                  onTap: () => controller.setFilter(BookFilterStatus.all),
                ),
                const SizedBox(width: AppSpacing.s),
                _FilterChip(
                  label: 'Pending',
                  isSelected: controller.selectedFilter.value == BookFilterStatus.pending,
                  count: controller.pendingCount,
                  onTap: () => controller.setFilter(BookFilterStatus.pending),
                ),
                const SizedBox(width: AppSpacing.s),
                _FilterChip(
                  label: 'Approved',
                  isSelected: controller.selectedFilter.value == BookFilterStatus.approved,
                  count: controller.approvedCount,
                  onTap: () => controller.setFilter(BookFilterStatus.approved),
                ),
                const SizedBox(width: AppSpacing.s),
                _FilterChip(
                  label: 'Rejected',
                  isSelected: controller.selectedFilter.value == BookFilterStatus.rejected,
                  count: controller.rejectedCount,
                  onTap: () => controller.setFilter(BookFilterStatus.rejected),
                ),
              ],
            ),
          )),
    );
  }

  Widget _buildBooksList(BookManagementController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredBooks.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.book_outlined,
                size: 64,
                color: AppColors.colorGrey.withOpacity(0.5),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Tidak ada buku',
                style: TextStyles.grey14Regular,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.m),
          itemCount: controller.filteredBooks.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
          itemBuilder: (context, index) {
            final book = controller.filteredBooks[index];
            return _BookCard(
              book: book,
              controller: controller,
            );
          },
        ),
      );
    });
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int? count;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.colorPrimary : AppColors.colorWhite,
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(
            color: isSelected ? AppColors.colorPrimary : AppColors.colorLightGrey,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyles.dark14Semibold.copyWith(
                color: isSelected ? AppColors.colorWhite : AppColors.colorDark,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.colorWhite.withOpacity(0.3)
                      : AppColors.colorPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.colorWhite : AppColors.colorPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final BookModel book;
  final BookManagementController controller;

  const _BookCard({
    required this.book,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.colorLightGrey,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: book.coverImageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          child: Image.network(
                            book.coverImageUrl!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(
                          Icons.book,
                          color: AppColors.colorGrey,
                          size: 40,
                        ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: TextStyles.dark14Bold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: TextStyles.grey12Regular,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStatusBadge(book.approvalStatus.value),
                          const SizedBox(width: AppSpacing.s),
                          Expanded(
                            child: Text(
                              'Rp ${book.price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                              style: TextStyles.dark14Semibold.copyWith(
                                color: AppColors.colorPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (book.approvalStatus.isPending)
            Container(
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.large),
                  bottomRight: Radius.circular(AppRadius.large),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(context, book.id),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Tolak'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorRed,
                        side: const BorderSide(color: AppColors.colorRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.approveBook(book.id),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Setujui'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorGreen,
                        foregroundColor: AppColors.colorWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    IconData icon;

    switch (status.toLowerCase()) {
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
        label = 'Pending';
        icon = Icons.schedule;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String bookId) {
    final reasonController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Tolak Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Berikan alasan penolakan:'),
            const SizedBox(height: AppSpacing.s),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Alasan penolakan...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                Get.snackbar('Error', 'Alasan penolakan harus diisi');
                return;
              }
              controller.rejectBook(bookId, reasonController.text.trim());
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorRed,
              foregroundColor: AppColors.colorWhite,
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }
}

enum BookFilterStatus {
  all,
  pending,
  approved,
  rejected,
}
