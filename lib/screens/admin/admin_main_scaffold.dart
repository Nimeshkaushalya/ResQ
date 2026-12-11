import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_provider.dart';
import 'admin_dashboard_screen.dart';
import 'pending_approvals_screen.dart';
import 'all_users_screen.dart';
import 'admin_profile_screen.dart';

class AdminMainScaffold extends StatefulWidget {
  const AdminMainScaffold({super.key});

  @override
  State<AdminMainScaffold> createState() => _AdminMainScaffoldState();
}

class _AdminMainScaffoldState extends State<AdminMainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const AdminDashboardScreen(),
    const PendingApprovalsScreen(),
    const AllUsersScreen(),
    const AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: tp.t('dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.pending_actions),
            label: tp.t('pending'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: tp.t('all_users'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: tp.t('profile'),
          ),
        ],
      ),
    );
  }
}
