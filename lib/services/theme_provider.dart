import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  String _language = 'English';
  bool _notificationsEnabled = true;

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  bool get notificationsEnabled => _notificationsEnabled;

  final Map<String, Map<String, String>> _localizedValues = {
    'English': {
      'app_title': 'ResQ',
      'home': 'Home',
      'nearby': 'Nearby',
      'alerts': 'Alerts',
      'first_aid': 'First Aid',
      'profile': 'Profile',
      'settings': 'Settings',
      'app_settings': 'App Settings',
      'emergency_reported': 'Emergency reported successfully!',
      'need_help': 'Need help? Report an Emergency',
      'not_set': 'Not set',
      'blood_group': 'Blood Group',
      'chronic_conditions': 'Chronic Conditions',
      'primary_phone': 'Primary Phone',
      'medical_profile': 'Medical Profile',
      'emergency_contacts': 'Emergency Contacts',
      'my_emergency_reports': 'My Emergency Reports',
      'edit': 'Edit',
      'recent_activity': 'Recent Activity',
      'logout': 'Logout',
      'emergency_question': 'Are you in an emergency?',
      'sos_instruction': 'Press the SOS button or select an emergency type below.',
      'police': 'Police',
      'ambulance': 'Ambulance',
      'report_incident': 'Report Incident',
      'medical': 'Medical',
      'fire': 'Fire',
      'accident': 'Accident',
      'crime': 'Crime',
      'notifications': 'Notifications',
      'push_notifications': 'Push Notifications',
      'push_notifications_sub': 'Receive alerts for emergencies',
      'appearance': 'Appearance',
      'dark_mode': 'Dark Mode',
      'dark_mode_sub': 'Optimize for night viewing',
      'app_language': 'App Language',
      'app_language_sub': 'Choose your preferred language',
      'privacy_security': 'Privacy & Security',
      'privacy_policy': 'Privacy Policy',
      'privacy_policy_sub': 'How we handle your data',
      'permissions': 'Permissions',
      'permissions_sub': 'Manage device access',
      'about': 'About',
      'app_version': 'App Version',
      'developer_info': 'Developer Info',
      'danger_zone': 'Danger Zone',
      'delete_account': 'Delete My Account',
      'delete_account_sub': 'Permanently erase all your data',
      'first_aid_assistant': 'First Aid Assistant',
      'describe_situation': 'Describe situation...',
      'my_emergency_logs': 'My Emergency Logs',
      'pending': 'Pending',
      'active': 'Active',
      'history': 'History',
      'no_pending_signals': 'No pending signals',
      'nearby_help': 'Nearby Help',
      'available_help': 'Available Help',
      'no_help_nearby': 'No help nearby.',
      'requests_feed': 'Requests Feed',
      'my_responses': 'My Responses',
      'dashboard': 'Dashboard',
      'all_users': 'All Users',
    },
    'සිංහල': {
      'app_title': 'ResQ',
      'home': 'මුල් පිටුව',
      'nearby': 'ආසන්න',
      'alerts': 'දැනුම්දීම්',
      'first_aid': 'ප්‍රථමාධාර',
      'profile': 'පැතිකඩ',
      'settings': 'සැකසුම්',
      'app_settings': 'යෙදුම් සැකසුම්',
      'emergency_reported': 'හදිසි වාර්තාව සාර්ථකව යොමු කරන ලදී!',
      'need_help': 'උදව් අවශ්‍යද? හදිසි තත්වයක් වාර්තා කරන්න',
      'not_set': 'සකසා නැත',
      'blood_group': 'ලේ වර්ගය',
      'chronic_conditions': 'දීර්ඝකාලීන රෝග',
      'primary_phone': 'ප්‍රධාන දුරකථන අංකය',
      'medical_profile': 'වෛද්‍ය තොරතුරු',
      'emergency_contacts': 'හදිසි ඇමතුම් අංක',
      'my_emergency_reports': 'මගේ හදිසි වාර්තා',
      'edit': 'සංස්කරණය',
      'recent_activity': 'මෑතකාලීන ක්‍රියාකාරකම්',
      'logout': 'ඉවත් වන්න',
      'emergency_question': 'ඔබ හදිසි අවස්ථාවකද?',
      'sos_instruction': 'SOS බොත්තම ඔබන්න හෝ පහතින් හදිසි අවස්ථාව තෝරන්න.',
      'police': 'පොලිසිය',
      'ambulance': 'ගිලන් රථ',
      'report_incident': 'සිදුවීම වාර්තා කරන්න',
      'medical': 'වෛද්‍ය',
      'fire': 'ගිනි ගැනීම්',
      'accident': 'අනතුරු',
      'crime': 'අපරාධ',
      'notifications': 'දැනුම්දීම්',
      'push_notifications': 'තත්කාලීන දැනුම්දීම්',
      'push_notifications_sub': 'හදිසි අවස්ථා සඳහා දැනුම්දීම් ලබාගන්න',
      'appearance': 'පෙනුම',
      'dark_mode': 'අඳුරු තේමාව',
      'dark_mode_sub': 'රාත්‍රී භාවිතය සඳහා සුදුසුයි',
      'app_language': 'යෙදුම් භාෂාව',
      'app_language_sub': 'ඔබ කැමති භාෂාව තෝරන්න',
      'privacy_security': 'පෞද්ගලිකත්වය සහ ආරක්ෂාව',
      'privacy_policy': 'පෞද්ගලිකත්ව ප්‍රතිපත්තිය',
      'privacy_policy_sub': 'ඔබේ දත්ත ආරක්ෂා කරන ආකාරය',
      'permissions': 'අවසරයන්',
      'permissions_sub': 'උපාංග ප්‍රවේශය කළමනාකරණය කරන්න',
      'about': 'තොරතුරු',
      'app_version': 'යෙදුම් අනුවාදය',
      'developer_info': 'සංවර්ධක තොරතුරු',
      'danger_zone': 'අවදානම් කලාපය',
      'delete_account': 'මගේ ගිණුම මකන්න',
      'delete_account_sub': 'ඔබගේ සියලුම දත්ත ස්ථිරවම මකා දමන්න',
      'first_aid_assistant': 'ප්‍රථමාධාර සහායක',
      'describe_situation': 'තත්වය විස්තර කරන්න...',
      'my_emergency_logs': 'මගේ හදිසි වාර්තා',
      'pending': 'පොරොත්තු',
      'active': 'සක්‍රීය',
      'history': 'ඉතිහාසය',
      'no_pending_signals': 'පොරොත්තු වාර්තා නොමැත',
      'nearby_help': 'ආසන්න උපකාර',
      'available_help': 'ලබා ගත හැකි උපකාර',
      'no_help_nearby': 'ආසන්නයේ උපකාර නොමැත.',
      'requests_feed': 'ඉල්ලීම්',
      'my_responses': 'මගේ ප්‍රතිචාර',
      'dashboard': 'පාලන පුවරුව',
      'all_users': 'සියලුම පරිශීලකයින්',
    },
    'தமிழ்': {
      'app_title': 'ResQ',
      'home': 'முகப்பு',
      'nearby': 'அருகில்',
      'alerts': 'அறிவிப்புகள்',
      'first_aid': 'முதலுதவி',
      'profile': 'சுயவிவரம்',
      'settings': 'அமைப்புகள்',
      'app_settings': 'செயலி அமைப்புகள்',
      'emergency_reported': 'அவசர அறிக்கை வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது!',
      'need_help': 'உதவி வேண்டுமா? அவசரநிலையைப் புகாரளிக்கவும்',
      'not_set': 'அமைக்கப்படவில்லை',
      'blood_group': 'இரத்த வகை',
      'chronic_conditions': 'நாள்பட்ட நோய்கள்',
      'primary_phone': 'முதன்மை தொலைபேசி',
      'medical_profile': 'மருத்துவ விவரம்',
      'emergency_contacts': 'அவசர தொடர்புகள்',
      'my_emergency_reports': 'எனது அவசர அறிக்கைகள்',
      'edit': 'திருத்து',
      'recent_activity': 'சமீபத்திய செயல்பாடு',
      'logout': 'வெளியேறு',
      'emergency_question': 'நீங்கள் அவசரத்தில் இருக்கிறீர்களா?',
      'sos_instruction': 'SOS பொத்தானை அழுத்தவும் அல்லது கீழே உள்ள அவசர வகையைத் தேர்ந்தெடுக்கவும்.',
      'police': 'போலீஸ்',
      'ambulance': 'ஆம்புலன்ஸ்',
      'report_incident': 'சம்பவத்தைப் புகாரளிக்கவும்',
      'medical': 'மருத்துவம்',
      'fire': 'நெருப்பு',
      'accident': 'விபத்து',
      'crime': 'குற்றம்',
      'notifications': 'அறிவிப்புகள்',
      'push_notifications': 'உடனடி அறிவிப்புகள்',
      'push_notifications_sub': 'அவசர எச்சரிக்கைகளைப் பெறுங்கள்',
      'appearance': 'தோற்றம்',
      'dark_mode': 'இருண்ட பயன்முறை',
      'dark_mode_sub': 'இரவு நேரப் பயன்பாட்டிற்கு உகந்தது',
      'app_language': 'செயலி மொழி',
      'app_language_sub': 'விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்',
      'privacy_security': 'தனியுரிமை & பாதுகாப்பு',
      'privacy_policy': 'தனியுரிமைக் கொள்கை',
      'privacy_policy_sub': 'உங்கள் தரவை நாங்கள் கையாளும் விதம்',
      'permissions': 'அனுமதிகள்',
      'permissions_sub': 'சாதன அணுகலை நிர்வகிக்கவும்',
      'about': 'பற்றி',
      'app_version': 'செயலி பதிப்பு',
      'developer_info': 'உருவாக்குநர் தகவல்',
      'danger_zone': 'அபாய மண்டலம்',
      'delete_account': 'எனது கணக்கை நீக்கு',
      'delete_account_sub': 'உங்கள் எல்லா தரவையும் நிரந்தரமாக அழிக்கவும்',
      'first_aid_assistant': 'முதலுதவி உதவியாளர்',
      'describe_situation': 'நிலைமையை விவரிக்கவும்...',
      'my_emergency_logs': 'எனது அவசர பதிவுகள்',
      'pending': 'நிலுவையில்',
      'active': 'செயலில்',
      'history': 'வரலாறு',
      'no_pending_signals': 'நிலுவையில் சிக்னல்கள் இல்லை',
      'nearby_help': 'அருகிலுள்ள உதவி',
      'available_help': 'கிடைக்கும் உதவி',
      'no_help_nearby': 'அருகில் உதவி இல்லை.',
      'requests_feed': 'கோரிக்கைகள்',
      'my_responses': 'எனது பதில்கள்',
      'dashboard': 'முகப்புப் பலகை',
      'all_users': 'அனைத்து பயனர்கள்',
    }
  };

  String t(String key) {
    return _localizedValues[_language]?[key] ?? _localizedValues['English']![key] ?? key;
  }

  ThemeProvider() {
    _loadFromPrefs();
  }

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', value);
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _language = prefs.getString('language') ?? 'English';
    _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    notifyListeners();
  }
}
