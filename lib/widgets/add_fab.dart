import "package:flutter/material.dart";

class AddFab extends StatelessWidget {
  final VoidCallback onPressed;
  final Object heroTag;

  const AddFab({required this.onPressed, required this.heroTag, super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed,
      child: const Icon(Icons.add),
    );
  }
}
