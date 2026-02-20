import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/badge/condition_badge.dart';
import '../../controllers/admin/admin_book_detail_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';
import '../../utils/image_util.dart';

class AdminBookDetailScreen extends StatelessWidget {
  final String bookId;

  const AdminBookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminBookDetailController(bookId: bookId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    controller.errorMessage.value,
                    style: TextStyles.dark16Regular,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  ElevatedButton(
                    onPressed: controller.loadBookDetail,
                    child: const Text('Muat Ulang'),
                  ),
                ],
              ),
            );
          }

          final book = controller.book.value;
          if (book == null) {
            return const Center(child: Text('Buku tidak ditemukan'));
          }

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildImageCarousel(controller, book),
                        _buildApprovalStatus(book),
                        _buildPriceTitleCondition(book),
                        _buildSectionDivider(),
                        _buildSellerInfo(book),
                        _buildSectionDivider(),
                        _buildSpecifications(book),
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          _buildNotes(book),
                        ],
                        if (book.rejectionReason != null && book.rejectionReason!.isNotEmpty) ...[
                          _buildSectionDivider(),
                          _buildRejectionReason(book),
                        ],
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ],
              ),
              if (book.approvalStatus.isPending)
                _buildBottomApprovalBar(controller, book),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAppBar() {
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
      title: Text(
        'Detail Buku',
        style: TextStyles.dark18Semibold,
      ),
      actions: const [
        SizedBox(width: AppSpacing.m),
      ],
    );
  }

  Widget _buildSectionDivider() {
    return Container(
      height: 8,
      color: AppColors.colorBackground,
    );
  }

  Widget _buildImageCarousel(AdminBookDetailController controller, book) {
    final images = book.images ?? [];
    final displayImages = images.isNotEmpty
        ? images
        : [
            {
              'url': book.coverImageUrl ??
                  'https://via.placeholder.com/600x800/E0E0E0/808080?text=No+Image'
            }
          ];

    return Container(
      height: 400,
      color: AppColors.colorWhite,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: displayImages.length,
            onPageChanged: controller.onImageChanged,
            itemBuilder: (context, index) {
              final imageUrl = displayImages[index] is Map
                  ? displayImages[index]['url']
                  : displayImages[index].imageUrl;

              return ImageUtil.buildNetworkImage(
                imageUrl,
                fit: BoxFit.contain,
                errorWidget: Container(
                  color: AppColors.colorLightGrey,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 64, color: AppColors.colorGrey),
                  ),
                ),
              );
            },
          ),
          if (displayImages.length > 1)
            Positioned(
              bottom: AppSpacing.m,
              left: 0,
              right: 0,
              child: Center(
                child: Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.colorBlack54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${controller.currentImageIndex.value + 1}/${displayImages.length}',
                        style: TextStyles.white14Bold,
                      ),
                    )),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildApprovalStatus(book) {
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
      padding: const EdgeInsets.all(AppSpacing.m),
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

  Widget _buildPriceTitleCondition(book) {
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
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.title,
            style: TextStyles.dark18Semibold,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'oleh ${book.author}',
            style: TextStyles.grey14Regular,
          ),
          const SizedBox(height: AppSpacing.m),
          ConditionBadge(conditionLevel: book.conditionLevel),
        ],
      ),
    );
  }

  Widget _buildSellerInfo(book) {
    final seller = book.sellerInfo;
    if (seller == null) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Penjual',
            style: TextStyles.dark16Semibold,
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.colorPrimary,
                radius: 24,
                child: Text(
                  seller.fullname[0].toUpperCase(),
                  style: TextStyles.white16Bold,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          seller.fullname,
                          style: TextStyles.dark14Bold,
                        ),
                        if (seller.isVerified) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 16,
                            color: seller.isTrustedSeller
                                ? AppColors.colorOrange
                                : AppColors.colorBlue,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (seller.location != null)
                      Text(
                        seller.location!,
                        style: TextStyles.grey12Regular,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '${seller.totalTransactions} transaksi • ${seller.trustScore.toStringAsFixed(1)} trust score',
                      style: TextStyles.grey12Regular,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecifications(book) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spesifikasi',
            style: TextStyles.dark16Semibold,
          ),
          const SizedBox(height: AppSpacing.m),
          _buildSpecRow('Kondisi', book.conditionLabel),
          if (book.genre != null) _buildSpecRow('Genre', book.genre!),
          _buildSpecRow('Status', book.status),
          const SizedBox(height: AppSpacing.m),
          Text(
            'Deskripsi',
            style: TextStyles.dark14Bold,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            book.description ?? 'Tidak ada deskripsi',
            style: TextStyles.dark14Regular,
          ),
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
              style: TextStyles.grey14Regular,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.dark14Regular,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotes(book) {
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

  Widget _buildRejectionReason(book) {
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

  Widget _buildBottomApprovalBar(AdminBookDetailController controller, book) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.colorWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.colorBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRejectDialog(Get.context!, controller, book.id),
                  icon: const Icon(Icons.close, size: 20),
                  label: const Text('Tolak Buku'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.colorRed,
                    side: const BorderSide(color: AppColors.colorRed, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => controller.approveBook(),
                  icon: const Icon(Icons.check, size: 20),
                  label: const Text('Setujui Buku'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.colorGreen,
                    foregroundColor: AppColors.colorWhite,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, AdminBookDetailController controller, String bookId) {
    final reasonController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Tolak Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Berikan alasan penolakan untuk penjual:'),
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: reasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Contoh: Gambar buku tidak jelas, deskripsi kurang lengkap, dll.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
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
                Get.snackbar(
                  'Error',
                  'Alasan penolakan harus diisi',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.colorRed,
                  colorText: AppColors.colorWhite,
                );
                return;
              }
              controller.rejectBook(reasonController.text.trim());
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
