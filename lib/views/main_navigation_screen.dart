import 'package:awesomejobs/views/career_goals.dart';
import 'package:flutter/material.dart';
import 'package:awesomejobs/views/city_comparison_screen.dart';

import 'sounds_screen.dart';
import 'home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CityComparisonScreen(),
    CareerGoalsScreen(),
    SoundsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),

          BottomNavigationBarItem(
            icon: Icon(Icons.location_city),
            label: 'Cities',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes_outlined),
            label: 'Career Goals',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Sounds',
          ),
        ],
      ),
    );
  }
}
