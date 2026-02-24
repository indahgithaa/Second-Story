import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/screens/buyer/profile/profile_screen.dart';
import 'package:second_story/screens/buyer/order/orders_screen.dart';

import 'package:second_story/components/navbar/custom_bottom_navbar.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/controllers/buyer/home/home_controller.dart';
import 'package:second_story/controllers/buyer/order/order_controller.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/screens/buyer/home/home_screen.dart';
import 'package:second_story/screens/shared/chat/chat_list_screen.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/shared/chat/chat_repository.dart';

final RouteObserver<ModalRoute<void>> mainRouteObserver = RouteObserver<ModalRoute<void>>();

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with RouteAware, WidgetsBindingObserver {
  late int currentIndex;
  final authController = Get.find<AuthController>();

  final Set<int> _visitedTabs = {0};
  final GlobalKey<ChatListScreenState> _chatListKey = GlobalKey<ChatListScreenState>();

  int _chatUnreadCount = 0;
  StreamSubscription<int>? _unreadSub;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _visitedTabs.add(currentIndex);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTabData(currentIndex);
    });
    _listenToUnreadCount();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      mainRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    _unreadSub?.cancel();
    mainRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _listenToUnreadCount() {
    try {
      final chatRepo = locator<ChatRepository>();
      // Buyer mode: no contextId → uses Auth UID
      _unreadSub = chatRepo.getUnreadCountStream().listen(
        (count) {
          if (mounted) {
            setState(() => _chatUnreadCount = count);
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  @override
  void didPopNext() {
    _refreshTabData(currentIndex);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTabData(currentIndex);
    }
  }

  Widget _buildTab(int index) {
    if (!_visitedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const OrdersScreen();
      case 2:
        return ChatListScreen(key: _chatListKey);
      case 3:
        return const ProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: List.generate(4, (index) => _buildTab(index)),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        chatUnreadCount: _chatUnreadCount,
        onTap: (value) {
          if ((value == 1 || value == 2) && !authController.isAuthenticated.value) {
            authController.requireAuth();
            return;
          }

          setState(() {
            _visitedTabs.add(value);
            currentIndex = value;
          });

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
      case 2:
        _chatListKey.currentState?.loadChatRooms();
        break;
      case 3:
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().loadProfileData();
        }
        break;
    }
  }
}
