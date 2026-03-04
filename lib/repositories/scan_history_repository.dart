import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_history_item.dart';

abstract class HistoryStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class HybridHistoryStorage implements HistoryStorage {
  HybridHistoryStorage({
    FlutterSecureStorage? secureStorage,
    SharedPreferences? sharedPreferences,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _sharedPrefsOverride = sharedPreferences;

  static const String secureKey = 'foodscan_history_secure_v1';
  static const String prefsKey = 'foodscan_history_v1';

  final FlutterSecureStorage _secureStorage;
  final SharedPreferences? _sharedPrefsOverride;

  Future<SharedPreferences> _prefs() async {
    final SharedPreferences? override = _sharedPrefsOverride;
    if (override != null) {
      return override;
    }
    return SharedPreferences.getInstance();
  }

  @override
  Future<String?> read() async {
    try {
      final String? secureRaw = await _secureStorage.read(key: secureKey);
      if (secureRaw != null) {
        return secureRaw;
      }
    } catch (e) {
      debugPrint('Secure history read failed: $e');
    }

    final SharedPreferences prefs = await _prefs();
    return prefs.getString(prefsKey);
  }

  @override
  Future<void> write(String value) async {
    try {
      await _secureStorage.write(key: secureKey, value: value);
      final SharedPreferences prefs = await _prefs();
      await prefs.remove(prefsKey);
      return;
    } catch (e) {
      debugPrint('Secure history write failed: $e');
      throw StateError('Secure history persistence failed.');
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _secureStorage.delete(key: secureKey);
    } catch (e) {
      debugPrint('Secure history clear failed: $e');
    }

    final SharedPreferences prefs = await _prefs();
    await prefs.remove(prefsKey);
  }
}

class ScanHistoryRepository {
  ScanHistoryRepository({HistoryStorage? storage})
      : _storage = storage ?? HybridHistoryStorage();

  static const int _maxHistoryCount = 100;

  final HistoryStorage _storage;

  Future<List<ScanHistoryItem>> load() async {
    final String? raw = await _storage.read();
    if (raw == null || raw.trim().isEmpty) {
      return <ScanHistoryItem>[];
    }

    List<dynamic> decoded;
    try {
      decoded = jsonDecode(raw) as List<dynamic>;
    } catch (e) {
      debugPrint('History decode failed: $e');
      return <ScanHistoryItem>[];
    }

    final List<ScanHistoryItem> items = decoded
        .map((dynamic entry) {
          if (entry is! Map<String, dynamic>) {
            debugPrint('Dropped invalid history entry: $entry');
            return null;
          }
          try {
            return ScanHistoryItem.fromJson(entry);
          } catch (e) {
            debugPrint('Dropped corrupt history entry: $e');
            return null;
          }
        })
        .whereType<ScanHistoryItem>()
        .toList()
      ..sort((ScanHistoryItem a, ScanHistoryItem b) =>
          b.scannedAt.compareTo(a.scannedAt));

    return items;
  }

  Future<void> add(ScanHistoryItem item) async {
    final List<ScanHistoryItem> current = await load();
    final List<ScanHistoryItem> merged = <ScanHistoryItem>[item, ...current];

    final String encoded = jsonEncode(
      merged
          .take(_maxHistoryCount)
          .map((ScanHistoryItem e) => e.toJson())
          .toList(),
    );

    await _storage.write(encoded);
  }

  Future<void> clear() async {
    await _storage.clear();
  }
}
