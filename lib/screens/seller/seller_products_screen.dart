import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/seller/seller_product_controller.dart';
import '../../services/seller/model/seller_product_model.dart';
import '../../components/badge/condition_badge.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class SellerProductsScreen extends StatelessWidget {
  const SellerProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerProductController());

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
                        child: TextField(
                          autofocus: true,
                          onChanged: (value) => controller.searchProducts(value),
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: 'Cari produk...',
                            hintStyle: TextStyles.coolGrey14Regular,
                            isDense: true,
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppColors.colorPrimary,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: AppColors.colorWhite,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.m,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              borderSide: const BorderSide(color: AppColors.colorLightGrey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              borderSide: const BorderSide(color: AppColors.colorLightGrey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              borderSide: const BorderSide(color: AppColors.colorPrimary),
                            ),
                          ),
                          style: TextStyles.dark14Regular,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    IconButton(
                      icon: const Icon(
                        Icons.more_vert,
                        color: AppColors.colorPrimary,
                      ),
                      onPressed: () {
                        _showOptionsMenu(Get.context!, controller);
                      },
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
                    'Etalase Buku Saya',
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
                          _showOptionsMenu(Get.context!, controller);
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
        body: Column(
          children: [
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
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
                            controller.errorMessage.value,
                            style: TextStyles.dark16Regular,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          ElevatedButton(
                            onPressed: () => controller.loadProducts(),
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
                  );
                }

                if (controller.filteredProducts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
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
                            'Buku yang kamu tambahkan akan muncul di sini',
                            style: TextStyles.grey14Regular,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => controller.refreshProducts(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    itemCount: controller.filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = controller.filteredProducts[index];
                      return _buildProductCard(product, controller);
                    },
                  ),
                );
              }),
            ),
            _buildAddButton(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(SellerProductController controller) {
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
      child: GetBuilder<SellerProductController>(
        builder: (ctrl) {
          final filters = [
            {
              'status': null,
              'label': 'Semua',
              'count': ctrl.products.length,
            },
            {
              'status': ProductStatus.underReview,
              'label': 'Sedang Diperiksa',
              'count': ctrl.getStatusCount(ProductStatus.underReview),
            },
            {
              'status': ProductStatus.active,
              'label': 'Aktif',
              'count': ctrl.getStatusCount(ProductStatus.active),
            },
            {
              'status': ProductStatus.rejected,
              'label': 'Ditolak',
              'count': ctrl.getStatusCount(ProductStatus.rejected),
            },
            {
              'status': ProductStatus.archived,
              'label': 'Diarsipkan',
              'count': ctrl.getStatusCount(ProductStatus.archived),
            },
          ];

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            itemCount: filters.length,
            separatorBuilder: (context, index) => const SizedBox(width: 0),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final status = filter['status'] as ProductStatus?;
              final label = filter['label'] as String;
              final count = filter['count'] as int;
              final isSelected = ctrl.selectedStatus.value == status;

              return InkWell(
                onTap: () => ctrl.filterByStatus(status),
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
                              ? TextStyles.primary12Regular.copyWith(fontSize: 11)
                              : TextStyles.grey12Regular.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(SellerProductModel product, SellerProductController controller) {
    final bool isPending = product.productStatus == ProductStatus.underReview;
    final bool isActive = product.productStatus == ProductStatus.active;
    final bool isArchived = product.productStatus == ProductStatus.archived;
    final bool isRejected = product.productStatus == ProductStatus.rejected;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.colorBackground,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  image: product.coverImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(product.coverImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: product.coverImageUrl == null
                    ? const Icon(
                        Icons.image,
                        color: AppColors.colorGrey,
                        size: 32,
                      )
                    : null,
              ),

              const SizedBox(width: AppSpacing.m),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatusBadge(product.productStatus),
                        const SizedBox(width: AppSpacing.xs),
                        ConditionBadge(conditionLevel: product.conditionLevel),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      product.title,
                      style: TextStyles.dark14Semibold,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      FormatterUtil.formatPrice(product.price),
                      style: TextStyles.dark14Semibold,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.m),

          if (isActive)
            Row(
              children: [
                _buildStatItem(Icons.favorite_border, 'Favorit ${product.favoriteCount}'),
                const SizedBox(width: AppSpacing.l),
                _buildStatItem(Icons.visibility_outlined, 'Dilihat ${product.viewsCount}'),
              ],
            ),

          if (isActive)
            const SizedBox(height: AppSpacing.m),

          if (isRejected)
            _buildRejectedButtons(product, controller)
          else if (isArchived)
            _buildArchivedButtons(product, controller)
          else
            _buildDefaultButtons(product, controller, isPending: isPending, isActive: isActive, isArchived: isArchived),
        ],
      ),
    );
  }

  Widget _buildRejectedButtons(SellerProductModel product, SellerProductController controller) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.showRejectionInfo(product),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorOrange,
              side: const BorderSide(color: AppColors.colorOrange),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Detail', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorOrange)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.editProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorPrimary,
              side: const BorderSide(color: AppColors.colorPrimary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Ubah', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorPrimary)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(product, controller),
      ],
    );
  }

  Widget _buildArchivedButtons(SellerProductModel product, SellerProductController controller) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: ElevatedButton(
            onPressed: () => controller.activateProduct(product),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              foregroundColor: AppColors.colorWhite,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Aktifkan', style: TextStyles.white14SemiBold),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(product, controller),
      ],
    );
  }

  Widget _buildDefaultButtons(SellerProductModel product, SellerProductController controller, {required bool isPending, required bool isActive, required bool isArchived}) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.deleteProduct(product.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: AppColors.colorRed)),
          ),
        ),
        if (!isArchived) ...[
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: OutlinedButton(
              onPressed: () => controller.archiveProduct(product.id),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.colorGrey,
                side: const BorderSide(color: AppColors.colorLightGrey),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: Text('Arsipkan', style: TextStyles.grey14Regular),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: OutlinedButton(
            onPressed: isPending
                ? () => controller.editProduct(product.id)
                : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: isPending ? AppColors.colorPrimary : AppColors.colorGrey,
              side: BorderSide(
                color: isPending ? AppColors.colorPrimary : AppColors.colorLightGrey,
              ),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text(
              'Ubah',
              style: isPending
                  ? TextStyles.grey14Regular.copyWith(color: AppColors.colorPrimary)
                  : TextStyles.grey14Regular.copyWith(color: AppColors.colorLightGrey),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        _buildMoreButton(product, controller),
      ],
    );
  }

  Widget _buildMoreButton(SellerProductModel product, SellerProductController controller) {
    return OutlinedButton(
      onPressed: () {
        _showProductOptionsSheet(product, controller);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.colorGrey,
        side: const BorderSide(color: AppColors.colorLightGrey),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s, horizontal: AppSpacing.m),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        minimumSize: const Size(0, 0),
      ),
      child: const Icon(Icons.more_horiz, size: 20, color: AppColors.colorGrey),
    );
  }

  void _showProductOptionsSheet(SellerProductModel product, SellerProductController controller) {
    showModalBottomSheet(
      context: Get.context!,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.large)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.colorGrey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            ListTile(
              leading: const Icon(Icons.visibility_outlined, color: AppColors.colorPrimary),
              title: Text('Lihat Buku', style: TextStyles.dark14Regular),
              onTap: () {
                Get.back();
                controller.viewBookDetail(product.id);
              },
            ),
            const SizedBox(height: AppSpacing.s),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ProductStatus status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case ProductStatus.active:
        bgColor = AppColors.colorGreen.withOpacity(0.15);
        textColor = AppColors.colorGreen;
        label = 'Aktif';
        break;
      case ProductStatus.underReview:
        bgColor = AppColors.colorAmber.withOpacity(0.15);
        textColor = AppColors.colorAmber;
        label = 'Sedang Diperiksa';
        break;
      case ProductStatus.archived:
        bgColor = AppColors.colorGrey.withOpacity(0.15);
        textColor = AppColors.colorGrey;
        label = 'Diarsipkan';
        break;
      case ProductStatus.rejected:
        bgColor = AppColors.colorRed.withOpacity(0.15);
        textColor = AppColors.colorRed;
        label = 'Ditolak';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.w600,
          fontFamily: 'Plus Jakarta Sans',
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.colorGrey,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: TextStyles.grey12Regular,
        ),
      ],
    );
  }

  void _showOptionsMenu(BuildContext context, SellerProductController controller) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.large)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Muat Ulang'),
              onTap: () {
                Get.back();
                controller.refreshProducts();
              },
            ),
            const SizedBox(height: AppSpacing.s),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(SellerProductController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: ElevatedButton(
            onPressed: () => controller.addProduct(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text(
              '+ Tambah Buku',
              style: TextStyles.white14SemiBold,
            ),
          ),
        ),
      ),
    );
  }
}
