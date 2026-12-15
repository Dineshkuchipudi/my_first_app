import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account.dart';
import 'config.dart';
import 'greeting_screen.dart';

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
    'constituency': 'నియోజకవర్గం',
    'mandals': 'మండలాలు',
    'connected': 'VAB సర్వర్‌కు కనెక్ట్ అయింది',
    'connecting': 'సర్వర్‌కు కనెక్ట్ అవుతోంది…',
    'offline': 'సర్వర్‌కు కనెక్ట్ కాలేదు',
    'offline_hint': 'ఇంటర్నెట్ తనిఖీ చేసి యాప్‌ను మళ్లీ తెరవండి',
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
    'constituency': 'Constituency',
    'mandals': 'mandals',
    'connected': 'Connected to VAB server',
    'connecting': 'Connecting to server…',
    'offline': 'Not connected to server',
    'offline_hint': 'Check your internet and reopen the app',
  },
  'hi': {
    'language_name': 'हिंदी',
    'welcome': 'VAB में आपका स्वागत है',
    'tagline': 'वेमूरु निर्वाचन क्षेत्र के लोगों के लिए',
    'videos': 'वीडियो',
    'report': 'गाँव की समस्या बताएं',
    'calendar': 'कार्यक्रम',
    'register': 'पंजीकरण / लॉग इन',
    'choose_language': 'भाषा चुनें',
    'coming_soon': 'जल्द आ रहा है',
    'constituency': 'निर्वाचन क्षेत्र',
    'mandals': 'मंडल',
    'connected': 'VAB सर्वर से जुड़ा है',
    'connecting': 'सर्वर से जुड़ रहा है…',
    'offline': 'सर्वर से नहीं जुड़ा',
    'offline_hint': 'इंटरनेट जांचें और ऐप दोबारा खोलें',
  },
};

// ---------------------------------------------------------------------------
// The app starts here
// ---------------------------------------------------------------------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabasePublishableKey);
  final prefs = await SharedPreferences.getInstance();
  final savedLanguage = prefs.getString('language') ?? 'te'; // Telugu first
  runApp(VabApp(startLanguage: savedLanguage));
}

// Reads the launch constituency (Vemuru) and its number of mandals from Supabase.
Future<Map<String, dynamic>?> loadConstituency() {
  return Supabase.instance.client
      .from('constituencies')
      .select('name_te, name_en, name_hi, mandals(count)')
      .eq('code', launchConstituencyCode)
      .maybeSingle()
      .timeout(const Duration(seconds: 15));
}

class VabApp extends StatefulWidget {
  const VabApp({super.key, required this.startLanguage});

  final String startLanguage;

  @override
  State<VabApp> createState() => _VabAppState();
}

class _VabAppState extends State<VabApp> {
  late String language = widget.startLanguage;
  late final Future<Map<String, dynamic>?> constituency = loadConstituency();
  final navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<AuthState>? _authChanges;

  @override
  void initState() {
    super.initState();
    // Rebuild when someone logs in or out, so the account button updates.
    _authChanges = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      if (mounted) setState(() {});
    });
    // After the home screen appears, show today's greeting (if there is one).
    WidgetsBinding.instance.addPostFrameCallback((_) => showGreetingIfAny());
  }

  @override
  void dispose() {
    _authChanges?.cancel();
    super.dispose();
  }

  Future<void> showGreetingIfAny() async {
    final greeting = await loadActiveGreeting();
    final navigator = navigatorKey.currentState;
    if (greeting == null || navigator == null || !mounted) return;
    navigator.push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondary) =>
            GreetingScreen(greeting: greeting, language: language),
        transitionsBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<void> changeLanguage(String code) async {
    setState(() => language = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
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
      home: HomeScreen(
        language: language,
        onLanguageChanged: changeLanguage,
        constituency: constituency,
      ),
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
    required this.constituency,
  });

  final String language;
  final void Function(String) onLanguageChanged;
  final Future<Map<String, dynamic>?> constituency;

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
          const SizedBox(height: 16),
          ConstituencyCard(future: constituency, language: language, t: t),
          const SizedBox(height: 16),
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
            key: const Key('account-button'),
            onPressed: () => openAccount(context, language),
            style: FilledButton.styleFrom(
              backgroundColor: vabBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              Supabase.instance.client.auth.currentSession == null
                  ? t('register')
                  : at(language, 'my_profile'),
              style: const TextStyle(fontSize: 18),
            ),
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

// Shows the constituency loaded live from the VAB server (Supabase),
// or a grey "not connected" message if the phone is offline.
class ConstituencyCard extends StatelessWidget {
  const ConstituencyCard({
    super.key,
    required this.future,
    required this.language,
    required this.t,
  });

  final Future<Map<String, dynamic>?> future;
  final String language;
  final String Function(String) t;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: future,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final data = snapshot.data;

        IconData icon = Icons.cloud_off;
        Color color = Colors.grey.shade600;
        String title = t('offline');
        String subtitle = t('offline_hint');

        if (loading) {
          icon = Icons.cloud_sync;
          title = t('connecting');
          subtitle = '';
        } else if (!snapshot.hasError && data != null) {
          final name = (data['name_$language'] ?? data['name_en']).toString();
          final mandals = data['mandals'];
          final count = (mandals is List && mandals.isNotEmpty)
              ? (mandals.first as Map)['count']
              : 0;
          icon = Icons.cloud_done;
          color = Colors.green.shade700;
          title = '$name ${t('constituency')}';
          subtitle = '$count ${t('mandals')} · ${t('connected')}';
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: vabLightBlue, width: 2),
          ),
          child: Row(
            children: [
              const Icon(Icons.place, color: vabBlue, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: vabBlue,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(fontSize: 13, color: color)),
                    ],
                  ],
                ),
              ),
              Icon(icon, color: color),
            ],
          ),
        );
      },
    );
  }
}
