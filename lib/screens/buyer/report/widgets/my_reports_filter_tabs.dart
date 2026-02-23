import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/report/report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class MyReportsFilterTabs extends StatelessWidget {
  final ReportController controller;

  const MyReportsFilterTabs({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'status': null, 'label': 'Semua'},
      {'status': ReportStatus.open, 'label': 'Dibuka'},
      {'status': ReportStatus.inProgress, 'label': 'Ditangani'},
      {'status': ReportStatus.closed, 'label': 'Selesai'},
    ];

    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.colorLightGrey, width: 1),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final status = filter['status'] as ReportStatus?;
          final label = filter['label'] as String;

          return Obx(() {
            final isSelected = controller.selectedStatus.value == status;
            return InkWell(
              onTap: () {
                controller.filterByStatus(status);
                controller.loadMyReports();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? AppColors.colorPrimary : AppColors.colorTransparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  style: isSelected ? TextStyles.primary14Semibold : TextStyles.grey14Regular,
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
