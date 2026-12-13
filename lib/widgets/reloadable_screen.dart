import 'package:flutter/material.dart';

class ReloadScreenNotifier extends ChangeNotifier {
  void reloadData() => notifyListeners();
}

// any stateful widget that extends reloadable_screen will refresh any time the screen is selected from the navigation bar
// this is useful if screens can edit each other
abstract class ReloadableScreen extends StatefulWidget {
  final ReloadScreenNotifier controller;
  ReloadableScreen({super.key, required this.controller});
}

abstract class ReloadableScreenState<T extends ReloadableScreen>
    extends State<ReloadableScreen> {
  /*@override
  void initState() {
    super.initState();
    widget.controller.addListener(_loadData);
    _loadData();
  }*/

  Future<void> _loadData();

  // might need to remove this if android emulator doesn't work
  /*@override
  void dispose() {
    widget.controller.removeListener(_loadData);
    super.dispose();
  }*/
}
