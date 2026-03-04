import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/food_item.dart';
import '../models/food_scan_result.dart';

typedef AssetLoader = Future<String> Function(String key);

class LocalFoodRepository {
  LocalFoodRepository({AssetLoader? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static final RegExp _barcodePattern = RegExp(r'^\d{13}$');

  final AssetLoader _assetLoader;

  final List<FoodItem> _freshFoods = <FoodItem>[];
  final List<FoodItem> _packagedFoods = <FoodItem>[];
  bool _loaded = false;
  Future<void>? _loadingFuture;

  Future<void> ensureLoaded() async {
    if (_loaded) {
      return;
    }

    final Future<void>? inFlight = _loadingFuture;
    if (inFlight != null) {
      await inFlight;
      return;
    }

    _loadingFuture = _loadInternal();
    try {
      await _loadingFuture;
      _loaded = true;
    } finally {
      _loadingFuture = null;
    }
  }

  Future<void> _loadInternal() async {
    final String freshRaw = await _assetLoader('assets/data/food_map.json');
    final String packagedRaw =
        await _assetLoader('assets/data/packaged_foods.json');

    final Map<String, dynamic> freshJson =
        jsonDecode(freshRaw) as Map<String, dynamic>;
    final Map<String, dynamic> packagedJson =
        jsonDecode(packagedRaw) as Map<String, dynamic>;

    _freshFoods
      ..clear()
      ..addAll(
        (freshJson['freshFoods'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> e) => FoodItem.fromJson(e))
            .toList(),
      );

    _packagedFoods
      ..clear()
      ..addAll(
        (packagedJson['packagedFoods'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> e) =>
                FoodItem.fromJson(e, isPackaged: true))
            .toList(),
      );

    _validatePackagedFoods();
  }

  bool _isValidEan13(String barcode) {
    if (!_barcodePattern.hasMatch(barcode)) {
      return false;
    }

    final List<int> digits = barcode.split('').map(int.parse).toList();
    final int sum =
        List<int>.generate(12, (int i) => digits[i]).asMap().entries.fold<int>(
              0,
              (int acc, MapEntry<int, int> entry) =>
                  acc + (entry.key.isEven ? entry.value : entry.value * 3),
            );

    final int checkDigit = (10 - (sum % 10)) % 10;
    return checkDigit == digits[12];
  }

  void _validatePackagedFoods() {
    final Set<String> seenBarcodes = <String>{};

    for (final FoodItem item in _packagedFoods) {
      final String? barcode = item.barcode?.trim();

      if (barcode == null || barcode.isEmpty) {
        throw FormatException(
            'packagedFoods entry has empty barcode: ${item.name}');
      }

      if (!_isValidEan13(barcode)) {
        throw FormatException(
          'packagedFoods barcode must be valid EAN-13. invalid=$barcode, name=${item.name}',
        );
      }

      if (!seenBarcodes.add(barcode)) {
        throw FormatException(
            'Duplicate packagedFoods barcode detected: $barcode');
      }
    }
  }

  Future<FoodItem?> findByBarcode(String barcode) async {
    await ensureLoaded();
    final String normalized = barcode.trim();
    if (normalized.isEmpty) {
      return null;
    }

    for (final FoodItem item in _packagedFoods) {
      if (item.barcode?.trim() == normalized) {
        return item;
      }
    }
    return null;
  }

  Future<FoodItem?> findBestByText(
    String text, {
    ScanMode? preferredMode,
  }) async {
    await ensureLoaded();
    final String normalizedText = text.toLowerCase();
    if (normalizedText.trim().isEmpty) {
      return null;
    }

    final List<FoodItem> searchPool;
    switch (preferredMode) {
      case ScanMode.packaged:
        searchPool = <FoodItem>[..._packagedFoods, ..._freshFoods];
      case ScanMode.fresh:
        searchPool = <FoodItem>[..._freshFoods, ..._packagedFoods];
      default:
        searchPool = <FoodItem>[..._packagedFoods, ..._freshFoods];
    }

    FoodItem? best;
    int bestScore = 0;

    for (final FoodItem item in searchPool) {
      for (final String keyword in item.keywords) {
        if (keyword.isEmpty) {
          continue;
        }
        if (normalizedText.contains(keyword)) {
          final int score = keyword.length;
          if (score > bestScore) {
            best = item;
            bestScore = score;
          }
        }
      }
    }

    return best;
  }

  Future<FoodItem?> findBestByLabels(List<String> labels) async {
    await ensureLoaded();
    if (labels.isEmpty) {
      return null;
    }

    final String merged = labels.join(' ').toLowerCase();
    return findBestByText(merged, preferredMode: ScanMode.fresh);
  }
}
