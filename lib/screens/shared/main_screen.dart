import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/screens/buyer/profile/profile_screen.dart';
import 'package:second_story/screens/buyer/order/orders_screen.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/text_styles.dart';

import 'package:second_story/components/navbar/custom_bottom_navbar.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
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

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        onTap: (value) {
          if ((value == 1 || value == 2) && !authController.isAuthenticated.value) {
            authController.requireAuth();
            return;
          }
          
          setState(() {
            currentIndex = value;
            print("Index $currentIndex");
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (currentIndex) {
      case 0:
        return const HomeScreen();
      case 1:
        return const OrdersScreen();
      case 2:
        return _buildPlaceholderScreen('Chat', Icons.chat_bubble_outline);
      case 3:
        return const ProfileScreen();
      default:
        setState(() {
          currentIndex = 0;
        });
        return const HomeScreen();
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
