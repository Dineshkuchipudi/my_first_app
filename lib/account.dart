import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'greeting_screen.dart';

// ---------------------------------------------------------------------------
// VAB accounts: Log in, Register (Gmail -> OTP -> password -> name + phone),
// Forgot password, My profile and role badges.
// ---------------------------------------------------------------------------

const Color _blue = Color(0xFF0D47A1);
const Color _lightBlue = Color(0xFFE3F2FD);
const Color _gold = Color(0xFFFFC94A);
const Color _deepGold = Color(0xFFB8860B);

SupabaseClient get _db => Supabase.instance.client;

// Every word on the account screens, in 3 languages.
const Map<String, Map<String, String>> accountTexts = {
  'te': {
    'login_title': 'లాగిన్',
    'register_title': 'నమోదు',
    'reset_title': 'పాస్‌వర్డ్ మార్చండి',
    'email': 'Gmail / ఇమెయిల్',
    'password': 'పాస్‌వర్డ్',
    'login_button': 'లాగిన్ అవ్వండి',
    'forgot': 'పాస్‌వర్డ్ మర్చిపోయారా?',
    'new_here': 'కొత్తవారా? నమోదు చేసుకోండి',
    'step': 'దశ {n} / 4',
    'email_intro': 'మీ Gmail కి 6 అంకెల కోడ్ పంపుతాము.',
    'send_code': 'కోడ్ పంపండి',
    'code_sent': '{email} కి కోడ్ పంపాము. మీ ఇన్‌బాక్స్ చూడండి.',
    'enter_code': 'కోడ్',
    'verify': 'నిర్ధారించండి',
    'resend': 'కోడ్ మళ్లీ పంపండి',
    'change_email': 'ఇమెయిల్ మార్చండి',
    'create_password': 'పాస్‌వర్డ్ సృష్టించండి',
    'new_password': 'కొత్త పాస్‌వర్డ్',
    'confirm_password': 'పాస్‌వర్డ్ మళ్లీ',
    'password_rule': 'కనీసం 8 అక్షరాలు, అందులో ఒక అంకె ఉండాలి',
    'save_password': 'పాస్‌వర్డ్ సేవ్ చేయండి',
    'your_details': 'మీ వివరాలు',
    'full_name': 'పూర్తి పేరు',
    'phone': 'మొబైల్ నంబర్',
    'country': 'దేశం',
    'phone_private': 'మీ నంబర్ VAB అడ్మిన్లు మరియు నాయకుడికి మాత్రమే కనిపిస్తుంది.',
    'finish': 'నమోదు పూర్తి చేయండి',
    'registered': 'నమోదు పూర్తయింది!',
    'password_changed': 'పాస్‌వర్డ్ మార్చబడింది!',
    'your_vab_id': 'మీ VAB ID',
    'go_home': 'హోమ్‌కి వెళ్ళండి',
    'my_profile': 'నా ప్రొఫైల్',
    'logout': 'లాగ్ అవుట్',
    'preview_greeting': 'శుభాకాంక్షల ప్రివ్యూ (అడ్మిన్లకు మాత్రమే)',
    'no_greeting': 'ప్రస్తుతం ఎలాంటి శుభాకాంక్షలు లేవు',
    'constituency': 'నియోజకవర్గం',
    'role_public': 'ప్రజా సభ్యుడు',
    'role_representative': 'ప్రతినిధి',
    'role_admin': 'అడ్మిన్',
    'role_owner': 'యజమాని',
    'role_leader': 'నాయకుడు',
    'err_email': 'సరైన ఇమెయిల్ ఇవ్వండి',
    'err_code': 'కోడ్ తప్పు లేదా గడువు ముగిసింది',
    'err_password_match': 'రెండు పాస్‌వర్డ్‌లు ఒకేలా లేవు',
    'err_login': 'ఇమెయిల్ లేదా పాస్‌వర్డ్ తప్పు',
    'err_name': 'మీ పేరు ఇవ్వండి (2–60 అక్షరాలు)',
    'err_reserved_name': 'ఈ పేరు VAB అధికారులకు మాత్రమే',
    'err_phone': 'సరైన మొబైల్ నంబర్ ఇవ్వండి',
    'err_too_many': 'చాలా ప్రయత్నాలు. కొద్దిసేపు ఆగి మళ్లీ ప్రయత్నించండి',
    'err_email_not_allowed': 'ఈ ఇమెయిల్‌కి ఇంకా కోడ్ పంపలేము. VAB అడ్మిన్‌ను సంప్రదించండి',
    'err_no_account': 'ఈ ఇమెయిల్‌తో ఖాతా లేదు',
    'err_generic': 'ఏదో తప్పు జరిగింది. మళ్లీ ప్రయత్నించండి',
    'choose_vab_id': 'మీ VAB ID ఎంచుకోండి',
    'auto_number': 'ఆటోమేటిక్ నంబర్',
    'auto_number_hint': 'ఉదా: VAB-000123',
    'own_name': 'నా స్వంత పేరు',
    'own_name_hint': 'ఉదా: VAB-RAVI (3–20 ఇంగ్లీష్ అక్షరాలు లేదా అంకెలు)',
    'vab_id_label': 'VAB ID పేరు',
    'err_vab_id_taken': 'ఈ VAB ID ఇప్పటికే తీసుకోబడింది. వేరేది ప్రయత్నించండి (ఉదా: RAVI2)',
    'err_vab_id_invalid': 'ఇంగ్లీష్ అక్షరంతో మొదలయ్యే 3–20 అక్షరాలు లేదా అంకెలు ఇవ్వండి',
    'err_reserved_vab_id': 'ఈ VAB ID అధికారులకు మాత్రమే',
  },
  'en': {
    'login_title': 'Log in',
    'register_title': 'Register',
    'reset_title': 'Reset password',
    'email': 'Gmail / email',
    'password': 'Password',
    'login_button': 'Log in',
    'forgot': 'Forgot password?',
    'new_here': 'New to VAB? Register',
    'step': 'Step {n} of 4',
    'email_intro': "We'll send a 6-digit code to your Gmail.",
    'send_code': 'Send code',
    'code_sent': 'We sent a code to {email}. Check your inbox.',
    'enter_code': 'Code',
    'verify': 'Verify',
    'resend': 'Resend code',
    'change_email': 'Change email',
    'create_password': 'Create a password',
    'new_password': 'New password',
    'confirm_password': 'Confirm password',
    'password_rule': 'At least 8 characters, including a number',
    'save_password': 'Save password',
    'your_details': 'Your details',
    'full_name': 'Full name',
    'phone': 'Mobile number',
    'country': 'Country',
    'phone_private': 'Only VAB admins and the leader can see your number.',
    'finish': 'Finish registration',
    'registered': "You're registered!",
    'password_changed': 'Password changed!',
    'your_vab_id': 'Your VAB ID',
    'go_home': 'Go to home',
    'my_profile': 'My profile',
    'logout': 'Log out',
    'preview_greeting': 'Preview greeting (admins only)',
    'no_greeting': 'There is no greeting set up',
    'constituency': 'Constituency',
    'role_public': 'Public member',
    'role_representative': 'Representative',
    'role_admin': 'Admin',
    'role_owner': 'Owner',
    'role_leader': 'Leader',
    'err_email': 'Enter a valid email',
    'err_code': 'The code is wrong or has expired',
    'err_password_match': "The passwords don't match",
    'err_login': 'Wrong email or password',
    'err_name': 'Enter your name (2–60 characters)',
    'err_reserved_name': 'This name is reserved for VAB officials',
    'err_phone': 'Enter a valid mobile number',
    'err_too_many': 'Too many tries. Wait a little and try again',
    'err_email_not_allowed': "We can't send codes to this email yet. Contact the VAB admin",
    'err_no_account': 'No account with this email',
    'err_generic': 'Something went wrong. Try again',
    'choose_vab_id': 'Choose your VAB ID',
    'auto_number': 'Automatic number',
    'auto_number_hint': 'For example VAB-000123',
    'own_name': 'My own name',
    'own_name_hint': 'For example VAB-RAVI (3–20 English letters or numbers)',
    'vab_id_label': 'VAB ID name',
    'err_vab_id_taken': 'This VAB ID is taken. Try another (for example RAVI2)',
    'err_vab_id_invalid': 'Use 3–20 English letters or numbers, starting with a letter',
    'err_reserved_vab_id': 'This VAB ID is reserved for VAB officials',
  },
  'hi': {
    'login_title': 'लॉग इन',
    'register_title': 'पंजीकरण',
    'reset_title': 'पासवर्ड बदलें',
    'email': 'Gmail / ईमेल',
    'password': 'पासवर्ड',
    'login_button': 'लॉग इन करें',
    'forgot': 'पासवर्ड भूल गए?',
    'new_here': 'VAB पर नए हैं? पंजीकरण करें',
    'step': 'चरण {n} / 4',
    'email_intro': 'हम आपके Gmail पर 6 अंकों का कोड भेजेंगे।',
    'send_code': 'कोड भेजें',
    'code_sent': '{email} पर कोड भेजा गया है। अपना इनबॉक्स देखें।',
    'enter_code': 'कोड',
    'verify': 'पुष्टि करें',
    'resend': 'कोड फिर से भेजें',
    'change_email': 'ईमेल बदलें',
    'create_password': 'पासवर्ड बनाएं',
    'new_password': 'नया पासवर्ड',
    'confirm_password': 'पासवर्ड दोबारा',
    'password_rule': 'कम से कम 8 अक्षर, जिसमें एक अंक हो',
    'save_password': 'पासवर्ड सहेजें',
    'your_details': 'आपका विवरण',
    'full_name': 'पूरा नाम',
    'phone': 'मोबाइल नंबर',
    'country': 'देश',
    'phone_private': 'आपका नंबर केवल VAB एडमिन और नेता देख सकते हैं।',
    'finish': 'पंजीकरण पूरा करें',
    'registered': 'पंजीकरण पूरा हुआ!',
    'password_changed': 'पासवर्ड बदल गया!',
    'your_vab_id': 'आपकी VAB ID',
    'go_home': 'होम पर जाएं',
    'my_profile': 'मेरी प्रोफ़ाइल',
    'logout': 'लॉग आउट',
    'preview_greeting': 'शुभकामना पूर्वावलोकन (केवल एडमिन)',
    'no_greeting': 'अभी कोई शुभकामना नहीं है',
    'constituency': 'निर्वाचन क्षेत्र',
    'role_public': 'सार्वजनिक सदस्य',
    'role_representative': 'प्रतिनिधि',
    'role_admin': 'एडमिन',
    'role_owner': 'मालिक',
    'role_leader': 'नेता',
    'err_email': 'सही ईमेल दर्ज करें',
    'err_code': 'कोड गलत है या समाप्त हो गया',
    'err_password_match': 'दोनों पासवर्ड मेल नहीं खाते',
    'err_login': 'ईमेल या पासवर्ड गलत है',
    'err_name': 'अपना नाम दर्ज करें (2–60 अक्षर)',
    'err_reserved_name': 'यह नाम केवल VAB अधिकारियों के लिए है',
    'err_phone': 'सही मोबाइल नंबर दर्ज करें',
    'err_too_many': 'बहुत अधिक प्रयास। थोड़ी देर बाद फिर कोशिश करें',
    'err_email_not_allowed': 'इस ईमेल पर अभी कोड नहीं भेज सकते। VAB एडमिन से संपर्क करें',
    'err_no_account': 'इस ईमेल से कोई खाता नहीं है',
    'err_generic': 'कुछ गलत हो गया। फिर कोशिश करें',
    'choose_vab_id': 'अपनी VAB ID चुनें',
    'auto_number': 'स्वचालित नंबर',
    'auto_number_hint': 'उदाहरण: VAB-000123',
    'own_name': 'मेरा अपना नाम',
    'own_name_hint': 'उदाहरण: VAB-RAVI (3–20 अंग्रेज़ी अक्षर या अंक)',
    'vab_id_label': 'VAB ID नाम',
    'err_vab_id_taken': 'यह VAB ID पहले से ली जा चुकी है। कोई और आज़माएं (जैसे RAVI2)',
    'err_vab_id_invalid': 'अक्षर से शुरू होने वाले 3–20 अंग्रेज़ी अक्षर या अंक लिखें',
    'err_reserved_vab_id': 'यह VAB ID केवल VAB अधिकारियों के लिए है',
  },
};

String at(String language, String key, [Map<String, String> fill = const {}]) {
  var text = accountTexts[language]?[key] ?? accountTexts['en']?[key] ?? key;
  fill.forEach((k, v) => text = text.replaceAll('{$k}', v));
  return text;
}

// Turns any error into one of the friendly messages above.
String errorKey(Object error) {
  if (error is AuthException) {
    final code = (error.code ?? '').toLowerCase();
    final msg = error.message.toLowerCase();
    if (code.contains('rate_limit') || error.statusCode == '429' ||
        msg.contains('rate limit') || msg.contains('security purposes')) {
      return 'err_too_many';
    }
    if (code == 'email_address_not_authorized' || msg.contains('not authorized')) {
      return 'err_email_not_allowed';
    }
    if (code == 'otp_expired' || code == 'invalid_otp' || msg.contains('expired') ||
        msg.contains('token')) {
      return 'err_code';
    }
    if (code == 'invalid_credentials' || msg.contains('invalid login')) return 'err_login';
    if (code == 'otp_disabled' || msg.contains('signups not allowed')) return 'err_no_account';
    if (code == 'weak_password') return 'password_rule';
  }
  if (error is PostgrestException) {
    final msg = error.message;
    if (msg.contains('reserved_vab_id')) return 'err_reserved_vab_id';
    if (msg.contains('invalid_vab_id')) return 'err_vab_id_invalid';
    if (msg.contains('reserved_name')) return 'err_reserved_name';
    if (error.code == '23505' && msg.contains('vab_id')) return 'err_vab_id_taken';
  }
  return 'err_generic';
}

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool passwordIsStrong(String p) => p.length >= 8 && RegExp(r'[0-9]').hasMatch(p);

// Countries people can pick next to the phone box (India first).
const List<(String, String)> phoneCountries = [
  ('+91', 'India'),
  ('+44', 'UK'),
  ('+1', 'USA / Canada'),
  ('+971', 'UAE'),
  ('+966', 'Saudi Arabia'),
  ('+974', 'Qatar'),
  ('+965', 'Kuwait'),
  ('+968', 'Oman'),
  ('+973', 'Bahrain'),
  ('+65', 'Singapore'),
  ('+60', 'Malaysia'),
  ('+61', 'Australia'),
  ('+64', 'New Zealand'),
  ('+353', 'Ireland'),
  ('+49', 'Germany'),
];

// Builds a full international number from the chosen country and what was typed.
// "+91" + "98765 43210" -> "+919876543210"; "+44" + "07816 042464" -> "+447816042464".
// If the person typed a number starting with "+", that is used as it is.
String? phoneWithCountry(String countryCode, String input) {
  final typed = input.replaceAll(RegExp(r'[\s\-()]'), '');
  if (typed.startsWith('+')) {
    return RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(typed) ? typed : null;
  }
  var digits = typed.replaceAll(RegExp(r'[^0-9]'), '');
  digits = digits.replaceFirst(RegExp(r'^0+'), '');
  if (countryCode == '+91') {
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(digits) ? '+91$digits' : null;
  }
  final full = '$countryCode$digits';
  return RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(full) && digits.length >= 6 ? full : null;
}


// The signed-in person's profile, or null if they haven't finished registering.
Future<Map<String, dynamic>?> loadMyProfile() async {
  final user = _db.auth.currentUser;
  if (user == null) return null;
  return _db
      .from('profiles')
      .select('vab_id, full_name, role, is_leader, status, preferred_language, '
          'constituencies(name_te, name_en, name_hi), private_contacts(phone)')
      .eq('id', user.id)
      .maybeSingle();
}

// Opens the right screen for the account button on the home screen.
Future<void> openAccount(BuildContext context, String language) async {
  final navigator = Navigator.of(context);
  if (_db.auth.currentSession == null) {
    await navigator.push(MaterialPageRoute<void>(builder: (_) => LoginScreen(language: language)));
    return;
  }
  Map<String, dynamic>? profile;
  try {
    profile = await loadMyProfile();
  } catch (_) {}
  if (profile == null) {
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => EmailCodeFlow(language: language, mode: FlowMode.register, startAtDetails: true),
    ));
  } else {
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(language: language, initialProfile: profile),
    ));
  }
}

// ---------------------------------------------------------------------------
// Shared look
// ---------------------------------------------------------------------------
PreferredSizeWidget _appBar(String title) => AppBar(
      backgroundColor: _blue,
      foregroundColor: Colors.white,
      title: Text(title),
    );

InputDecoration _field(String label, {IconData? icon, String? helper}) => InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 2,
      prefixIcon: icon == null ? null : Icon(icon, color: _blue),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _blue, width: 2),
      ),
    );

class _BlueButton extends StatelessWidget {
  const _BlueButton({required this.label, required this.busy, required this.onPressed, this.buttonKey});

  final String label;
  final bool busy;
  final VoidCallback onPressed;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: buttonKey,
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: busy
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
          : Text(label, style: const TextStyle(fontSize: 17)),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    super.key,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: _blue,
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text!, style: TextStyle(color: Colors.red.shade700, fontSize: 14))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Log in
// ---------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.language});

  final String language;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  String t(String key) => at(widget.language, key);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _email.text.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _error = t('err_email'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _db.auth.signInWithPassword(email: email, password: _password.text);
      final profile = await loadMyProfile();
      if (!mounted) return;
      if (profile == null) {
        await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => EmailCodeFlow(language: widget.language, mode: FlowMode.register, startAtDetails: true),
        ));
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = t(errorKey(e)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(FlowMode mode) {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => EmailCodeFlow(language: widget.language, mode: mode),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('login-screen'),
      appBar: _appBar(t('login_title')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.account_circle, size: 72, color: _blue),
          const SizedBox(height: 24),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: _field(t('email'), icon: Icons.mail_outline),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: _hidePassword,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _login(),
            decoration: _field(t('password'), icon: Icons.lock_outline).copyWith(
              suffixIcon: IconButton(
                icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
              ),
            ),
          ),
          _ErrorText(_error),
          const SizedBox(height: 24),
          _BlueButton(label: t('login_button'), busy: _busy, onPressed: _login),
          const SizedBox(height: 8),
          TextButton(onPressed: () => _open(FlowMode.reset), child: Text(t('forgot'))),
          const Divider(height: 32),
          OutlinedButton(
            key: const Key('open-register'),
            onPressed: () => _open(FlowMode.register),
            style: OutlinedButton.styleFrom(
              foregroundColor: _blue,
              side: const BorderSide(color: _blue, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(t('new_here'), style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Register / Forgot password: email -> code -> password -> details -> done
// ---------------------------------------------------------------------------
enum FlowMode { register, reset }

class EmailCodeFlow extends StatefulWidget {
  const EmailCodeFlow({
    super.key,
    required this.language,
    required this.mode,
    this.startAtDetails = false,
    this.debugStep,
    this.debugVabId,
  });

  final String language;
  final FlowMode mode;
  final bool startAtDetails;
  // Only used by the screenshot test.
  final int? debugStep;
  final String? debugVabId;

  @override
  State<EmailCodeFlow> createState() => _EmailCodeFlowState();
}

class _EmailCodeFlowState extends State<EmailCodeFlow> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _handle = TextEditingController();
  bool _ownName = false;
  String _countryCode = '+91';

  late int _step = widget.debugStep ?? (widget.startAtDetails ? 3 : 0);
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;
  String? _vabId;

  String t(String key, [Map<String, String> fill = const {}]) => at(widget.language, key, fill);

  @override
  void initState() {
    super.initState();
    _vabId = widget.debugVabId;
  }

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm, _name, _phone, _handle]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = t(errorKey(e)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    final email = _email.text.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _error = t('err_email'));
      return;
    }
    await _run(() async {
      await _db.auth.signInWithOtp(
        email: email,
        shouldCreateUser: widget.mode == FlowMode.register,
      );
      setState(() => _step = 1);
    });
  }

  Future<void> _verify() async {
    final code = _code.text.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^[0-9]{6,10}$').hasMatch(code)) {
      setState(() => _error = t('err_code'));
      return;
    }
    await _run(() async {
      await _db.auth.verifyOTP(
        type: OtpType.email,
        email: _email.text.trim().toLowerCase(),
        token: code,
      );
      setState(() => _step = 2);
    });
  }

  Future<void> _savePassword() async {
    if (!passwordIsStrong(_password.text)) {
      setState(() => _error = t('password_rule'));
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = t('err_password_match'));
      return;
    }
    await _run(() async {
      try {
        await _db.auth.updateUser(UserAttributes(password: _password.text));
      } on AuthException catch (e) {
        // Re-using the same password is fine.
        if (e.code != 'same_password') rethrow;
      }
      final profile = await loadMyProfile();
      setState(() {
        if (profile == null) {
          _step = 3;
        } else {
          _vabId = profile['vab_id'] as String?;
          _step = 4;
        }
      });
    });
  }

  Future<void> _finish() async {
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2 || name.length > 60) {
      setState(() => _error = t('err_name'));
      return;
    }
    final phone = phoneWithCountry(_countryCode, _phone.text);
    if (phone == null) {
      setState(() => _error = t('err_phone'));
      return;
    }
    final handle = _handle.text.trim().toUpperCase();
    if (_ownName && !RegExp(r'^[A-Z][A-Z0-9]{2,19}$').hasMatch(handle)) {
      setState(() => _error = t('err_vab_id_invalid'));
      return;
    }
    await _run(() async {
      final user = _db.auth.currentUser!;
      final constituency = await _db
          .from('constituencies')
          .select('id')
          .eq('code', launchConstituencyCode)
          .single();
      // If an earlier try already created the profile, don't create it twice;
      // just save the phone number and show the VAB ID.
      final existing = await loadMyProfile();
      String? vabId = existing?['vab_id'] as String?;
      if (existing == null) {
        final created = await _db
            .from('profiles')
            .insert({
              'id': user.id,
              'full_name': name,
              'constituency_id': constituency['id'],
              'preferred_language': widget.language,
              if (_ownName) 'chosen_name': handle,
            })
            .select('vab_id')
            .single();
        vabId = created['vab_id'] as String?;
      }
      await _db.from('private_contacts').upsert({'user_id': user.id, 'phone': phone});
      setState(() {
        _vabId = vabId;
        _step = 4;
      });
    });
  }

  Widget _stepLabel(int n) => Text(
        t('step', {'n': '$n'}),
        style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
      );

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 20),
        child: Text(text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _blue)),
      );

  List<Widget> _emailStep() => [
        _stepLabel(1),
        _heading(t(widget.mode == FlowMode.register ? 'register_title' : 'reset_title')),
        Text(t('email_intro'), style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _sendCode(),
          decoration: _field(t('email'), icon: Icons.mail_outline),
        ),
        _ErrorText(_error),
        const SizedBox(height: 24),
        _BlueButton(label: t('send_code'), busy: _busy, onPressed: _sendCode, buttonKey: const Key('send-code')),
      ];

  List<Widget> _codeStep() => [
        _stepLabel(2),
        _heading(t('enter_code')),
        Text(t('code_sent', {'email': _email.text.trim()}), style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        TextField(
          controller: _code,
          keyboardType: TextInputType.number,
          maxLength: 10,
          autofillHints: const [AutofillHints.oneTimeCode],
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.bold),
          onSubmitted: (_) => _verify(),
          decoration: _field(t('enter_code')).copyWith(counterText: ''),
        ),
        _ErrorText(_error),
        const SizedBox(height: 24),
        _BlueButton(label: t('verify'), busy: _busy, onPressed: _verify),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(onPressed: _busy ? null : _sendCode, child: Text(t('resend'))),
            TextButton(
              onPressed: _busy ? null : () => setState(() {
                _step = 0;
                _error = null;
                _code.clear();
              }),
              child: Text(t('change_email')),
            ),
          ],
        ),
      ];

  List<Widget> _passwordStep() => [
        _stepLabel(3),
        _heading(t(widget.mode == FlowMode.register ? 'create_password' : 'new_password')),
        TextField(
          controller: _password,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.newPassword],
          decoration: _field(t('password'), icon: Icons.lock_outline, helper: t('password_rule')).copyWith(
            suffixIcon: IconButton(
              icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _confirm,
          obscureText: _hidePassword,
          onSubmitted: (_) => _savePassword(),
          decoration: _field(t('confirm_password'), icon: Icons.lock_outline),
        ),
        _ErrorText(_error),
        const SizedBox(height: 24),
        _BlueButton(label: t('save_password'), busy: _busy, onPressed: _savePassword),
      ];

  List<Widget> _detailsStep() => [
        _stepLabel(4),
        _heading(t('your_details')),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          decoration: _field(t('full_name'), icon: Icons.person_outline),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 116,
              child: InputDecorator(
                decoration: _field(t('country')).copyWith(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('phone-country'),
                    value: _countryCode,
                    isExpanded: true,
                    menuWidth: 230,
                    onChanged: (code) => setState(() => _countryCode = code ?? '+91'),
                    selectedItemBuilder: (context) => [
                      for (final c in phoneCountries)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(c.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                    ],
                    items: [
                      for (final c in phoneCountries)
                        DropdownMenuItem<String>(value: c.$1, child: Text('${c.$1}  ${c.$2}')),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                decoration: _field(t('phone'), icon: Icons.phone_outlined, helper: t('phone_private'))
                    .copyWith(hintText: _countryCode == '+91' ? '98765 43210' : '7700 900123'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(t('choose_vab_id'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _blue)),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _ChoiceTile(
                key: const Key('vab-id-auto'),
                selected: !_ownName,
                title: t('auto_number'),
                subtitle: t('auto_number_hint'),
                onTap: () => setState(() => _ownName = false),
              ),
              const Divider(height: 1),
              _ChoiceTile(
                key: const Key('vab-id-own'),
                selected: _ownName,
                title: t('own_name'),
                subtitle: t('own_name_hint'),
                onTap: () => setState(() => _ownName = true),
              ),
              if (_ownName)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: TextField(
                    key: const Key('vab-handle'),
                    controller: _handle,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 20,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                      TextInputFormatter.withFunction(
                        (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
                      ),
                    ],
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    decoration: _field(t('vab_id_label')).copyWith(
                      prefixText: 'VAB-',
                      prefixStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _blue),
                      hintText: 'RAVI',
                    ),
                  ),
                ),
            ],
          ),
        ),
        _ErrorText(_error),
        const SizedBox(height: 24),
        _BlueButton(label: t('finish'), busy: _busy, onPressed: _finish),
      ];

  List<Widget> _doneStep() {
    final registered = widget.mode == FlowMode.register || widget.startAtDetails;
    return [
      const SizedBox(height: 24),
      const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 84),
      const SizedBox(height: 16),
      Text(
        t(registered ? 'registered' : 'password_changed'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: _blue),
      ),
      if (_vabId != null) ...[
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: _lightBlue,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _blue, width: 1.5),
          ),
          child: Column(
            children: [
              Text(t('your_vab_id'), style: const TextStyle(fontSize: 16, color: _blue)),
              const SizedBox(height: 6),
              SelectableText(
                _vabId!,
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, letterSpacing: 2, color: _blue),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 32),
      _BlueButton(label: t('go_home'), busy: false, onPressed: () => Navigator.of(context).pop()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final children = switch (_step) {
      0 => _emailStep(),
      1 => _codeStep(),
      2 => _passwordStep(),
      3 => _detailsStep(),
      _ => _doneStep(),
    };
    return Scaffold(
      key: Key('flow-step-$_step'),
      appBar: _appBar(t(widget.mode == FlowMode.register ? 'register_title' : 'reset_title')),
      body: ListView(padding: const EdgeInsets.all(24), children: children),
    );
  }
}

// ---------------------------------------------------------------------------
// My profile
// ---------------------------------------------------------------------------
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.language, this.initialProfile, this.debugEmail});

  final String language;
  final Map<String, dynamic>? initialProfile;
  final String? debugEmail;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Map<String, dynamic>? _profile = widget.initialProfile;

  String t(String key) => at(widget.language, key);

  @override
  void initState() {
    super.initState();
    if (_profile == null) {
      loadMyProfile().then((p) {
        if (mounted) setState(() => _profile = p);
      });
    }
  }

  Future<void> _previewGreeting() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final greeting = await loadGreetingForPreview();
    if (greeting == null) {
      messenger.showSnackBar(SnackBar(content: Text(t('no_greeting'))));
      return;
    }
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => GreetingScreen(greeting: greeting, language: widget.language),
    ));
  }

  Future<void> _logout() async {
    await _db.auth.signOut();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    if (p == null) {
      return Scaffold(appBar: _appBar(t('my_profile')), body: const Center(child: CircularProgressIndicator()));
    }
    final name = (p['full_name'] ?? '').toString();
    final contacts = p['private_contacts'];
    final phone = contacts is Map
        ? contacts['phone']?.toString()
        : (contacts is List && contacts.isNotEmpty ? (contacts.first as Map)['phone']?.toString() : null);
    final constituency = p['constituencies'] is Map ? p['constituencies'] as Map : const {};
    final constituencyName =
        (constituency['name_${widget.language}'] ?? constituency['name_en'] ?? '').toString();
    final email = widget.debugEmail ?? _db.auth.currentUser?.email ?? '';
    final initials = name.isEmpty ? '?' : name.trim().split(' ').map((w) => w.isEmpty ? '' : w[0]).take(2).join().toUpperCase();

    return Scaffold(
      key: const Key('profile-screen'),
      appBar: _appBar(t('my_profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: _blue,
              child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 14),
          Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Center(child: RoleBadges(profile: p, language: widget.language)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: _lightBlue,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _blue, width: 1.5),
            ),
            child: Column(
              children: [
                Text(t('your_vab_id'), style: const TextStyle(color: _blue, fontSize: 15)),
                const SizedBox(height: 4),
                SelectableText(
                  (p['vab_id'] ?? '').toString(),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: 2, color: _blue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(leading: const Icon(Icons.mail_outline, color: _blue), title: Text(email)),
                if (phone != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined, color: _blue),
                    title: Text(phone),
                    subtitle: Text(t('phone_private')),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.place_outlined, color: _blue),
                  title: Text('$constituencyName ${t('constituency')}'),
                ),
              ],
            ),
          ),
          if (p['role'] == 'admin' || p['role'] == 'owner') ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('preview-greeting'),
              onPressed: _previewGreeting,
              icon: const Icon(Icons.celebration),
              label: Text(t('preview_greeting')),
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: const Color(0xFF412402),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: Text(t('logout')),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade300),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Role badges: leader = gold crown, owner = dark blue, admin = blue shield,
// representative = teal tick, public = grey.
// ---------------------------------------------------------------------------
class RoleBadges extends StatelessWidget {
  const RoleBadges({super.key, required this.profile, required this.language});

  final Map<String, dynamic> profile;
  final String language;

  @override
  Widget build(BuildContext context) {
    final role = (profile['role'] ?? 'public').toString();
    final badges = <Widget>[
      if (profile['is_leader'] == true)
        _Badge(
          label: at(language, 'role_leader'),
          background: _gold,
          foreground: const Color(0xFF412402),
          leading: const SizedBox(width: 18, height: 12, child: CustomPaint(painter: CrownPainter(color: Color(0xFF412402)))),
        ),
      if (role == 'owner')
        _Badge(label: at(language, 'role_owner'), background: const Color(0xFF062A63), foreground: _gold, icon: Icons.verified_user),
      if (role == 'admin')
        _Badge(label: at(language, 'role_admin'), background: _blue, foreground: Colors.white, icon: Icons.shield),
      if (role == 'representative')
        _Badge(label: at(language, 'role_representative'), background: const Color(0xFFE1F5EE), foreground: const Color(0xFF085041), icon: Icons.verified),
      if (role == 'public')
        _Badge(label: at(language, 'role_public'), background: Colors.grey.shade200, foreground: Colors.grey.shade800, icon: Icons.person),
    ];
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: badges);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.background, required this.foreground, this.icon, this.leading});

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) leading!,
          if (icon != null) Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: foreground, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// A small crown, used for the leader's badge.
class CrownPainter extends CustomPainter {
  const CrownPainter({this.color = _deepGold});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(w * 0.05, h)
      ..lineTo(0, h * 0.2)
      ..lineTo(w * 0.3, h * 0.55)
      ..lineTo(w * 0.5, 0)
      ..lineTo(w * 0.7, h * 0.55)
      ..lineTo(w, h * 0.2)
      ..lineTo(w * 0.95, h)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CrownPainter oldDelegate) => oldDelegate.color != color;
}
