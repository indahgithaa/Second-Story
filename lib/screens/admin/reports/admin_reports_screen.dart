import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/reports/admin_report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_reports_report_card.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminReportController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorDark),
            onPressed: () => Get.back(),
          ),
          title: Text('Kelola Laporan', style: TextStyles.dark16Semibold),
          centerTitle: false,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(44),
            child: _buildFilterTabs(controller),
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
                    const SizedBox(height: AppSpacing.m),
                    Text(controller.errorMessage.value, style: TextStyles.dark16Regular, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          if (controller.filteredReports.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.report_outlined, size: 64, color: AppColors.colorGrey),
                    const SizedBox(height: AppSpacing.m),
                    Text('Belum ada laporan', style: TextStyles.dark18Semibold),
                    const SizedBox(height: AppSpacing.s),
                    Text('Laporan dari pengguna akan muncul di sini', style: TextStyles.grey14Regular, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.loadAllReports(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              itemCount: controller.filteredReports.length,
              itemBuilder: (context, index) {
                final report = controller.filteredReports[index];
                return AdminReportsReportCard(report: report, controller: controller);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFilterTabs(AdminReportController controller) {
    final filters = [
      {'status': null, 'label': 'Semua'},
      {'status': ReportStatus.open, 'label': 'Dibuka'},
      {'status': ReportStatus.inProgress, 'label': 'Ditangani'},
      {'status': ReportStatus.closed, 'label': 'Selesai'},
    ];

    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.colorLightGrey, width: 1)),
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
                controller.loadAllReports();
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
