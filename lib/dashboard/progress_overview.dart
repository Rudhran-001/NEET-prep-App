import 'package:flutter/material.dart';

class ProgressOverviewPage extends StatelessWidget {
  const ProgressOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Progress Overview")),
      body: const Center(
        child: Text(
          "Progress details will be shown here",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
