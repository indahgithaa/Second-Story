import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/book/model/book_model.dart';
import '../../services/home/home_repository.dart';

class SearchController extends GetxController {
  final HomeRepository homeRepository = locator();

  final TextEditingController searchTextController = TextEditingController();

  RxList<String> searchHistory = <String>[].obs;
  RxList<BookModel> searchResults = <BookModel>[].obs;

  RxBool isSearching = false.obs;
  RxBool isLoadingResults = false.obs;
  RxString searchQuery = ''.obs;

  static const int _maxHistoryItems = 5;

  @override
  void onInit() {
    loadSearchHistory();
    super.onInit();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  Future<void> loadSearchHistory() async {

    searchHistory.assignAll([
      'Bumi Manusia',
      'Laskar Pelangi',
      'Dilan',
      'I want to die but I want to eat teokbokki',
      'Hujan',
    ]);
  }

  void saveSearchHistory() {
  }

  void addToSearchHistory(String query) {
    if (query.trim().isEmpty) return;

    searchHistory.remove(query);

    searchHistory.insert(0, query);

    if (searchHistory.length > _maxHistoryItems) {
      searchHistory.removeRange(_maxHistoryItems, searchHistory.length);
    }

    saveSearchHistory();
  }

  void removeFromSearchHistory(String query) {
    searchHistory.remove(query);
    saveSearchHistory();
  }

  void clearSearchHistory() {
    searchHistory.clear();
    saveSearchHistory();
  }

  void onSearchQueryChanged(String query) {
    searchQuery.value = query;
  }

  void performSearch(String query) {
    if (query.trim().isEmpty) return;

    searchQuery.value = query;
    addToSearchHistory(query);

    Get.toNamed(AppRoutes.searchResult, arguments: {'query': query});
  }

  Future<void> loadSearchResults(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    print('🔍 SearchController: Searching for "$query"');
    isLoadingResults.value = true;

    try {
      final result = await homeRepository.getBooks();
      result.fold(
        (failure) {
          print('❌ SearchController: Error loading search results: ${failure.message}');
          searchResults.clear();
          isLoadingResults.value = false;
        },
        (books) {
          print('📚 SearchController: Got ${books.length} books, filtering...');
          final filteredBooks = books.where((book) {
            final titleMatch = book.title.toLowerCase().contains(query.toLowerCase());
            final authorMatch = book.author.toLowerCase().contains(query.toLowerCase());
            return titleMatch || authorMatch;
          }).toList();

          print('✅ SearchController: Found ${filteredBooks.length} matching books');
          searchResults.assignAll(filteredBooks);
          isLoadingResults.value = false;
        },
      );
    } catch (e) {
      print('❌ SearchController: Exception: $e');
      searchResults.clear();
      isLoadingResults.value = false;
    }
  }

  void onBookTapped(BookModel book) {
    print('Book tapped: ${book.title}');
  }

  void onHistoryItemTapped(String query) {
    searchTextController.text = query;
    performSearch(query);
  }
}
