enum ScanMode {
  fresh,
  packaged,
}

enum DetectionMethod {
  barcode,
  ocr,
  imageLabel,
  unknown,
}

class FoodScanResult {
  const FoodScanResult({
    required this.name,
    required this.mode,
    required this.method,
    required this.confidence,
    required this.scannedAt,
    this.calories,
    this.details,
    this.barcode,
  });

  final String name;
  final double? calories;
  final ScanMode mode;
  final DetectionMethod method;
  final double confidence;
  final String? details;
  final String? barcode;
  final DateTime scannedAt;

  bool get hasCalories => calories != null;
}
