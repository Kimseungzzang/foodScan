import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/food_item.dart';
import '../models/food_scan_result.dart';
import '../repositories/local_food_repository.dart';

class ScanAnalyzer {
  ScanAnalyzer({
    required this.foodRepository,
    BarcodeScanner? barcodeScanner,
    TextRecognizer? textRecognizer,
    ImageLabeler? imageLabeler,
  })  : _barcodeScanner = barcodeScanner ??
            BarcodeScanner(formats: <BarcodeFormat>[BarcodeFormat.all]),
        _textRecognizer = textRecognizer ?? TextRecognizer(),
        _imageLabeler = imageLabeler ??
            ImageLabeler(
              options: ImageLabelerOptions(confidenceThreshold: 0.3),
            );

  final LocalFoodRepository foodRepository;
  final BarcodeScanner _barcodeScanner;
  final TextRecognizer _textRecognizer;
  final ImageLabeler _imageLabeler;

  Future<FoodScanResult> analyze({
    required String imagePath,
    required ScanMode mode,
  }) async {
    await foodRepository.ensureLoaded();

    final InputImage image = InputImage.fromFilePath(imagePath);

    if (mode == ScanMode.packaged) {
      final FoodScanResult? packagedResult =
          await _analyzePackaged(image: image, mode: mode);
      if (packagedResult != null) {
        return packagedResult;
      }
      return FoodScanResult(
        name: '알 수 없는 포장 식품',
        calories: null,
        mode: mode,
        method: DetectionMethod.unknown,
        confidence: 0,
        details: '바코드/OCR에서 일치 데이터를 찾지 못했습니다.',
        scannedAt: DateTime.now(),
      );
    }

    final FoodScanResult? freshResult =
        await _analyzeFresh(image: image, mode: mode);
    if (freshResult != null) {
      return freshResult;
    }

    return FoodScanResult(
      name: '알 수 없는 음식',
      calories: null,
      mode: mode,
      method: DetectionMethod.unknown,
      confidence: 0,
      details: '이미지 라벨/OCR에서 일치 데이터를 찾지 못했습니다.',
      scannedAt: DateTime.now(),
    );
  }

  Future<FoodScanResult?> _analyzePackaged({
    required InputImage image,
    required ScanMode mode,
  }) async {
    final List<Barcode> barcodes = await _barcodeScanner.processImage(image);
    for (final Barcode barcode in barcodes) {
      final String? code = barcode.rawValue?.trim();
      if (code == null || code.isEmpty) {
        continue;
      }
      final FoodItem? matched = await foodRepository.findByBarcode(code);
      if (matched != null) {
        return FoodScanResult(
          name: matched.name,
          calories: matched.calories,
          mode: mode,
          method: DetectionMethod.barcode,
          confidence: 0.98,
          barcode: code,
          details: '바코드 매칭 성공',
          scannedAt: DateTime.now(),
        );
      }
    }

    final RecognizedText recognized = await _textRecognizer.processImage(image);
    final String text = recognized.text;
    final FoodItem? matchedByText = await foodRepository.findBestByText(text,
        preferredMode: ScanMode.packaged);
    final double? caloriesFromText = extractCaloriesFromText(text);

    if (matchedByText != null || caloriesFromText != null) {
      return FoodScanResult(
        name: matchedByText?.name ?? '포장 식품',
        calories: caloriesFromText ?? matchedByText?.calories,
        mode: mode,
        method: DetectionMethod.ocr,
        confidence: matchedByText != null ? 0.74 : 0.55,
        details: 'OCR 텍스트 분석 결과',
        scannedAt: DateTime.now(),
      );
    }

    return null;
  }

  Future<FoodScanResult?> _analyzeFresh({
    required InputImage image,
    required ScanMode mode,
  }) async {
    final List<ImageLabel> labels = await _imageLabeler.processImage(image);
    final List<String> labelTexts =
        labels.map((ImageLabel e) => e.label.toLowerCase()).toList();

    final FoodItem? matchedByLabel =
        await foodRepository.findBestByLabels(labelTexts);

    if (matchedByLabel != null) {
      final double confidence =
          labels.isNotEmpty ? labels.first.confidence : 0.6;
      return FoodScanResult(
        name: matchedByLabel.name,
        calories: matchedByLabel.calories,
        mode: mode,
        method: DetectionMethod.imageLabel,
        confidence: confidence,
        details: labelTexts.take(3).join(', '),
        scannedAt: DateTime.now(),
      );
    }

    final RecognizedText recognized = await _textRecognizer.processImage(image);
    final String text = recognized.text;
    final FoodItem? matchedByText = await foodRepository.findBestByText(text,
        preferredMode: ScanMode.fresh);

    if (matchedByText != null) {
      return FoodScanResult(
        name: matchedByText.name,
        calories: matchedByText.calories,
        mode: mode,
        method: DetectionMethod.ocr,
        confidence: 0.5,
        details: '라벨 인식 실패 후 OCR fallback',
        scannedAt: DateTime.now(),
      );
    }

    return null;
  }

  static double? extractCaloriesFromText(String text) {
    if (text.trim().isEmpty) {
      return null;
    }

    final RegExp kcalPattern = RegExp(
        r'(\d{1,4}(?:[\.,]\d{1,2})?)\s*(kcal|calories?|칼로리)',
        caseSensitive: false);
    final RegExpMatch? match = kcalPattern.firstMatch(text);
    if (match == null) {
      return null;
    }

    final String? raw = match.group(1);
    if (raw == null) {
      return null;
    }

    return double.tryParse(raw.replaceAll(',', '.'));
  }

  Future<void> dispose() async {
    await _barcodeScanner.close();
    await _textRecognizer.close();
    await _imageLabeler.close();
  }
}
