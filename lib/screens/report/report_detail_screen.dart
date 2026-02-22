import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/report/report_controller.dart';
import '../../services/report/model/report_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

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
                      _buildTicketHeader(report),
                      const SizedBox(height: AppSpacing.s),
                      if (report.type == ReportType.book)
                        _buildBookInfo(report)
                      else
                        _buildComplaintInfo(report),
                      const SizedBox(height: AppSpacing.s),
                      _buildReportContent(report),
                      const SizedBox(height: AppSpacing.s),
                      _buildReporterInfo(report),
                      if (report.replies.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s),
                        _buildRepliesSection(report),
                      ],
                      const SizedBox(height: AppSpacing.m),
                    ],
                  ),
                ),
              ),
              // Reply input for "Ditangani" status
              if (report.status == ReportStatus.inProgress)
                _buildReplyInput(report),
              // Cancel button for "Dibuka" status
              if (report.status == ReportStatus.open)
                _buildCancelButton(report),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTicketHeader(ReportModel report) {
    return Container(
      color: AppColors.colorWhite,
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
          _buildStatusBadge(report.status),
        ],
      ),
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

  Widget _buildBookInfo(ReportModel report) {
    final bookInfo = report.bookInfo;
    if (bookInfo == null) return const SizedBox.shrink();

    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Buku', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              Container(
                width: 60,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.colorBackground,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  image: bookInfo.coverImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(bookInfo.coverImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: bookInfo.coverImageUrl == null
                    ? const Icon(Icons.book, color: AppColors.colorGrey, size: 24)
                    : null,
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bookInfo.title, style: TextStyles.dark14Semibold, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xs),
                    Text(FormatterUtil.formatPrice(bookInfo.price), style: TextStyles.primary14Semibold),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.store, size: 14, color: AppColors.colorGrey),
                        const SizedBox(width: 4),
                        Text(bookInfo.sellerName, style: TextStyles.grey12Regular),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintInfo(ReportModel report) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Masalah', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          _buildInfoRow('Kategori', report.category ?? '-'),
          _buildInfoRow('Topik', report.topic ?? '-'),
          if (report.title != null && report.title!.isNotEmpty)
            _buildInfoRow('Judul', report.title!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyles.grey12Regular),
          ),
          Expanded(child: Text(value, style: TextStyles.dark12Medium)),
        ],
      ),
    );
  }

  Widget _buildReportContent(ReportModel report) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Isi Laporan', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          Text(report.description, style: TextStyles.dark12Regular.copyWith(height: 1.5)),
          if (report.attachmentUrls.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.m),
            Text('Lampiran', style: TextStyles.dark12SemiBold),
            const SizedBox(height: AppSpacing.s),
            _buildAttachmentPreview(report.attachmentUrls),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachmentPreview(List<String> urls) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _showFullImage(urls[index]),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                image: DecorationImage(
                  image: NetworkImage(urls[index]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReporterInfo(ReportModel report) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.colorPrimary,
            child: Text(
              report.reporterName.isNotEmpty ? report.reporterName[0].toUpperCase() : '?',
              style: TextStyles.white14Bold,
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.reporterName, style: TextStyles.dark14Semibold),
                const SizedBox(height: 2),
                Text(
                  'Dikirim ${FormatterUtil.formatDateTime(report.createdAt)}',
                  style: TextStyles.grey10Regular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepliesSection(ReportModel report) {
    return Container(
      color: AppColors.colorWhite,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Balasan', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.m),
          ...report.replies.map((reply) => _buildReplyBubble(reply)),
        ],
      ),
    );
  }

  Widget _buildReplyBubble(ReportReply reply) {
    final isAdmin = reply.senderRole == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Column(
        crossAxisAlignment: isAdmin ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: isAdmin ? AppColors.colorBlue.withOpacity(0.05) : AppColors.colorPrimary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: isAdmin ? AppColors.colorBlue.withOpacity(0.2) : AppColors.colorPrimary.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: isAdmin ? AppColors.colorBlue : AppColors.colorPrimary,
                      child: Text(
                        reply.senderName.isNotEmpty ? reply.senderName[0].toUpperCase() : '?',
                        style: TextStyles.white10Regular,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Text(
                      reply.senderName,
                      style: TextStyles.dark12SemiBold,
                    ),
                    if (isAdmin)
                      Container(
                        margin: const EdgeInsets.only(left: AppSpacing.xs),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.colorBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('Admin', style: TextStyles.dark10Regular.copyWith(color: AppColors.colorBlue, fontSize: 9)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Text(reply.message, style: TextStyles.dark12Regular.copyWith(height: 1.5)),
                if (reply.attachmentUrls.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s),
                  _buildAttachmentPreview(reply.attachmentUrls),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              'Dibalas ${FormatterUtil.formatDateTime(reply.createdAt)}',
              style: TextStyles.grey10Regular,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyInput(ReportModel report) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Attachment preview
          Obx(() {
            if (controller.replyAttachments.isEmpty) return const SizedBox.shrink();
            return SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.replyAttachments.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          image: DecorationImage(
                            image: FileImage(File(controller.replyAttachments[index].path)),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => controller.removeReplyAttachment(index),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(color: AppColors.colorRed, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 12, color: AppColors.colorWhite),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          }),
          Obx(() => controller.replyAttachments.isNotEmpty
              ? const SizedBox(height: AppSpacing.s)
              : const SizedBox.shrink()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => controller.pickReplyImages(),
                icon: const Icon(Icons.attach_file, color: AppColors.colorPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: TextField(
                  controller: _replyTextController,
                  onChanged: (v) => controller.replyMessage.value = v,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Tulis balasan...',
                    hintStyle: TextStyles.coolGrey14Regular,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorLightGrey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorLightGrey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      borderSide: const BorderSide(color: AppColors.colorPrimary, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
                    isDense: true,
                  ),
                  style: TextStyles.dark14Regular,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Obx(() => IconButton(
                onPressed: controller.isSendingReply.value
                    ? null
                    : () {
                        controller.sendReply(reportId);
                        _replyTextController.clear();
                      },
                icon: controller.isSendingReply.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send, color: AppColors.colorPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton(ReportModel report) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () => _showCancelDialog(report),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.colorRed,
            side: const BorderSide(color: AppColors.colorRed),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
          ),
          child: const Text('Batalkan Laporan', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  void _showCancelDialog(ReportModel report) {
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

  void _showFullImage(String url) {
    Get.dialog(
      Dialog(
        child: InteractiveViewer(
          child: Image.network(url),
        ),
      ),
    );
  }
}
