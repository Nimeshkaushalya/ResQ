import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../services/theme_provider.dart';

import 'responder_home_screen.dart';
import 'emergency_requests_screen.dart';
import 'my_accepted_requests_screen.dart';
import 'responder_profile_screen.dart';

class ResponderMainScaffold extends StatefulWidget {
  const ResponderMainScaffold({super.key});

  @override
  State<ResponderMainScaffold> createState() => _ResponderMainScaffoldState();
}

class _ResponderMainScaffoldState extends State<ResponderMainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ResponderHomeScreen(),
    const EmergencyRequestsScreen(),
    const MyAcceptedRequestsScreen(),
    const ResponderProfileScreen(),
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
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFDC2626),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.home),
            label: tp.t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.listTodo),
            label: tp.t('requests_feed'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.activity),
            label: tp.t('my_responses'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.user),
            label: tp.t('profile'),
          ),
        ],
      ),
    );
  }
}
