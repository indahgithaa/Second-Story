import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/components/input/custom_search_bar.dart';
import 'package:second_story/controllers/buyer/search/search_controller.dart' as custom;
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchController = Get.put(custom.SearchController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(),
              Expanded(
                child: Obx(() => _buildSearchHistory()),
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
              onChanged: searchController.onSearchQueryChanged,
              onSubmitted: searchController.performSearch,
              enabled: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHistory() {
    if (searchController.searchHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80,
              color: AppColors.colorGrey.withOpacity(0.3),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Cari buku favorit kamu',
              style: TextStyles.grey16Medium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Ketik judul atau nama penulis',
              style: TextStyles.grey14Regular,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pencarian Terakhir',
              style: TextStyles.dark16Semibold,
            ),
            if (searchController.searchHistory.isNotEmpty)
              InkWell(
                onTap: () {
                  Get.dialog(
                    AlertDialog(
                      title: const Text('Hapus Riwayat'),
                      content: const Text(
                        'Apakah Anda yakin ingin menghapus semua riwayat pencarian?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            searchController.clearSearchHistory();
                            Get.back();
                          },
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: AppColors.colorRed),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.colorGrey,
                  size: 24,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: searchController.searchHistory
              .map((query) => _buildHistoryChip(query))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildHistoryChip(String query) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorLightGrey,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => searchController.onHistoryItemTapped(query),
            child: Text(
              query,
              style: TextStyles.grey14Regular,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          InkWell(
            onTap: () => searchController.removeFromSearchHistory(query),
            child: const Icon(
              Icons.close,
              color: AppColors.colorGrey,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
