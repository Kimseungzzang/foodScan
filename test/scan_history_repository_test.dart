import 'package:flutter_test/flutter_test.dart';

import 'package:foodscan/models/food_scan_result.dart';
import 'package:foodscan/models/scan_history_item.dart';
import 'package:foodscan/repositories/scan_history_repository.dart';

class InMemoryHistoryStorage implements HistoryStorage {
  String? raw;

  @override
  Future<void> clear() async {
    raw = null;
  }

  @override
  Future<String?> read() async => raw;

  @override
  Future<void> write(String value) async {
    raw = value;
  }
}

void main() {
  test('add and load history', () async {
    final storage = InMemoryHistoryStorage();
    final repo = ScanHistoryRepository(storage: storage);

    await repo.add(
      ScanHistoryItem(
        id: '1',
        name: '사과',
        calories: 52,
        scannedAt: DateTime(2026, 1, 1),
        mode: ScanMode.fresh,
        method: DetectionMethod.imageLabel,
        confidence: 0.8,
      ),
    );

    final list = await repo.load();
    expect(list, hasLength(1));
    expect(list.first.name, '사과');
    expect(list.first.calories, 52);
  });

  test('load ignores corrupt history entries', () async {
    final storage = InMemoryHistoryStorage();
    storage.raw =
        '[{"id":"1","name":"바나나","calories":89,"scannedAt":"2026-01-01T00:00:00.000","mode":"fresh","method":"imageLabel"},"bad-entry",{"name":"missing-id"}]';

    final repo = ScanHistoryRepository(storage: storage);
    final list = await repo.load();

    expect(list, hasLength(1));
    expect(list.first.name, '바나나');
  });
}
