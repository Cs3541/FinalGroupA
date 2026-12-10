import 'package:flutter/material.dart';
import '../presenters/auth_presenter.dart';
import '/views/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthPresenter _authPresenter = AuthPresenter();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs Market & Salaries'),
        actions: [
          IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.account_circle), color: Colors.white,
              )
        ],
      ),

      body: const Center(
        child: Text('Home Screen'),
      ),
    );
  }
}