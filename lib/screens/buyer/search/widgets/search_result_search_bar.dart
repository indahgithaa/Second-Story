import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/input/custom_search_bar.dart';
import 'package:second_story/controllers/buyer/search/search_controller.dart' as custom;
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';

class SearchResultSearchBar extends StatelessWidget {
  final custom.SearchController searchController;
  final VoidCallback onSortTap;
  final VoidCallback onFilterTap;

  const SearchResultSearchBar({
    super.key,
    required this.searchController,
    required this.onSortTap,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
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
            onTap: onSortTap,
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
              onTap: onFilterTap,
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
}
