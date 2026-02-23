import 'package:flutter/material.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class HomeGenreTabs extends StatelessWidget {
  final HomeController homeController;

  const HomeGenreTabs({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: homeController.genreList.map((genre) {
          final isSelected = homeController.selectedGenre.value == genre;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: InkWell(
              onTap: () => homeController.onGenreSelected(genre),
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.colorPrimary
                      : AppColors.colorWhite,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.colorPrimary
                        : AppColors.colorLightGrey,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Text(
                  genre,
                  style: TextStyles.dark16Regular.copyWith(
                    fontSize: FontSize.s14,
                    color: isSelected
                        ? AppColors.colorWhite
                        : AppColors.colorDark,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
