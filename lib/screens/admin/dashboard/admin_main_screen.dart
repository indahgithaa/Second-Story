import 'package:flutter/material.dart';
import 'package:second_story/components/navbar/admin_bottom_navbar.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/screens/admin/dashboard/admin_dashboard_overview_screen.dart';
import 'package:second_story/screens/admin/analytics/admin_analytics_screen.dart';
import 'package:second_story/screens/admin/settings/admin_settings_screen.dart';

class AdminMainScreen extends StatefulWidget {
  final int initialIndex;

  const AdminMainScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorBackground,
      body: _buildBody(),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: currentIndex,
        onTap: (value) {
          setState(() {
            currentIndex = value;
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (currentIndex) {
      case 0:
        return const AdminDashboardOverviewScreen();
      case 1:
        return const AdminAnalyticsScreen();
      case 2:
        return const AdminSettingsScreen();
      default:
        return const AdminDashboardOverviewScreen();
    }
  }
}
