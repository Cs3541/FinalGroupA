import 'package:flutter/material.dart';
import '../presenters/auth_presenter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthPresenter _authPresenter = AuthPresenter();

  Future<void> _logout() async {
    await _authPresenter.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs Market & Salaries'),
        actions: [
          ElevatedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            ),
          ),
        ],
      ),

      body: const Center(
        child: Text('Home Screen'),
      ),
    );
  }
}