import 'package:flutter/material.dart';
import 'dashboard_card.dart';
import '../profile/settings_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// --- 1. Custom AppBar ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Hi, Rudhran 👋",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                    child: const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage("assets/profile.jpg"), // replace with networkImage from Firebase later
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              /// --- 2. Progress Overview Card ---
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Progress Overview",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: const [
                          Column(
                            children: [
                              Text("12",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              Text("Quizzes Taken"),
                            ],
                          ),
                          Column(
                            children: [
                              Text("78%",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepPurple)),
                              Text("Avg. Score"),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/study");
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                          ),
                          child: const Text("Continue Learning"),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              /// --- 3. Quick Actions Grid ---
              const Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  DashboardCard(
                    icon: Icons.menu_book,
                    title: "Study",
                    color: Colors.deepPurple,
                    onTap: () => Navigator.pushNamed(context, "/study"),
                  ),
                  DashboardCard(
                    icon: Icons.quiz,
                    title: "Quiz",
                    color: Colors.orange,
                    onTap: () => Navigator.pushNamed(context, "/quiz"),
                  ),
                  DashboardCard(
                    icon: Icons.show_chart,
                    title: "Progress",
                    color: Colors.green,
                    onTap: () => Navigator.pushNamed(context, "/progress"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
