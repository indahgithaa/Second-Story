import 'package:flutter/material.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ReportDetailTicketHeader extends StatelessWidget {
  final ReportModel report;

  const ReportDetailTicketHeader({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No. Tiket', style: TextStyles.grey12Regular),
              const SizedBox(height: AppSpacing.xs),
              Text(report.ticketNumber, style: TextStyles.dark14Semibold),
            ],
          ),
          ReportDetailStatusBadge(status: report.status),
        ],
      ),
    );
  }
}

class ReportDetailStatusBadge extends StatelessWidget {
  final ReportStatus status;

  const ReportDetailStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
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
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Text(
        status.label,
        style: TextStyles.dark12SemiBold.copyWith(color: color),
      ),
    );
  }
}
