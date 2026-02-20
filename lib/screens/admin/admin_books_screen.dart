import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/admin/book_management_controller.dart';
import '../../services/book/model/book_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import 'admin_book_detail_screen.dart';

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
        body: AdminBooksScreenBody.buildBooksList(controller),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, BookManagementController controller) {
    showModalBottomSheet(
      context: context,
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
      child: _TabsWidget(controller: controller),
    );
  }
}

class _TabsWidget extends StatefulWidget {
  final BookManagementController controller;

  const _TabsWidget({required this.controller});

  @override
  State<_TabsWidget> createState() => _TabsWidgetState();
}

class _TabsWidgetState extends State<_TabsWidget> {
  BookFilterStatus _selectedTab = BookFilterStatus.pending;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.controller.selectedFilter.value;
  }

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'status': BookFilterStatus.all, 'label': 'Semua'},
      {'status': BookFilterStatus.pending, 'label': 'Pending'},
      {'status': BookFilterStatus.approved, 'label': 'Disetujui'},
      {'status': BookFilterStatus.rejected, 'label': 'Ditolak'},
    ];

    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      itemCount: filters.length,
      itemBuilder: (context, index) {
        final filter = filters[index];
        final status = filter['status'] as BookFilterStatus;
        final label = filter['label'] as String;
        final isSelected = _selectedTab == status;

        int count = 0;
        switch (status) {
          case BookFilterStatus.all:
            count = widget.controller.books.length;
            break;
          case BookFilterStatus.pending:
            count = widget.controller.pendingCount;
            break;
          case BookFilterStatus.approved:
            count = widget.controller.approvedCount;
            break;
          case BookFilterStatus.rejected:
            count = widget.controller.rejectedCount;
            break;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _selectedTab = status;
            });
            widget.controller.selectedFilter.value = status;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected
                      ? AppColors.colorPrimary
                      : AppColors.colorTransparent,
                  width: 2,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: isSelected
                        ? TextStyles.primary14Semibold
                        : TextStyles.grey14Regular,
                  ),
                  TextSpan(
                    text: ' ($count)',
                    style: isSelected
                        ? TextStyles.primary14Semibold
                        : TextStyles.grey14Regular,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AdminBooksScreenBody {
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
                  return _BookCard(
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

class _BookCard extends StatelessWidget {
  final BookModel book;
  final BookManagementController controller;

  const _BookCard({
    required this.book,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final result = await Get.to(() => AdminBookDetailScreen(bookId: book.id));
        if (result == true) {
          controller.loadBooks();
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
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
        child: Padding(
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
              const SizedBox(width: AppSpacing.m),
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
                    _buildStatusBadge(book.approvalStatus.value),
                    const SizedBox(height: 8),
                    Text(
                      'Rp ${book.price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                      style: TextStyles.dark14Semibold.copyWith(
                        color: AppColors.colorPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
}

enum BookFilterStatus {
  all,
  pending,
  approved,
  rejected,
}
