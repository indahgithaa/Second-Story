import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/card/custom_book_card.dart';
import '../../components/input/custom_search_bar.dart';
import '../../controllers/search/search_controller.dart' as custom;
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({super.key});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final searchController = Get.find<custom.SearchController>();
  final Map<String, dynamic> arguments = Get.arguments ?? {};

  @override
  void initState() {
    super.initState();
    final String query = arguments['query'] ?? '';
    if (query.isNotEmpty) {
      searchController.searchTextController.text = query;
      searchController.loadSearchResults(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: Obx(() => _buildContent()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.colorPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: CustomSearchBar(
              hintText: 'Cari judul atau penulis...',
              controller: searchController.searchTextController,
              onChanged: (query) {
                searchController.onSearchQueryChanged(query);
                searchController.loadSearchResults(query);
              },
              onSubmitted: (query) {
                searchController.performSearch(query);
                searchController.loadSearchResults(query);
              },
              enabled: true,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          InkWell(
            onTap: () {
               _showSortBottomSheet();
            },
            child: const Icon(
              Icons.swap_vert,
              color: AppColors.colorPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Obx(() {
            final count = searchController.activeFilterCount;
            return InkWell(
              onTap: () => _showFilterBottomSheet(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.filter_list,
                    color: AppColors.colorPrimary,
                    size: 28,
                  ),
                  if (count > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.colorRed,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: AppColors.colorWhite,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildContent() {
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
          _buildActiveFilterChips(),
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
        _buildActiveFilterChips(),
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
  }

  Widget _buildActiveFilterChips() {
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

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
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

  void _showFilterBottomSheet() {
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
}
