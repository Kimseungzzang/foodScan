import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foodscan/models/food_scan_result.dart';
import 'package:foodscan/ui/widgets/scan_result_card.dart';

void main() {
  testWidgets('scan result card shows name and calories',
      (WidgetTester tester) async {
    final result = FoodScanResult(
      name: '사과',
      calories: 52,
      mode: ScanMode.fresh,
      method: DetectionMethod.imageLabel,
      confidence: 0.9,
      scannedAt: DateTime(2026, 3, 4),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanResultCard(result: result),
        ),
      ),
    );

    expect(find.textContaining('사과'), findsOneWidget);
    expect(find.textContaining('52'), findsOneWidget);
  });
}
