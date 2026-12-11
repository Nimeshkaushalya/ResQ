import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import 'home_screen.dart';
import 'first_aid_screen.dart';
import 'nearby_map_screen.dart';
import 'profile_screen.dart';
import 'my_reports_screen.dart'; // NEW ACTIVE CHATS SCREEN

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    NearbyMapScreen(),
    MyReportsScreen(), // REPLACED: Easy access to chats
    FirstAidScreen(),
    ProfileScreen(),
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
          setState(() => _currentIndex = index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF0F172A)
            : Colors.white,
        selectedItemColor: const Color(0xFFDC2626),
        unselectedItemColor: Colors.grey[500],
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.home),
            label: tp.t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.map),
            label: tp.t('nearby'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.messageCircle),
            label: tp.t('alerts'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.heartPulse),
            label: tp.t('first_aid'),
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
