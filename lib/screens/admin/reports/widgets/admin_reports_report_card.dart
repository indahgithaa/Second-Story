import 'package:flutter/material.dart';
import 'package:second_story/controllers/admin/reports/admin_report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class AdminReportsReportCard extends StatelessWidget {
  final ReportModel report;
  final AdminReportController controller;

  const AdminReportsReportCard({
    super.key,
    required this.report,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.m, AppSpacing.m, AppSpacing.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(report.ticketNumber, style: TextStyles.dark14Semibold),
                      const SizedBox(height: 2),
                      Text(
                        'oleh ${report.reporterName}',
                        style: TextStyles.grey10Regular,
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(report.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: report.type == ReportType.book
                ? _buildBookInfoRow()
                : _buildComplaintInfoRow(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Text(
              report.description,
              style: TextStyles.dark12Regular,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: Text(
              FormatterUtil.formatDateTime(report.createdAt),
              style: TextStyles.grey10Regular,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m, AppSpacing.m),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildCardButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookInfoRow() {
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
                ? DecorationImage(image: NetworkImage(bookInfo.coverImageUrl!), fit: BoxFit.cover)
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

  Widget _buildComplaintInfoRow() {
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
      child: Text(status.label, style: TextStyles.dark12SemiBold.copyWith(color: color)),
    );
  }

  Widget _buildCardButton() {
    switch (report.status) {
      case ReportStatus.open:
        return ElevatedButton(
          onPressed: () => controller.navigateToDetail(report),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
          ),
          child: Text('Tangani Laporan', style: TextStyles.white14SemiBold),
        );

      case ReportStatus.inProgress:
        return Stack(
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
            if (report.hasUnreadReply && report.lastReplyBy == 'buyer')
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AppColors.colorRed, shape: BoxShape.circle),
                ),
              ),
          ],
        );

      case ReportStatus.closed:
        return ElevatedButton(
          onPressed: () => controller.navigateToDetail(report),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.colorPrimary,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
          ),
          child: Text('Lihat Detail', style: TextStyles.white14SemiBold),
        );
    }
  }
}
