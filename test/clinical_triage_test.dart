import 'package:flutter_test/flutter_test.dart';
import 'package:resq_flutter/services/clinical_triage_service.dart';

void main() {
  final triage = ClinicalTriageService();

  group('ClinicalTriageService ABCDE Red-Flag Regression Tests', () {
    test('detects cardiac arrest / not breathing as CRITICAL red flag with CPR & 1990', () {
      final result = triage.evaluate('Person collapsed and is not breathing');
      expect(result.isRedFlag, isTrue);
      expect(result.severity, TriageSeverity.critical);
      expect(result.formattedMarkdown, contains('1990'));
      expect(result.formattedMarkdown, contains('CPR'));
    });

    test('detects choking as CRITICAL red flag with back blows', () {
      final result = triage.evaluate('My child is choking and cannot breathe');
      expect(result.isRedFlag, isTrue);
      expect(result.severity, TriageSeverity.critical);
      expect(result.formattedMarkdown, contains('back blows'));
    });

    test('detects severe bleeding as CRITICAL red flag without unsafe removal', () {
      final result = triage.evaluate('Heavy bleeding from leg wound');
      expect(result.isRedFlag, isTrue);
      expect(result.severity, TriageSeverity.critical);
      expect(result.formattedMarkdown, contains('direct pressure'));
    });

    test('detects burns as URGENT red flag with 20 min cool water and no butter/ice', () {
      final result = triage.evaluate('Burned hand with boiling water');
      expect(result.isRedFlag, isTrue);
      expect(result.severity, TriageSeverity.urgent);
      expect(result.formattedMarkdown, contains('20 minutes'));
      expect(result.formattedMarkdown, contains('Do NOT apply butter'));
    });

    test('supports Sinhala and Tamil red-flag keywords', () {
      expect(triage.evaluate('හුස්ම ගන්නේ නැහැ').isRedFlag, isTrue);
      expect(triage.evaluate('நெஞ்சு வலி').isRedFlag, isTrue);
    });

    test('returns non-red-flag ABCDE checklist for general queries without medication dosages', () {
      final result = triage.evaluate('What should I keep in a home first aid kit?');
      expect(result.isRedFlag, isFalse);
      expect(result.severity, TriageSeverity.standard);
      expect(result.formattedMarkdown, contains('ABCDE'));
      expect(result.formattedMarkdown.toLowerCase(), isNot(contains('mg')));
    });
  });
}
