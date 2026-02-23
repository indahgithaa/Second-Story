import 'package:flutter/material.dart';
import 'package:second_story/services/buyer/report/model/report_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';
import 'report_detail_info_sections.dart';

class ReportDetailRepliesSection extends StatelessWidget {
  final ReportModel report;

  const ReportDetailRepliesSection({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.colorWhite,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Balasan', style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.m),
          ...report.replies.map((reply) => ReportDetailReplyBubble(reply: reply)),
        ],
      ),
    );
  }
}

class ReportDetailReplyBubble extends StatelessWidget {
  final ReportReply reply;

  const ReportDetailReplyBubble({super.key, required this.reply});

  @override
  Widget build(BuildContext context) {
    final isAdmin = reply.senderRole == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Column(
        crossAxisAlignment: isAdmin ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Container(
            width: double.infinity,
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
                  ReportDetailAttachmentPreview(urls: reply.attachmentUrls),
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
}
