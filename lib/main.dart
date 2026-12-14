import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// VAB colours: blue and white
// ---------------------------------------------------------------------------
const Color vabBlue = Color(0xFF0D47A1);
const Color vabLightBlue = Color(0xFFE3F2FD);

// ---------------------------------------------------------------------------
// Every word the app shows, in 3 languages.
// 'te' = Telugu (the default), 'en' = English, 'hi' = Hindi.
// To change any text in the app, change it here.
// ---------------------------------------------------------------------------
const Map<String, Map<String, String>> texts = {
  'te': {
    'language_name': 'తెలుగు',
    'welcome': 'VAB కి స్వాగతం',
    'tagline': 'వేమూరు నియోజకవర్గ ప్రజల కోసం',
    'videos': 'వీడియోలు',
    'report': 'గ్రామ సమస్యను తెలపండి',
    'calendar': 'కార్యక్రమాలు',
    'register': 'నమోదు / లాగిన్',
    'choose_language': 'భాషను ఎంచుకోండి',
    'coming_soon': 'త్వరలో వస్తుంది',
  },
  'en': {
    'language_name': 'English',
    'welcome': 'Welcome to VAB',
    'tagline': 'For the people of Vemuru Constituency',
    'videos': 'Videos',
    'report': 'Report a village problem',
    'calendar': 'Programmes',
    'register': 'Register / Log in',
    'choose_language': 'Choose language',
    'coming_soon': 'Coming soon',
  },
  'hi': {
    'language_name': 'हिंदी',
    'welcome': 'VAB में आपका स्वागत है',
    'tagline': 'वेमुरु निर्वाचन क्षेत्र के लोगों के लिए',
    'videos': 'वीडियो',
    'report': 'गाँव की समस्या बताएं',
    'calendar': 'कार्यक्रम',
    'register': 'पंजीकरण / लॉग इन',
    'choose_language': 'भाषा चुनें',
    'coming_soon': 'जल्द आ रहा है',
  },
};

// ---------------------------------------------------------------------------
// The app starts here
// ---------------------------------------------------------------------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedLanguage = prefs.getString('language') ?? 'te'; // Telugu first
  runApp(VabApp(startLanguage: savedLanguage));
}

class VabApp extends StatefulWidget {
  const VabApp({super.key, required this.startLanguage});

  final String startLanguage;

  @override
  State<VabApp> createState() => _VabAppState();
}

class _VabAppState extends State<VabApp> {
  late String language = widget.startLanguage;

  Future<void> changeLanguage(String code) async {
    setState(() => language = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VAB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: vabBlue,
          primary: vabBlue,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomeScreen(language: language, onLanguageChanged: changeLanguage),
    );
  }
}

// ---------------------------------------------------------------------------
// Home screen: welcome card, 3 menu buttons and a Register button
// ---------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final String language;
  final void Function(String) onLanguageChanged;

  // Looks up a word in the current language (falls back to English).
  String t(String key) => texts[language]?[key] ?? texts['en']?[key] ?? key;

  void showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t('coming_soon'))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: vabBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'VAB',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.translate),
            tooltip: t('choose_language'),
            onSelected: onLanguageChanged,
            itemBuilder: (context) => [
              for (final code in ['te', 'en', 'hi'])
                CheckedPopupMenuItem<String>(
                  value: code,
                  checked: code == language,
                  child: Text(texts[code]!['language_name']!),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: vabLightBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(Icons.location_city, size: 56, color: vabBlue),
                const SizedBox(height: 12),
                Text(
                  t('welcome'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: vabBlue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t('tagline'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          MenuTile(
            icon: Icons.play_circle_fill,
            label: t('videos'),
            onTap: () => showComingSoon(context),
          ),
          MenuTile(
            icon: Icons.report_problem,
            label: t('report'),
            onTap: () => showComingSoon(context),
          ),
          MenuTile(
            icon: Icons.calendar_month,
            label: t('calendar'),
            onTap: () => showComingSoon(context),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => showComingSoon(context),
            style: FilledButton.styleFrom(
              backgroundColor: vabBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(t('register'), style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}

// One white button with a blue border, used for Videos / Report / Programmes
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: vabBlue, width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: vabBlue, size: 32),
        title: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right, color: vabBlue),
        onTap: onTap,
      ),
    );
  }
}
