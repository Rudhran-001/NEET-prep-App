import 'package:flutter/material.dart';

class PhysicsPage extends StatelessWidget {
  const PhysicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Physics')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context); // Goes back to StudyPage
          },
          child: Text('Back to Study Page'),
        ),
      ),
    );
  }
}
