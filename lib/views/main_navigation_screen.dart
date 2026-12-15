//import 'dart:js_interop';

import 'package:awesomejobs/views/career_goals.dart';
import 'package:awesomejobs/views/job_search.dart';
import 'package:awesomejobs/views/job_tracker.dart';
import 'package:awesomejobs/widgets/reloadable_screen.dart';
import 'package:flutter/material.dart';
import 'package:awesomejobs/views/city_comparison_screen.dart';
import 'package:awesomejobs/views/video_screen.dart';
import 'sounds_screen.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [

    CityComparisonScreen(),
    JobSearchScreen(controller: ReloadScreenNotifier()),
    JobTrackerScreen(controller: ReloadScreenNotifier()),
    CareerGoalsScreen(),
    const CalendarScreen(),
    SoundsScreen(),
    VideoScreen(),
  ];

  void _onItemTapped(int index) {
    if (_screens[index] is ReloadableScreen) {
      (_screens[index] as ReloadableScreen).controller.reloadData();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = Theme.of(context).colorScheme.secondary;
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.location_city),
            backgroundColor: bgColor,
            label: 'Cities',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            backgroundColor: bgColor,
            label: 'Job Search',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            backgroundColor: bgColor,
            label: 'Job Tracker',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes_outlined),
            backgroundColor: bgColor,
            label: 'Career Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            backgroundColor: bgColor,
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Sounds',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_arrow),
            backgroundColor: bgColor,
            label: 'Videos',
          ),
          
        ],
      ),
    );
  }
}
