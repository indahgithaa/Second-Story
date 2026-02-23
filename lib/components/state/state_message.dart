import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class StateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final Widget? action;

  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleStyle,
    this.subtitleStyle,
    this.action,
  });

  const StateMessage.empty({
    super.key,
    this.icon = Icons.shopping_bag_outlined,
    required this.title,
    this.subtitle,
    this.action,
  })  : titleStyle = null,
        subtitleStyle = null;

  const StateMessage.error({
    super.key,
    this.icon = Icons.error_outline,
    required this.title,
    this.subtitle,
    this.action,
  })  : titleStyle = null,
        subtitleStyle = null;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppColors.colorGrey,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              title,
              style: titleStyle ?? TextStyles.dark18Semibold,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.s),
              Text(
                subtitle!,
                style: subtitleStyle ?? TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.m),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
