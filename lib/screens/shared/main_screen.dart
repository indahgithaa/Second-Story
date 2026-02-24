import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/screens/buyer/profile/profile_screen.dart';
import 'package:second_story/screens/buyer/order/orders_screen.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';

import 'package:second_story/components/navbar/custom_bottom_navbar.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/controllers/buyer/order/order_controller.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/screens/buyer/home/home_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int currentIndex;
  final authController = Get.find<AuthController>();

  late final List<Widget> _screens = [
    const HomeScreen(),
    const OrdersScreen(),
    _buildPlaceholderScreen('Chat', Icons.chat_bubble_outline),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        onTap: (value) {
          if ((value == 1 || value == 2) && !authController.isAuthenticated.value) {
            authController.requireAuth();
            return;
          }
          
          setState(() {
            currentIndex = value;
          });

          // Refresh data when tab is selected so pages always show latest data
          _refreshTabData(value);
        },
      ),
    );
  }

  void _refreshTabData(int tabIndex) {
    switch (tabIndex) {
      case 0:
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().loadData();
        }
        break;
      case 1:
        if (Get.isRegistered<OrderController>()) {
          Get.find<OrderController>().loadOrders();
        }
        break;
      case 3:
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().loadProfileData();
        }
        break;
    }
  }

  Widget _buildPlaceholderScreen(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppColors.colorGrey300,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyles.dark14Semibold,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
