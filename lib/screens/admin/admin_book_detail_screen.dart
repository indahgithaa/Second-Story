import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/badge/condition_badge.dart';
import '../../components/card/seller_info_card.dart';
import '../../components/dialog/confirmation_dialog.dart';
import '../../components/modal/text_input_modal.dart';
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
                        const SizedBox(height: AppSpacing.s),
                        _buildSellerInfo(book),
                        const SizedBox(height: AppSpacing.s),
                        _buildSpecifications(book),
                        if ((book.description ?? book.notes) != null && (book.description ?? book.notes)!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          _buildDescription(book),
                        ],
                        if (book.notes != null && book.notes!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          _buildNotes(book),
                        ],
                        if (book.rejectionReason != null && book.rejectionReason!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s),
                          _buildRejectionReason(book),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
              if (book.approvalStatus.isPending)
                _buildBottomApprovalBar(controller, book)
              else if (book.approvalStatus.isApproved)
                _buildBottomCancelApprovalBar(controller, book)
              else if (book.approvalStatus.isRejected)
                _buildBottomCancelRejectionBar(controller, book),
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

  Widget _buildSellerInfo(book) {
    final seller = book.sellerInfo;
    if (seller == null) return const SizedBox();

    return SellerInfoCard(
      seller: seller,
      showVisitButton: false,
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
            style: TextStyles.dark14Medium,
          ),
          const SizedBox(height: AppSpacing.s),
          _buildSpecRow('Penulis', book.author),
          if (book.genre != null) _buildSpecRow('Genre', book.genre!),
          if (book.bookType != null) _buildSpecRow('Kategori', book.bookType!),
          if (book.weight != null && book.weight! > 0) 
            _buildSpecRow('Berat', '${book.weight!.toInt()} gram'),
          _buildSpecRow('Status', book.status),
        ],
      ),
    );
  }

  Widget _buildDescription(book) {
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
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => showTextInputModal(
                  title: 'Tolak Buku',
                  hint: 'Contoh: Gambar buku tidak jelas, deskripsi kurang lengkap, dll.',
                  confirmText: 'Tolak',
                  confirmColor: AppColors.colorRed,
                  required: true,
                  onConfirm: (reason) => controller.rejectBook(reason),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorRed,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: Text(
                  'Tolak Buku',
                  style: TextStyles.white14Bold,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: ElevatedButton(
                onPressed: () => showConfirmationDialog(
                  title: 'Setujui Buku',
                  message: 'Apakah Anda yakin ingin menyetujui buku ini?',
                  confirmText: 'Setujui',
                  confirmColor: AppColors.colorGreen,
                  onConfirm: (_) => controller.approveBook(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: Text(
                  'Setujui Buku',
                  style: TextStyles.white14Bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCancelApprovalBar(AdminBookDetailController controller, book) {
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
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => showConfirmationDialog(
            title: 'Batalkan Persetujuan',
            message: 'Apakah Anda yakin ingin membatalkan persetujuan buku ini?',
            confirmText: 'Hapus',
            confirmColor: AppColors.colorPrimary,
            onConfirm: (_) => controller.cancelApproval(),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
          child: Text(
            'Batalkan Persetujuan',
            style: TextStyles.white14Bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCancelRejectionBar(AdminBookDetailController controller, book) {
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
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => showConfirmationDialog(
            title: 'Batalkan Penolakan',
            message: 'Apakah Anda yakin ingin membatalkan penolakan buku ini? Buku akan kembali ke status Menunggu Persetujuan.',
            confirmText: 'Batalkan Penolakan',
            confirmColor: AppColors.colorOrange,
            onConfirm: (_) => controller.cancelRejection(),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorOrange,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
          ),
          child: Text(
            'Batalkan Penolakan',
            style: TextStyles.white14Bold,
          ),
        ),
      ),
    );
  }
}
