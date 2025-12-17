import 'package:flutter/material.dart';

class QuizDashboardPage extends StatelessWidget {
  const QuizDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daily Quiz")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.today, color: Colors.orange),
            title: const Text("Daily Quiz"),
            subtitle: const Text("Attempt today’s quiz"),
            onTap: () {
              Navigator.pushNamed(context, "/daily_quiz");
            },
          ),
          ListTile(
            leading: const Icon(Icons.library_books, color: Colors.green),
            title: const Text("Chapter-wise Quizzes"),
            subtitle: const Text("Practice by chapter"),
            onTap: () {
              Navigator.pushNamed(context, "/quiz");
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart, color: Colors.blue),
            title: const Text("Results"),
            subtitle: const Text("Check your quiz performance"),
            onTap: () {
              Navigator.pushNamed(context, "/result");
            },
          ),
        ],
      ),
    );
  }
}
