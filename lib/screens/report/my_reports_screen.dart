import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/report/report_controller.dart';
import '../../services/report/model/report_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReportController());
    controller.loadMyReports();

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
          title: Text('Laporan Saya', style: TextStyles.dark16Semibold),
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
                    Text('Laporan Anda akan muncul di sini', style: TextStyles.grey14Regular, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.loadMyReports(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              itemCount: controller.filteredReports.length,
              itemBuilder: (context, index) {
                final report = controller.filteredReports[index];
                return _buildReportCard(report, controller);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFilterTabs(ReportController controller) {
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

  Widget _buildReportCard(ReportModel report, ReportController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: ticket number + status badge
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.m, AppSpacing.m, AppSpacing.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(report.ticketNumber, style: TextStyles.dark14Semibold),
                ),
                _buildStatusBadge(report.status),
              ],
            ),
          ),

          // Report info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: report.type == ReportType.book
                ? _buildBookInfoRow(report)
                : _buildComplaintInfoRow(report),
          ),

          // Description preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Text(
              report.description,
              style: TextStyles.dark12Regular,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Date
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: Text(
              'Dikirim ${FormatterUtil.formatDateTime(report.createdAt)}',
              style: TextStyles.grey10Regular,
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m, AppSpacing.m),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: _buildActionButtons(report, controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookInfoRow(ReportModel report) {
    final bookInfo = report.bookInfo;
    if (bookInfo == null) return const SizedBox.shrink();

    return Row(
      children: [
        Container(
          width: 40,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.colorBackground,
            borderRadius: BorderRadius.circular(AppRadius.small),
            image: bookInfo.coverImageUrl != null
                ? DecorationImage(
                    image: NetworkImage(bookInfo.coverImageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: bookInfo.coverImageUrl == null
              ? const Icon(Icons.book, color: AppColors.colorGrey, size: 18)
              : null,
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bookInfo.title, style: TextStyles.dark12SemiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(FormatterUtil.formatPrice(bookInfo.price), style: TextStyles.primary12Semibold),
              const SizedBox(height: 2),
              Text(bookInfo.sellerName, style: TextStyles.grey10Regular),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComplaintInfoRow(ReportModel report) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.colorOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppRadius.small),
          ),
          child: const Icon(Icons.report_problem_outlined, color: AppColors.colorOrange, size: 20),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(report.title ?? 'Laporan Masalah', style: TextStyles.dark12SemiBold),
              const SizedBox(height: 2),
              Text('${report.category ?? ''} • ${report.topic ?? ''}', style: TextStyles.grey10Regular),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(ReportStatus status) {
    Color color;
    switch (status) {
      case ReportStatus.open:
        color = AppColors.colorOrange;
        break;
      case ReportStatus.inProgress:
        color = AppColors.colorBlue;
        break;
      case ReportStatus.closed:
        color = AppColors.colorGreen;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Text(
        status.label,
        style: TextStyles.dark12SemiBold.copyWith(color: color),
      ),
    );
  }

  List<Widget> _buildActionButtons(ReportModel report, ReportController controller) {
    final buttons = <Widget>[];

    switch (report.status) {
      case ReportStatus.open:
        buttons.add(
          OutlinedButton(
            onPressed: () {
              _showCancelDialog(report, controller);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorGrey,
              side: const BorderSide(color: AppColors.colorLightGrey),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
            ),
            child: Text('Batalkan', style: TextStyles.grey14Regular),
          ),
        );
        buttons.add(const SizedBox(width: AppSpacing.s));
        buttons.add(
          ElevatedButton(
            onPressed: () => controller.navigateToDetail(report),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
            ),
            child: Text('Lihat Detail', style: TextStyles.white14SemiBold),
          ),
        );
        break;

      case ReportStatus.inProgress:
        buttons.add(
          Stack(
            children: [
              ElevatedButton(
                onPressed: () => controller.navigateToDetail(report),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                ),
                child: Text('Lihat Detail', style: TextStyles.white14SemiBold),
              ),
              if (report.hasUnreadReply && report.lastReplyBy == 'admin')
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.colorRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        );
        break;

      case ReportStatus.closed:
        buttons.add(
          ElevatedButton(
            onPressed: () => controller.navigateToDetail(report),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
            ),
            child: Text('Lihat Detail', style: TextStyles.white14SemiBold),
          ),
        );
        break;
    }

    return buttons;
  }

  void _showCancelDialog(ReportModel report, ReportController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.colorOrange, size: 48),
              const SizedBox(height: AppSpacing.m),
              Text('Batalkan Laporan?', style: TextStyles.dark18Semibold, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.s),
              Text('Laporan yang dibatalkan akan dihapus dan tidak dapat dikembalikan', style: TextStyles.grey14Regular, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorGrey,
                        side: const BorderSide(color: AppColors.colorLightGrey),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                      ),
                      child: Text('Tidak', style: TextStyles.grey14Regular),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.cancelReport(report.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorRed,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                      ),
                      child: Text('Ya, Batalkan', style: TextStyles.white14SemiBold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
