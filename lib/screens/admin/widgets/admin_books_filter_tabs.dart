import 'package:flutter/material.dart';
import '../../../controllers/admin/book_management_controller.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';
import '../../../styles/text_styles.dart';

enum BookFilterStatus {
  all,
  pending,
  approved,
  rejected,
}

class AdminBooksFilterTabs extends StatefulWidget {
  final BookManagementController controller;

  const AdminBooksFilterTabs({super.key, required this.controller});

  @override
  State<AdminBooksFilterTabs> createState() => _AdminBooksFilterTabsState();
}

class _AdminBooksFilterTabsState extends State<AdminBooksFilterTabs> {
  BookFilterStatus _selectedTab = BookFilterStatus.pending;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.controller.selectedFilter.value;
  }

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'status': BookFilterStatus.all, 'label': 'Semua'},
      {'status': BookFilterStatus.pending, 'label': 'Pending'},
      {'status': BookFilterStatus.approved, 'label': 'Disetujui'},
      {'status': BookFilterStatus.rejected, 'label': 'Ditolak'},
    ];

    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      itemCount: filters.length,
      itemBuilder: (context, index) {
        final filter = filters[index];
        final status = filter['status'] as BookFilterStatus;
        final label = filter['label'] as String;
        final isSelected = _selectedTab == status;

        int count = 0;
        switch (status) {
          case BookFilterStatus.all:
            count = widget.controller.books.length;
            break;
          case BookFilterStatus.pending:
            count = widget.controller.pendingCount;
            break;
          case BookFilterStatus.approved:
            count = widget.controller.approvedCount;
            break;
          case BookFilterStatus.rejected:
            count = widget.controller.rejectedCount;
            break;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _selectedTab = status;
            });
            widget.controller.selectedFilter.value = status;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected
                      ? AppColors.colorPrimary
                      : AppColors.colorTransparent,
                  width: 2,
                ),
              ),
            ),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: isSelected
                        ? TextStyles.primary14Semibold
                        : TextStyles.grey14Regular,
                  ),
                  TextSpan(
                    text: ' ($count)',
                    style: isSelected
                        ? TextStyles.primary14Semibold
                        : TextStyles.grey14Regular,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
