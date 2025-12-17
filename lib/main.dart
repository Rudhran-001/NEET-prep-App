import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import pages
import 'auth/login_page.dart';
import 'dashboard/dashboard_page.dart';
import 'study/study_page.dart';
import 'quiz/daily_quiz_page.dart';
import 'profile/settings_page.dart';
import 'dashboard/progress_overview.dart';
import 'dashboard/exam_countdown.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp()); // removed const
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // removed const constructor

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEET Prep App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: AuthWrapper(),

      // ✅ Register named routes
      routes: {
        "/study": (context) => StudyPage(),
        "/quiz": (context) => DailyQuizPage(),
        "/progress": (context) => ProgressOverviewPage(),
        "/countdown": (context) => ExamCountdownPage(),
      },
    );
  }
}

/// Wrapper to decide: Login Page OR Main App
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key}); // removed const

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return MainNavigation(); // Logged in → Dashboard
        }
        return LoginPage(); // Not logged in → Login Page
      },
    );
  }
}

/// Bottom Navigation (Migii-style)
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key}); // removed const

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    DashboardPage(),
    StudyPage(),
    DailyQuizPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "Study"),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: "Quiz"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}
