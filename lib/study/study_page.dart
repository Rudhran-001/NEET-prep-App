import 'package:flutter/material.dart';
import 'biology_page.dart'; // Make sure to create this file
import 'physics_page.dart'; // Make sure to create this file
import 'chemistry_page.dart'; // Make sure to create this file

class StudyPage extends StatelessWidget {
  const StudyPage({super.key});

  final List<String> subjects = const ["Biology", "Physics", "Chemistry"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Study Material")),
      body: ListView.builder(
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.book, color: Colors.deepPurple),
              title: Text(subject),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigate to the respective page based on the subject
                if (subject == "Biology") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  BiologyPage()),
                  );
                } else if (subject == "Physics") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  PhysicsPage()),
                  );
                } else if (subject == "Chemistry") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  ChemistryPage()),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}