import 'package:flutter/material.dart';

class ChemistryPage extends StatelessWidget {
  const ChemistryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chemistry')),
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
