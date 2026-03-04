import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

bool isValidEan13(String code) {
  if (!RegExp(r'^\d{13}$').hasMatch(code)) {
    return false;
  }

  final List<int> digits = code.split('').map(int.parse).toList();
  final int sum =
      List<int>.generate(12, (int i) => digits[i]).asMap().entries.fold<int>(
            0,
            (int acc, MapEntry<int, int> entry) =>
                acc + (entry.key.isEven ? entry.value : entry.value * 3),
          );

  final int checkDigit = (10 - (sum % 10)) % 10;
  return checkDigit == digits[12];
}

void main() {
  test('asset dataset counts and schema are valid', () async {
    final Map<String, dynamic> freshJson = jsonDecode(
      await File('assets/data/food_map.json').readAsString(),
    ) as Map<String, dynamic>;

    final Map<String, dynamic> packagedJson = jsonDecode(
      await File('assets/data/packaged_foods.json').readAsString(),
    ) as Map<String, dynamic>;

    final List<dynamic> fresh = freshJson['freshFoods'] as List<dynamic>;
    final List<dynamic> packaged =
        packagedJson['packagedFoods'] as List<dynamic>;

    expect(fresh.length, 57);
    expect(packaged.length, 62);

    for (final dynamic entry in fresh) {
      expect(entry, isA<Map<String, dynamic>>());
      final Map<String, dynamic> item = entry as Map<String, dynamic>;
      expect((item['name'] as String).trim().isNotEmpty, isTrue);
      expect((item['calories'] as num) >= 0, isTrue);
      final List<dynamic> keywords = item['keywords'] as List<dynamic>;
      expect(keywords.isNotEmpty, isTrue);
      expect(
        keywords.every((dynamic k) => k.toString().trim().isNotEmpty),
        isTrue,
      );
    }

    final Set<String> seenBarcodes = <String>{};

    for (final dynamic entry in packaged) {
      expect(entry, isA<Map<String, dynamic>>());
      final Map<String, dynamic> item = entry as Map<String, dynamic>;
      final String barcode = (item['barcode'] as String).trim();
      expect(isValidEan13(barcode), isTrue, reason: 'Invalid EAN-13: $barcode');
      expect(seenBarcodes.add(barcode), isTrue,
          reason: 'Duplicate barcode: $barcode');

      expect((item['name'] as String).trim().isNotEmpty, isTrue);
      expect((item['calories'] as num) >= 0, isTrue);
      final List<dynamic> keywords = item['keywords'] as List<dynamic>;
      expect(keywords.isNotEmpty, isTrue);
      expect(
        keywords.every((dynamic k) => k.toString().trim().isNotEmpty),
        isTrue,
      );
    }
  });
}
