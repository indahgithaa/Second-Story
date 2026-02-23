import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/reports/admin_report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_report_header.dart';
import 'widgets/admin_report_info_sections.dart';
import 'widgets/admin_report_replies_section.dart';
import 'widgets/admin_report_bottom_actions.dart';

class AdminReportDetailScreen extends StatefulWidget {
  const AdminReportDetailScreen({super.key});

  @override
  State<AdminReportDetailScreen> createState() => _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  late final AdminReportController controller;
  late final String reportId;
  final _replyTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(AdminReportController());
    reportId = Get.arguments as String;
    controller.loadReportDetail(reportId);
  }

  @override
  void dispose() {
    _replyTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorDark),
            onPressed: () => Get.back(),
          ),
          title: Text('Detail Laporan', style: TextStyles.dark16Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoadingDetail.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final report = controller.currentReport.value;
          if (report == null) {
            return const Center(child: Text('Laporan tidak ditemukan'));
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminReportTicketHeader(report: report),
                      const SizedBox(height: AppSpacing.s),
                      if (report.type == ReportType.book)
                        AdminReportBookInfo(report: report)
                      else
                        AdminReportComplaintInfo(report: report),
                      const SizedBox(height: AppSpacing.s),
                      AdminReportReportContent(report: report),
                      const SizedBox(height: AppSpacing.s),
                      AdminReportReporterInfo(report: report),
                      if (report.replies.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s),
                        AdminReportRepliesSection(report: report),
                      ],
                      const SizedBox(height: AppSpacing.m),
                    ],
                  ),
                ),
              ),
              if (report.status != ReportStatus.closed)
                AdminReportReplyInput(
                  controller: controller,
                  replyTextController: _replyTextController,
                  reportId: reportId,
                ),
              if (report.status != ReportStatus.closed)
                AdminReportCloseButton(
                  report: report,
                  controller: controller,
                ),
            ],
          );
        }),
      ),
    );
  }
}
