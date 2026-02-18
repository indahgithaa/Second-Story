import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/screens/profile/profile_screen.dart';
import 'package:second_story/screens/order/orders_screen.dart';
import 'package:second_story/styles/app_colors.dart';

import '../components/navbar/custom_bottom_navbar.dart';
import '../controllers/auth/auth_controller.dart';
import 'home/home_screen.dart';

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
          // Check authentication for restricted tabs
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
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.colorGrey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Halaman $title akan segera tersedia',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.colorGrey,
            ),
          ),
        ],
      ),
    );
  }
}
