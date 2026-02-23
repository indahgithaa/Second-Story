import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class ReportDetailBookInfo extends StatelessWidget {
  final ReportModel report;

  const ReportDetailBookInfo({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final bookInfo = report.bookInfo;
    if (bookInfo == null) return const SizedBox.shrink();

    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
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
}

class ReportDetailComplaintInfo extends StatelessWidget {
  final ReportModel report;

  const ReportDetailComplaintInfo({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Masalah', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.s),
          ReportDetailInfoRow(label: 'Kategori', value: report.category ?? '-'),
          ReportDetailInfoRow(label: 'Topik', value: report.topic ?? '-'),
          if (report.title != null && report.title!.isNotEmpty)
            ReportDetailInfoRow(label: 'Judul', value: report.title!),
        ],
      ),
    );
  }
}

class ReportDetailInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const ReportDetailInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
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
}

class ReportDetailReportContent extends StatelessWidget {
  final ReportModel report;

  const ReportDetailReportContent({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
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
            ReportDetailAttachmentPreview(urls: report.attachmentUrls),
          ],
        ],
      ),
    );
  }
}

class ReportDetailAttachmentPreview extends StatelessWidget {
  final List<String> urls;

  const ReportDetailAttachmentPreview({super.key, required this.urls});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => showReportDetailFullImage(urls[index]),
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
}

class ReportDetailReporterInfo extends StatelessWidget {
  final ReportModel report;

  const ReportDetailReporterInfo({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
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
}

void showReportDetailFullImage(String url) {
  Get.dialog(
    Dialog(
      child: InteractiveViewer(
        child: Image.network(url),
      ),
    ),
  );
}
