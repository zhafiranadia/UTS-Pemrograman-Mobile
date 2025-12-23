import 'package:flutter/material.dart';
import 'feedback_form_page.dart';
import 'feedback_list_page.dart';
import 'about_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isDarkMode = false;

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  void _navigateWithAnimation(BuildContext context, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDarkMode ? ThemeData.dark() : ThemeData.light();

    return Theme(
      data: theme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Campus Feedback',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            Row(
              children: [
                const Icon(Icons.light_mode_outlined),
                Switch(
                  value: _isDarkMode,
                  onChanged: _toggleDarkMode,
                  activeColor: Colors.amber,
                ),
                const Icon(Icons.dark_mode_outlined),
                const SizedBox(width: 12),
              ],
            ),
          ],
        ),
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isDarkMode
                  ? [Colors.black87, Colors.black]
                  : [const Color(0xFFDAE2F8), const Color(0xFFD6A4A4)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Hero(
                      tag: 'logo',
                      child: Image.asset(
                        'assets/flutter_logo.png',
                        width: 120,
                        color: _isDarkMode ? Colors.blue[200] : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Selamat Datang di Aplikasi\nFeedback Mahasiswa UIN STS Jambi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color:
                        _isDarkMode ? Colors.white70 : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // 🔹 Tombol Isi Feedback (Biru → Ungu)
                    _buildMenuButton(
                      context,
                      icon: Icons.feedback_outlined,
                      text: 'Isi Feedback',
                      gradientColors: const [
                        Color(0xFF0072FF),
                        Color(0xFF8E2DE2),
                      ],
                      onTap: () => _navigateWithAnimation(
                          context, const FeedbackFormPage()),
                    ),
                    const SizedBox(height: 16),

                    // 🔹 Tombol Daftar Feedback (Hijau → Lime)
                    _buildMenuButton(
                      context,
                      icon: Icons.list_alt_outlined,
                      text: 'Daftar Feedback',
                      gradientColors: const [
                        Color(0xFF00B09B),
                        Color(0xFF96C93D),
                      ],
                      onTap: () => _navigateWithAnimation(
                          context, const FeedbackListPage()),
                    ),
                    const SizedBox(height: 16),

                    // 🔹 Tombol Tentang Aplikasi (Ungu pink → Coral)
                    _buildMenuButton(
                      context,
                      icon: Icons.info_outline,
                      text: 'Tentang Aplikasi',
                      gradientColors: const [
                        Color(0xFFEE0979),
                        Color(0xFFFF6A00),
                      ],
                      onTap: () =>
                          _navigateWithAnimation(context, const AboutPage()),
                    ),
                    const SizedBox(height: 40),

                    Text(
                      '© 2025 UIN STS Jambi',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isDarkMode
                            ? Colors.white54
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Widget tombol dengan gradasi menarik dan bayangan halus
  Widget _buildMenuButton(
      BuildContext context, {
        required IconData icon,
        required String text,
        required List<Color> gradientColors,
        required VoidCallback onTap,
      }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          splashColor: Colors.white.withOpacity(0.2),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
