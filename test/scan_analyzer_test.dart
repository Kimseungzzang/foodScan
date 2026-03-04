import 'package:flutter_test/flutter_test.dart';

import 'package:foodscan/services/scan_analyzer.dart';

void main() {
  test('extractCaloriesFromText parses kcal value', () {
    const text = 'Nutrition Facts Calories 215 kcal per serving';
    final calories = ScanAnalyzer.extractCaloriesFromText(text);
    expect(calories, 215);
  });

  test('extractCaloriesFromText returns null when unavailable', () {
    const text = 'No calorie data';
    final calories = ScanAnalyzer.extractCaloriesFromText(text);
    expect(calories, isNull);
  });
}
