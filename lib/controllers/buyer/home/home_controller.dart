import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/home/home_repository.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/buyer/home/model/carousel_model.dart';
import 'package:second_story/routes/app_routes.dart';

class HomeController extends GetxController {
  final HomeRepository homeRepository = locator();

  RxList<CarouselModel> carouselList = <CarouselModel>[].obs;
  RxList<BookModel> bookList = <BookModel>[].obs;
  RxList<BookModel> _allBooks = <BookModel>[].obs; // cache for client-side genre filter
  RxList<String> genreList = <String>[].obs;

  final Rx<String?> selectedGenre = Rx<String?>(null);
  RxBool isLoadingCarousels = false.obs;
  RxBool isLoadingBooks = false.obs;
  bool _hasLoaded = false;

  final RxInt currentCarouselPage = 0.obs;
  final PageController pageController = PageController();

  @override
  void onInit() {
    if (!_hasLoaded) {
      loadData();
    }
    super.onInit();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    // Load carousels and books in parallel
    await Future.wait([
      loadCarousels(),
      loadBooks(),
    ]);
    loadGenres();
  }

  Future<void> loadCarousels() async {
    isLoadingCarousels.value = true;
    final result = await homeRepository.getCarousels();
    result.fold(
      (failure) {
        isLoadingCarousels.value = false;
      },
      (success) {
        carouselList.assignAll(success);
        isLoadingCarousels.value = false;
      },
    );
  }

  Future<void> loadBooks() async {
    isLoadingBooks.value = true;
    final result = await homeRepository.getBooks();
    result.fold(
      (failure) {
        isLoadingBooks.value = false;
      },
      (success) {
        success.sort((a, b) {
          final aLevel = a.sellerInfo?.sellerVerificationLevel ?? 0;
          final bLevel = b.sellerInfo?.sellerVerificationLevel ?? 0;
          return bLevel.compareTo(aLevel);
        });
        _allBooks.assignAll(success);
        _hasLoaded = true;
        _applyGenreFilter();
        isLoadingBooks.value = false;
      },
    );
  }

  void _applyGenreFilter() {
    if (selectedGenre.value == null) {
      bookList.assignAll(_allBooks);
    } else {
      bookList.assignAll(
        _allBooks.where((b) => b.genre == selectedGenre.value).toList(),
      );
    }
  }

  void loadGenres() {
    final genres = homeRepository.getGenres();
    genreList.assignAll(genres);
  }

  void onGenreSelected(String? genre) {
    if (selectedGenre.value == genre) {
      selectedGenre.value = null;
    } else {
      selectedGenre.value = genre;
    }
    // Filter locally from cached books — no Firestore roundtrip
    _applyGenreFilter();
  }

  void onCarouselPageChanged(int index) {
    currentCarouselPage.value = index;
  }

  void onBookTapped(BookModel book) {
    Get.toNamed(AppRoutes.bookDetail, arguments: book.id);
  }
}
