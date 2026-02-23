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
  RxList<String> genreList = <String>[].obs;

  final Rx<String?> selectedGenre = Rx<String?>(null);
  RxBool isLoadingCarousels = false.obs;
  RxBool isLoadingBooks = false.obs;

  final RxInt currentCarouselPage = 0.obs;
  final PageController pageController = PageController();

  @override
  void onInit() {
    loadData();
    super.onInit();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void loadData() {
    loadCarousels();
    loadBooks();
    loadGenres();
  }

  Future<void> loadCarousels() async {
    isLoadingCarousels.value = true;
    final result = await homeRepository.getCarousels();
    result.fold(
      (failure) {
        print('Error loading carousels: ${failure.message}');
        isLoadingCarousels.value = false;
      },
      (success) {
        carouselList.assignAll(success);
        isLoadingCarousels.value = false;
      },
    );
  }

  Future<void> loadBooks() async {
    print('🏠 HomeController: Loading books...');
    isLoadingBooks.value = true;
    final result = await homeRepository.getBooks(genre: selectedGenre.value);
    result.fold(
      (failure) {
        print('HomeController: Error loading books: ${failure.message}');
        isLoadingBooks.value = false;
      },
      (success) {
        print('HomeController: Loaded ${success.length} books');
        success.sort((a, b) {
          final aLevel = a.sellerInfo?.sellerVerificationLevel ?? 0;
          final bLevel = b.sellerInfo?.sellerVerificationLevel ?? 0;
          return bLevel.compareTo(aLevel);
        });
        bookList.assignAll(success);
        isLoadingBooks.value = false;
      },
    );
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
    loadBooks();
  }

  void onCarouselPageChanged(int index) {
    currentCarouselPage.value = index;
  }

  void onBookTapped(BookModel book) {
    Get.toNamed(AppRoutes.bookDetail, arguments: book.id);
  }
}
