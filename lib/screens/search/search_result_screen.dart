import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/card/custom_book_card.dart';
import '../../components/input/custom_search_bar.dart';
import '../../controllers/search/search_controller.dart' as custom;
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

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
        statusBarColor: Colors.transparent,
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
            color: Colors.black.withOpacity(0.05),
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
               _showSortBottomSheet(); //tapi belum diimplementasi sortingnya
            },
            child: const Icon(
              Icons.swap_vert,
              color: AppColors.colorPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          InkWell(
            onTap: () {},
            child: const Icon(
              Icons.filter_list,
              color: AppColors.colorPrimary,
              size: 28,
            ),
          ),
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
      return Center(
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
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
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
}
