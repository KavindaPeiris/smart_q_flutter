/// Minimal EN / SI dictionary — expand from web lib/i18n.ts as needed.
class I18n {
  final String lang; // 'en' | 'si'
  const I18n(this.lang);

  bool get isSi => lang == 'si';

  String t(String key) {
    final map = isSi ? _si : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const _en = {
    'app_name': 'Smart Q',
    'login': 'Login',
    'email': 'Email',
    'password': 'Password',
    'otp': 'OTP Code',
    'verify': 'Verify',
    'forgot': 'Forgot password?',
    'logout': 'Logout',
    'dashboard': 'Dashboard',
    'history': 'History',
    'billing': 'Billing',
    'profile': 'Profile',
    'live_board': 'Live board',
    'call_next': 'Call Next',
    'serve': 'Serve',
    'skip': 'Skip',
    'done': 'Done',
    'waiting': 'Waiting',
    'serving': 'Serving',
    'served': 'Served',
    'change_password': 'Change password',
    'ai_agent': 'AI Agent',
    'select_role': 'Who are you?',
    'owner': 'Owner',
    'doctor': 'Doctor',
    'staff': 'Staff',
    'mechanic': 'Mechanic',
    'admin': 'Admin',
    'barber': 'Barber',
    'other': 'Other',
    'continue': 'Continue',
    'invalid_credentials': 'Invalid email or password',
    'invalid_otp': 'Invalid OTP',
    'network_error': 'Network error',
    'welcome': 'Welcome',
    'no_queue': 'No one in queue',
    'current': 'Current',
    'next': 'Next',
  };

  static const _si = {
    'app_name': 'Smart Q',
    'login': 'පිවිසෙන්න',
    'email': 'ඊමේල්',
    'password': 'මුරපදය',
    'otp': 'OTP කේතය',
    'verify': 'තහවුරු කරන්න',
    'forgot': 'මුරපදය අමතකද?',
    'logout': 'ඉවත් වන්න',
    'dashboard': 'Dashboard',
    'history': 'ඉතිහාසය',
    'billing': 'ගෙවීම්',
    'profile': 'පැතිකඩ',
    'live_board': 'Live board',
    'call_next': 'ඊළඟ අය කැඳවන්න',
    'serve': 'සේවාව ආරම්භ',
    'skip': 'මඟ හරින්න',
    'done': 'අවසන්',
    'waiting': 'රැඳී සිටී',
    'serving': 'සේවාවේ',
    'served': 'අවසන්',
    'change_password': 'මුරපදය වෙනස්',
    'ai_agent': 'AI Agent',
    'select_role': 'ඔබ කවුද?',
    'owner': 'හිමිකරු',
    'doctor': 'වෛද්‍ය',
    'staff': 'කාර්ය මණ්ඩලය',
    'mechanic': 'යාන්ත්‍රික',
    'admin': 'පරිපාලක',
    'barber': 'කරණාවා',
    'other': 'වෙනත්',
    'continue': 'ඉදිරියට',
    'invalid_credentials': 'ඊමේල් හෝ මුරපදය වැරදියි',
    'invalid_otp': 'OTP වැරදියි',
    'network_error': 'ජාල දෝෂයකි',
    'welcome': 'සාදරයෙන් පිළිගනිමු',
    'no_queue': 'පෝලිමේ කිසිවෙකු නැත',
    'current': 'දැන්',
    'next': 'ඊළඟ',
  };
}
