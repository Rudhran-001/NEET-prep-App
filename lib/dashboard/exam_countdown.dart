import 'package:flutter/material.dart';

class ExamCountdownPage extends StatelessWidget {
  const ExamCountdownPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Exam Countdown")),
      body: const Center(
        child: Text(
          "Exam countdown timer will appear here",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
