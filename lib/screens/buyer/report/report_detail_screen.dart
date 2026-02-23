import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/report/report_controller.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/report_detail_header.dart';
import 'widgets/report_detail_info_sections.dart';
import 'widgets/report_detail_replies_section.dart';
import 'widgets/report_detail_bottom_actions.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({super.key});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late final ReportController controller;
  late final String reportId;
  final _replyTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(ReportController());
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
                      ReportDetailTicketHeader(report: report),
                      const SizedBox(height: AppSpacing.s),
                      if (report.type == ReportType.book)
                        ReportDetailBookInfo(report: report)
                      else
                        ReportDetailComplaintInfo(report: report),
                      const SizedBox(height: AppSpacing.s),
                      ReportDetailReportContent(report: report),
                      const SizedBox(height: AppSpacing.s),
                      ReportDetailReporterInfo(report: report),
                      if (report.replies.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s),
                        ReportDetailRepliesSection(report: report),
                      ],
                      const SizedBox(height: AppSpacing.m),
                    ],
                  ),
                ),
              ),
              if (report.status == ReportStatus.inProgress)
                ReportDetailReplyInput(
                  controller: controller,
                  replyTextController: _replyTextController,
                  reportId: reportId,
                ),
              if (report.status == ReportStatus.open)
                ReportDetailCancelButton(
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
