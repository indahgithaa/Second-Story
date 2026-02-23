import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/search/search_controller.dart' as custom;
import 'package:second_story/styles/app_colors.dart';
import 'widgets/search_result_search_bar.dart';
import 'widgets/search_result_content.dart';
import 'widgets/search_result_bottom_sheets.dart';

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
              SearchResultSearchBar(
                searchController: searchController,
                onSortTap: () => showSearchResultSortBottomSheet(context),
                onFilterTap: () => showSearchResultFilterBottomSheet(context, searchController),
              ),
              Expanded(
                child: SearchResultContent(searchController: searchController),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
