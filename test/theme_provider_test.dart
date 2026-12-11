import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:resq_flutter/services/theme_provider.dart';

void main() {
  test('ThemeProvider translates keys across English, Sinhala, and Tamil', () async {
    SharedPreferences.setMockInitialValues({});
    final tp = ThemeProvider();

    expect(tp.t('home'), 'Home');
    expect(tp.t('alerts'), 'Alerts');

    await tp.setLanguage('සිංහල');
    expect(tp.t('home'), 'මුල් පිටුව');
    expect(tp.t('dark_mode'), 'අඳුරු තේමාව');

    await tp.setLanguage('தமிழ்');
    expect(tp.t('home'), 'முகப்பு');
    expect(tp.t('dark_mode'), 'இருண்ட பயன்முறை');

    // Unknown keys fall back safely to the key itself
    expect(tp.t('nonexistent_key'), 'nonexistent_key');
  });
}
