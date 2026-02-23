import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class FilterTabItem<T> {
  final T? value;
  final String label;
  final int? count;

  const FilterTabItem({
    required this.value,
    required this.label,
    this.count,
  });
}

class FilterTabs<T> extends StatelessWidget {
  final List<FilterTabItem<T>> filters;
  final T? selectedValue;
  final ValueChanged<T?> onSelected;
  final bool showCounts;

  const FilterTabs({
    super.key,
    required this.filters,
    required this.selectedValue,
    required this.onSelected,
    this.showCounts = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.colorLightGrey,
            width: 1,
          ),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedValue == filter.value;

          return InkWell(
            onTap: () => onSelected(filter.value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.colorPrimary
                        : AppColors.colorTransparent,
                    width: 2,
                  ),
                ),
              ),
              child: showCounts && filter.count != null
                  ? RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: filter.label,
                            style: isSelected
                                ? TextStyles.primary14Semibold
                                : TextStyles.grey14Regular,
                          ),
                          TextSpan(
                            text: ' (${filter.count})',
                            style: isSelected
                                ? TextStyles.primary14Semibold
                                : TextStyles.grey14Regular,
                          ),
                        ],
                      ),
                    )
                  : Text(
                      filter.label,
                      style: isSelected
                          ? TextStyles.primary14Semibold
                          : TextStyles.grey14Regular,
                    ),
            ),
          );
        },
      ),
    );
  }
}
