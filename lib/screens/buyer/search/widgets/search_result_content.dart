import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/card/custom_book_card.dart';
import 'package:second_story/controllers/buyer/search/search_controller.dart' as custom;
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class SearchResultContent extends StatelessWidget {
  final custom.SearchController searchController;

  const SearchResultContent({
    super.key,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (searchController.isLoadingResults.value) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppColors.colorPrimary,
          ),
        );
      }

      if (searchController.searchResults.isEmpty) {
        return Column(
          children: [
            SearchResultFilterChips(searchController: searchController),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: AppColors.colorGrey.withOpacity(0.3),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      'Tidak ada hasil ditemukan',
                      style: TextStyles.grey16Medium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Coba kata kunci yang berbeda',
                      style: TextStyles.grey14Regular,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchResultFilterChips(searchController: searchController),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: Text(
              'Ditemukan ${searchController.searchResults.length} buku',
              style: TextStyles.dark14Medium,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.m,
                mainAxisSpacing: AppSpacing.m,
                childAspectRatio: 0.65,
              ),
              itemCount: searchController.searchResults.length,
              itemBuilder: (context, index) {
                final book = searchController.searchResults[index];
                return CustomBookCard(
                  book: book,
                  onTap: () => searchController.onBookTapped(book),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class SearchResultFilterChips extends StatelessWidget {
  final custom.SearchController searchController;

  const SearchResultFilterChips({
    super.key,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = searchController;
      final chips = <Widget>[];

      if (controller.filterTrustedSeller.value) {
        chips.add(_buildFilterChip('Trusted Seller', () {
          controller.filterTrustedSeller.value = false;
          controller.applyFilters();
        }));
      }
      if (controller.filterCondition.value.isNotEmpty) {
        chips.add(_buildFilterChip(
          controller.getConditionLabel(controller.filterCondition.value),
          () {
            controller.filterCondition.value = '';
            controller.applyFilters();
          },
        ));
      }
      if (controller.filterCategory.value.isNotEmpty) {
        chips.add(_buildFilterChip(controller.filterCategory.value, () {
          controller.filterCategory.value = '';
          controller.applyFilters();
        }));
      }
      if (controller.filterGenre.value.isNotEmpty) {
        chips.add(_buildFilterChip(controller.filterGenre.value, () {
          controller.filterGenre.value = '';
          controller.applyFilters();
        }));
      }
      if (controller.filterPriceActive.value) {
        chips.add(_buildFilterChip(
          '${FormatterUtil.formatPrice(controller.filterMinPrice.value)} - ${FormatterUtil.formatPrice(controller.filterMaxPrice.value)}',
          () {
            controller.filterPriceActive.value = false;
            controller.filterMinPrice.value = custom.SearchController.defaultMinPrice;
            controller.filterMaxPrice.value = custom.SearchController.defaultMaxPrice;
            controller.applyFilters();
          },
        ));
      }

      if (chips.isEmpty) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
        child: Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.xs,
          children: [
            ...chips,
            GestureDetector(
              onTap: () {
                controller.resetFilters();
              },
              child: Chip(
                label: Text('Hapus Semua', style: TextStyles.dark12Regular.copyWith(color: AppColors.colorRed)),
                backgroundColor: AppColors.colorRed.withOpacity(0.1),
                side: BorderSide(color: AppColors.colorRed.withOpacity(0.3)),
                deleteIcon: const Icon(Icons.clear_all, size: 16, color: AppColors.colorRed),
                onDeleted: () => controller.resetFilters(),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterChip(String label, VoidCallback onRemove) {
    return Chip(
      label: Text(label, style: TextStyles.dark12Regular.copyWith(color: AppColors.colorPrimary)),
      backgroundColor: AppColors.colorPrimary.withOpacity(0.1),
      side: BorderSide(color: AppColors.colorPrimary.withOpacity(0.3)),
      deleteIcon: const Icon(Icons.close, size: 16, color: AppColors.colorPrimary),
      onDeleted: onRemove,
      visualDensity: VisualDensity.compact,
    );
  }
}
