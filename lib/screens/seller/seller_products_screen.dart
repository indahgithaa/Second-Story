import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/seller/seller_product_controller.dart';
import '../../services/seller/model/seller_product_model.dart';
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
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          scrolledUnderElevation: 0,
          shadowColor: Colors.transparent,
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
                    'Produk Saya',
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
                            'Belum ada produk',
                            style: TextStyles.dark18Semibold,
                          ),
                          const SizedBox(height: AppSpacing.s),
                          Text(
                            'Produk yang kamu tambahkan akan muncul di sini',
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
              'status': ProductStatus.active,
              'label': 'Aktif',
              'count': ctrl.getStatusCount(ProductStatus.active)
            },
            {
              'status': ProductStatus.reserved,
              'label': 'Reserved',
              'count': ctrl.getStatusCount(ProductStatus.reserved)
            },
            {
              'status': ProductStatus.underReview,
              'label': 'Sedang Diperiksa',
              'count': ctrl.getStatusCount(ProductStatus.underReview)
            },
          ];

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            itemCount: filters.length,
            separatorBuilder: (context, index) => const SizedBox(width: 0),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final status = filter['status'] as ProductStatus;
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
                            : Colors.transparent,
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
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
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
              
              // Product details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
          
          // Stats row - only show for products not under review
          if (product.productStatus != ProductStatus.underReview)
            Row(
              children: [
                _buildStatItem(Icons.favorite_border, 'Favorit ${product.favoriteCount}'),
                const SizedBox(width: AppSpacing.l),
                _buildStatItem(Icons.visibility_outlined, 'Dilihat ${product.viewsCount}'),
              ],
            ),
          
          if (product.productStatus != ProductStatus.underReview)
            const SizedBox(height: AppSpacing.m),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showDeleteConfirmation(product, controller),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                  child: Text('Hapus', style: TextStyles.grey14Regular.copyWith(color: Colors.red)),
                ),
              ),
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
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => controller.editProduct(product.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.colorGrey,
                    side: const BorderSide(color: AppColors.colorLightGrey),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                  child: Text('Ubah', style: TextStyles.grey14Regular),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              IconButton(
                icon: const Icon(
                  Icons.more_horiz,
                  color: AppColors.colorGrey,
                ),
                onPressed: () => _showProductOptions(Get.context!, product, controller),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
                style: IconButton.styleFrom(
                  side: const BorderSide(color: AppColors.colorLightGrey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
              ),
            ],
          ),
        ],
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

  void _showProductOptions(BuildContext context, SellerProductModel product, SellerProductController controller) {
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
              leading: const Icon(Icons.share),
              title: const Text('Bagikan Produk'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Bagikan produk ${product.title}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_copy_outlined),
              title: const Text('Duplikat Produk'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Duplikat produk ${product.title}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Hapus Produk', style: TextStyle(color: Colors.red)),
              onTap: () {
                Get.back();
                _showDeleteConfirmation(product, controller);
              },
            ),
            const SizedBox(height: AppSpacing.s),
          ],
        ),
      ),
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
              leading: const Icon(Icons.filter_list),
              title: const Text('Filter Produk'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Filter produk');
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Urutkan'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Urutkan produk');
              },
            ),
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

  void _showDeleteConfirmation(SellerProductModel product, SellerProductController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Hapus Produk?',
                style: TextStyles.dark18Semibold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Produk yang dihapus tidak dapat dikembalikan',
                style: TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorGrey,
                        side: const BorderSide(color: AppColors.colorLightGrey),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Batal', style: TextStyles.grey14Regular),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.deleteProduct(product.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Hapus', style: TextStyles.white14SemiBold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(SellerProductController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
              '+ Tambah Produk',
              style: TextStyles.white14SemiBold,
            ),
          ),
        ),
      ),
    );
  }
}
