import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/search/search_controller.dart' as custom;
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

void showSearchResultSortBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.colorWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.large),
      ),
    ),
    builder: (context) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.colorGrey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Urutkan',
              style: TextStyles.dark16Semibold,
            ),
            const SizedBox(height: AppSpacing.m),
            _buildSortOption('Terbaru', Icons.access_time),
            _buildSortOption('Harga Terendah', Icons.arrow_downward),
            _buildSortOption('Harga Tertinggi', Icons.arrow_upward),
            _buildSortOption('Paling Populer', Icons.trending_up),
            const SizedBox(height: AppSpacing.m),
          ],
        ),
      );
    },
  );
}

Widget _buildSortOption(String label, IconData icon) {
  return InkWell(
    onTap: () {
      Get.back();
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.colorPrimary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.m),
          Text(
            label,
            style: TextStyles.dark14Medium,
          ),
        ],
      ),
    ),
  );
}

void showSearchResultFilterBottomSheet(
  BuildContext context,
  custom.SearchController searchController,
) {
  final tempTrusted = searchController.filterTrustedSeller.value.obs;
  final tempCondition = searchController.filterCondition.value.obs;
  final tempCategory = searchController.filterCategory.value.obs;
  final tempGenre = searchController.filterGenre.value.obs;
  final tempMinPrice = searchController.filterMinPrice.value.obs;
  final tempMaxPrice = searchController.filterMaxPrice.value.obs;
  final tempPriceActive = searchController.filterPriceActive.value.obs;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.colorWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.large),
      ),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.colorGrey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filter', style: TextStyles.dark16Semibold),
                    GestureDetector(
                      onTap: () {
                        tempTrusted.value = false;
                        tempCondition.value = '';
                        tempCategory.value = '';
                        tempGenre.value = '';
                        tempMinPrice.value = custom.SearchController.defaultMinPrice;
                        tempMaxPrice.value = custom.SearchController.defaultMaxPrice;
                        tempPriceActive.value = false;
                      },
                      child: Text(
                        'Reset',
                        style: TextStyles.dark14Medium.copyWith(color: AppColors.colorRed),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _buildFilterSectionHeader('Status Penjual'),
                      Obx(() => SwitchListTile(
                            title: Text('Trusted Seller', style: TextStyles.dark14Medium),
                            subtitle: Text('Hanya tampilkan penjual terpercaya', style: TextStyles.grey12Regular),
                            value: tempTrusted.value,
                            onChanged: (val) => tempTrusted.value = val,
                            activeColor: AppColors.colorPrimary,
                            contentPadding: EdgeInsets.zero,
                          )),
                      const Divider(),

                      _buildFilterSectionHeader('Kondisi Buku'),
                      const SizedBox(height: AppSpacing.s),
                      Obx(() => Wrap(
                            spacing: AppSpacing.s,
                            runSpacing: AppSpacing.xs,
                            children: searchController.conditionOptions.map((cond) {
                              final isSelected = tempCondition.value == cond;
                              return ChoiceChip(
                                label: Text(searchController.getConditionLabel(cond)),
                                selected: isSelected,
                                onSelected: (selected) {
                                  tempCondition.value = selected ? cond : '';
                                },
                                selectedColor: AppColors.colorPrimary.withOpacity(0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorDark,
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 12,
                                ),
                                side: BorderSide(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorGrey.withOpacity(0.3),
                                ),
                              );
                            }).toList(),
                          )),
                      const SizedBox(height: AppSpacing.m),
                      const Divider(),

                      _buildFilterSectionHeader('Kategori'),
                      const SizedBox(height: AppSpacing.s),
                      Obx(() => Wrap(
                            spacing: AppSpacing.s,
                            runSpacing: AppSpacing.xs,
                            children: searchController.categoryOptions.map((cat) {
                              final isSelected = tempCategory.value == cat;
                              return ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                onSelected: (selected) {
                                  tempCategory.value = selected ? cat : '';
                                },
                                selectedColor: AppColors.colorPrimary.withOpacity(0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorDark,
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 12,
                                ),
                                side: BorderSide(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorGrey.withOpacity(0.3),
                                ),
                              );
                            }).toList(),
                          )),
                      const SizedBox(height: AppSpacing.m),
                      const Divider(),

                      _buildFilterSectionHeader('Genre'),
                      const SizedBox(height: AppSpacing.s),
                      Obx(() => Wrap(
                            spacing: AppSpacing.s,
                            runSpacing: AppSpacing.xs,
                            children: searchController.genreOptions.map((genre) {
                              final isSelected = tempGenre.value == genre;
                              return ChoiceChip(
                                label: Text(genre),
                                selected: isSelected,
                                onSelected: (selected) {
                                  tempGenre.value = selected ? genre : '';
                                },
                                selectedColor: AppColors.colorPrimary.withOpacity(0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorDark,
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 12,
                                ),
                                side: BorderSide(
                                  color: isSelected ? AppColors.colorPrimary : AppColors.colorGrey.withOpacity(0.3),
                                ),
                              );
                            }).toList(),
                          )),
                      const SizedBox(height: AppSpacing.m),
                      const Divider(),

                      _buildFilterSectionHeader('Rentang Harga'),
                      Obx(() => SwitchListTile(
                            title: Text('Aktifkan filter harga', style: TextStyles.dark14Medium),
                            value: tempPriceActive.value,
                            onChanged: (val) => tempPriceActive.value = val,
                            activeColor: AppColors.colorPrimary,
                            contentPadding: EdgeInsets.zero,
                          )),
                      Obx(() {
                        if (!tempPriceActive.value) return const SizedBox.shrink();
                        return Column(
                          children: [
                            RangeSlider(
                              values: RangeValues(tempMinPrice.value, tempMaxPrice.value),
                              min: custom.SearchController.defaultMinPrice,
                              max: custom.SearchController.defaultMaxPrice,
                              divisions: 100,
                              activeColor: AppColors.colorPrimary,
                              inactiveColor: AppColors.colorGrey.withOpacity(0.2),
                              labels: RangeLabels(
                                FormatterUtil.formatPrice(tempMinPrice.value),
                                FormatterUtil.formatPrice(tempMaxPrice.value),
                              ),
                              onChanged: (values) {
                                tempMinPrice.value = values.start;
                                tempMaxPrice.value = values.end;
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    FormatterUtil.formatPrice(tempMinPrice.value),
                                    style: TextStyles.dark12Medium,
                                  ),
                                  Text(
                                    FormatterUtil.formatPrice(tempMaxPrice.value),
                                    style: TextStyles.dark12Medium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: AppSpacing.l),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      searchController.filterTrustedSeller.value = tempTrusted.value;
                      searchController.filterCondition.value = tempCondition.value;
                      searchController.filterCategory.value = tempCategory.value;
                      searchController.filterGenre.value = tempGenre.value;
                      searchController.filterMinPrice.value = tempMinPrice.value;
                      searchController.filterMaxPrice.value = tempMaxPrice.value;
                      searchController.filterPriceActive.value = tempPriceActive.value;
                      searchController.applyFilters();
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: const Text(
                      'Terapkan Filter',
                      style: TextStyle(
                        color: AppColors.colorWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _buildFilterSectionHeader(String title) {
  return Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s),
    child: Text(title, style: TextStyles.dark14Semibold),
  );
}
