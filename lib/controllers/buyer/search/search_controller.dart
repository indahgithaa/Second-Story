import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/buyer/home/home_repository.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';

class SearchController extends GetxController {
  final HomeRepository homeRepository = locator();

  final TextEditingController searchTextController = TextEditingController();

  RxList<String> searchHistory = <String>[].obs;
  RxList<BookModel> searchResults = <BookModel>[].obs;
  RxList<BookModel> _unfilteredResults = <BookModel>[].obs;

  RxBool isSearching = false.obs;
  RxBool isLoadingResults = false.obs;
  RxString searchQuery = ''.obs;

  RxBool filterTrustedSeller = false.obs;
  RxString filterCondition = ''.obs;
  RxString filterCategory = ''.obs;
  RxString filterGenre = ''.obs;
  RxDouble filterMinPrice = 0.0.obs;
  RxDouble filterMaxPrice = 1000000.0.obs;
  RxBool filterPriceActive = false.obs;

  static const double defaultMinPrice = 0.0;
  static const double defaultMaxPrice = 1000000.0;

  final List<String> conditionOptions = ['A', 'B', 'C', 'D'];
  final List<String> categoryOptions = ['Fiksi', 'Non-Fiksi'];
  final List<String> genreOptions = [
    'Fiction',
    'Non-Fiction',
    'Fantasy',
    'Romance',
    'Thriller',
    'Science Fiction',
    'Mystery',
    'Biography',
    'History',
    'Self-Help',
    'Business',
    'Children',
    'Horror',
    'Poetry',
    'Young Adult',
  ];

  int get activeFilterCount {
    int count = 0;
    if (filterTrustedSeller.value) count++;
    if (filterCondition.value.isNotEmpty) count++;
    if (filterCategory.value.isNotEmpty) count++;
    if (filterGenre.value.isNotEmpty) count++;
    if (filterPriceActive.value) count++;
    return count;
  }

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
      _unfilteredResults.clear();
      return;
    }

    isLoadingResults.value = true;

    try {
      // Try to use cached books from HomeController first
      List<BookModel>? cachedBooks;
      try {
        final homeController = Get.find<HomeController>();
        if (homeController.bookList.isNotEmpty) {
          cachedBooks = homeController.bookList.toList();
        }
      } catch (_) {}

      if (cachedBooks != null && cachedBooks.isNotEmpty) {
        final filteredBooks = cachedBooks.where((book) {
          final titleMatch = book.title.toLowerCase().contains(query.toLowerCase());
          final authorMatch = book.author.toLowerCase().contains(query.toLowerCase());
          return titleMatch || authorMatch;
        }).toList();

        _unfilteredResults.assignAll(filteredBooks);
        _applyFilters();
        isLoadingResults.value = false;
      } else {
        // Fallback: fetch from repository
        final result = await homeRepository.getBooks();
        result.fold(
          (failure) {
            searchResults.clear();
            _unfilteredResults.clear();
            isLoadingResults.value = false;
          },
          (books) {
            final filteredBooks = books.where((book) {
              final titleMatch = book.title.toLowerCase().contains(query.toLowerCase());
              final authorMatch = book.author.toLowerCase().contains(query.toLowerCase());
              return titleMatch || authorMatch;
            }).toList();

            _unfilteredResults.assignAll(filteredBooks);
            _applyFilters();
            isLoadingResults.value = false;
          },
        );
      }
    } catch (e) {
      searchResults.clear();
      _unfilteredResults.clear();
      isLoadingResults.value = false;
    }
  }

  void _applyFilters() {
    List<BookModel> results = List.from(_unfilteredResults);

    if (filterTrustedSeller.value) {
      results = results.where((book) {
        return book.sellerInfo?.isTrustedSeller == true;
      }).toList();
    }

    if (filterCondition.value.isNotEmpty) {
      results = results.where((book) {
        return book.conditionLevel == filterCondition.value;
      }).toList();
    }

    if (filterCategory.value.isNotEmpty) {
      results = results.where((book) {
        return book.bookType?.toLowerCase() == filterCategory.value.toLowerCase();
      }).toList();
    }

    if (filterGenre.value.isNotEmpty) {
      results = results.where((book) {
        return book.genre?.toLowerCase() == filterGenre.value.toLowerCase();
      }).toList();
    }

    if (filterPriceActive.value) {
      results = results.where((book) {
        return book.price >= filterMinPrice.value &&
            book.price <= filterMaxPrice.value;
      }).toList();
    }

    results.sort((a, b) {
      final aLevel = a.sellerInfo?.sellerVerificationLevel ?? 0;
      final bLevel = b.sellerInfo?.sellerVerificationLevel ?? 0;
      return bLevel.compareTo(aLevel);
    });
    searchResults.assignAll(results);
  }

  void applyFilters() {
    _applyFilters();
  }

  void resetFilters() {
    filterTrustedSeller.value = false;
    filterCondition.value = '';
    filterCategory.value = '';
    filterGenre.value = '';
    filterMinPrice.value = defaultMinPrice;
    filterMaxPrice.value = defaultMaxPrice;
    filterPriceActive.value = false;
    _applyFilters();
  }

  String getConditionLabel(String level) {
    switch (level) {
      case 'A':
        return 'Like New';
      case 'B':
        return 'Very Good';
      case 'C':
        return 'Good';
      case 'D':
        return 'Needs Attention';
      default:
        return level;
    }
  }

  void onBookTapped(BookModel book) {
  }

  void onHistoryItemTapped(String query) {
    searchTextController.text = query;
    performSearch(query);
  }
}
