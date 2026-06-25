import 'package:flutter/material.dart';
import 'screens/study_screen.dart';
import 'screens/exam_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const DrivingExamApp());
}

class DrivingExamApp extends StatelessWidget {
  const DrivingExamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Driving Exam',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A5276),
          primary: const Color(0xFF1A5276),
          secondary: const Color(0xFFD4AC0D),
          surface: const Color(0xFFF8F9FA),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
          bodyMedium: TextStyle(fontSize: 16),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFF1A5276),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class CategoryItem {
  final String khTitle;
  final String enTitle;
  final String iconPath;
  final Color color;
  final Widget destination;

  CategoryItem({
    required this.khTitle,
    required this.enTitle,
    required this.iconPath,
    required this.color,
    required this.destination,
  });
}

class HomeScreen extends StatelessWidget {
  const  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      CategoryItem(
        khTitle: 'ទូទៅ',
        enTitle: 'General',
        iconPath: 'lib/Data/driving_rules_data/icon-general.png',
        color: const Color(0xFF1A5276),
        destination: const StudyScreen(title: 'ទូទៅ', jsonFile: 'general.json'),
      ),
      CategoryItem(
        khTitle: 'សង្គ្រោះបន្ទាន់',
        enTitle: 'Emergency',
        iconPath: 'lib/Data/driving_rules_data/icon-emergency.png',
        color: const Color(0xFFC0392B),
        destination: const StudyScreen(title: 'សង្គ្រោះបន្ទាន់', jsonFile: 'emergency.json'),
      ),
      CategoryItem(
        khTitle: 'បច្ចេកទេស',
        enTitle: 'Technique',
        iconPath: 'lib/Data/driving_rules_data/icon-technique.png',
        color: const Color(0xFF27AE60),
        destination: const StudyScreen(title: 'បច្ចេកទេស', jsonFile: 'technique.json'),
      ),
      CategoryItem(
        khTitle: 'ផ្លាកសញ្ញា',
        enTitle: 'Signs',
        iconPath: 'lib/Data/driving_rules_data/icon-sign.png',
        color: const Color(0xFFD4AC0D),
        destination: const StudyScreen(title: 'ផ្លាកសញ្ញា', jsonFile: 'sign.json'),
      ),
      CategoryItem(
        khTitle: 'អាទិភាព',
        enTitle: 'Priority',
        iconPath: 'lib/Data/driving_rules_data/icon-priority.png',
        color: const Color(0xFF8E44AD),
        destination: const StudyScreen(title: 'អាទិភាព', jsonFile: 'priority.json'),
      ),
      CategoryItem(
        khTitle: 'ប្រលង',
        enTitle: 'Exam',
        iconPath: 'lib/Data/driving_rules_data/icon-exam.png',
        color: const Color(0xFF2C3E50),
        destination: const ExamScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = categories[index];
                  return ModernCard(
                    item: item,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.destination),
                    ),
                  );
                },
                childCount: categories.length,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          NotificationService.showNotification(
            title: 'សាកល្បងការជូនដំណឹង',
            body: 'នេះគឺជាការសាកល្បងការជូនដំណឹងពីកម្មវិធីប្រលងបើកបរ។',
          );
        },
        backgroundColor: const Color(0xFF1A5276),
        child: const Icon(Icons.notifications_active, color: Colors.white),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 240.0,
      floating: false,
      pinned: false,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'ច្បាប់ចរាចរណ៍',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [Shadow(blurRadius: 10, color: Colors.black45, offset: Offset(1, 1))],
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A5276), Color(0xFF2E86C1)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                bottom: -20,
                child: Icon(Icons.directions_car, size: 220, color: Colors.white.withValues(alpha: 0.1)),
              ),
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.drive_eta_rounded, size: 70, color: Colors.white),
                    SizedBox(height: 10),
                    Text(
                      'កម្ពុជា - Driving Exam',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ModernCard extends StatelessWidget {
  final CategoryItem item;
  final VoidCallback onTap;

  const ModernCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: item.color.withValues(alpha: 0.12),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    item.iconPath,
                    height: 40,
                    width: 40,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.image_not_supported, size: 40, color: item.color),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item.khTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                Text(
                  item.enTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
