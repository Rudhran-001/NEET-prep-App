import 'package:flutter/material.dart';

class StudyDashboardPage extends StatelessWidget {
  const StudyDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Study Material")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.book, color: Colors.deepPurple),
            title: const Text("Subjects"),
            subtitle: const Text("Browse subjects and chapters"),
            onTap: () {
              Navigator.pushNamed(context, "/study"); // Goes to subject list
            },
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: const Text("PDF Notes"),
            subtitle: const Text("Access study notes and resources"),
            onTap: () {
              // Later: Implement PDF viewer
            },
          ),
          ListTile(
            leading: const Icon(Icons.video_library, color: Colors.blue),
            title: const Text("Video Lectures"),
            subtitle: const Text("Watch topic-wise video lessons"),
            onTap: () {
              // Later: Implement Video player
            },
          ),
        ],
      ),
    );
  }
}
