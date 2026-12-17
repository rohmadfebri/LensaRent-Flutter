// screens/home_screen.dart
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import 'dashboard_screen.dart';
import 'cameras_screen.dart';
import 'rentals_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;

  void navigateTo(int index) {
    setState(() {
      selected = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onNavigate: navigateTo,
      ),
      CamerasScreen(
        onChanged: () => setState(() {}),
      ),
      RentalsScreen(
        onChanged: () => setState(() {}),
      ),
      ProfileScreen(
        onChanged: () => setState(() {}),
      ),
    ];

    const titles = [
      'Dashboard',
      'Data Kamera',
      'Penyewaan',
      'Profil',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'LensaRent - ${AppData.userName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                12,
                18,
                12,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  titles[selected],
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: pages[selected],
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: navigateTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            label: 'Kamera',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Penyewaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}