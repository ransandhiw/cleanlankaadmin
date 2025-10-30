import 'package:flutter/material.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    // This screen will now be rendered *within* AdminScaffold's body,
    // so it doesn't need its own Scaffold or AppBar.
    return Center(
      child: Text(
        '$title Screen',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.grey),
      ),
    );
  }
}