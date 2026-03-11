import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/expense/expense_history_screen.dart';
import '../screens/analytics/analytics_screen.dart';
import '../screens/expense/add_expense_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../core/theme/app_theme.dart';
import 'custom_bottom_nav_bar.dart';

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int index = 0;

  final screens = [
    const DashboardScreen(),
    const ExpenseHistoryScreen(),
    const AddExpenseScreen(isTab: true),
    const AnalyticsScreen(),
    const ProfileScreen(),
  ];

  void _onTabTapped(int i) {
    setState(() {
      index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: index,
        children: screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: index,
        onTap: _onTabTapped,
        icons: const [
          Icons.home_outlined,
          Icons.receipt_long_outlined,
          Icons.add_circle_outline,
          Icons.pie_chart_outline,
          Icons.person_outline,
        ],
      ),
    );
  }
}
