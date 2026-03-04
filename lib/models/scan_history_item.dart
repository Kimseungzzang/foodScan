import 'food_scan_result.dart';

class ScanHistoryItem {
  const ScanHistoryItem({
    required this.id,
    required this.name,
    required this.scannedAt,
    required this.mode,
    required this.method,
    this.calories,
    this.confidence,
    this.imagePath,
    this.barcode,
  });

  final String id;
  final String name;
  final double? calories;
  final DateTime scannedAt;
  final ScanMode mode;
  final DetectionMethod method;
  final double? confidence;
  final String? imagePath;
  final String? barcode;

  factory ScanHistoryItem.fromResult({
    required String id,
    required FoodScanResult result,
    String? imagePath,
  }) {
    return ScanHistoryItem(
      id: id,
      name: result.name,
      calories: result.calories,
      scannedAt: result.scannedAt,
      mode: result.mode,
      method: result.method,
      confidence: result.confidence,
      imagePath: imagePath,
      barcode: result.barcode,
    );
  }

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) {
    return ScanHistoryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: (json['calories'] as num?)?.toDouble(),
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      mode: ScanMode.values.firstWhere(
        (ScanMode e) => e.name == json['mode'],
        orElse: () => ScanMode.fresh,
      ),
      method: DetectionMethod.values.firstWhere(
        (DetectionMethod e) => e.name == json['method'],
        orElse: () => DetectionMethod.unknown,
      ),
      confidence: (json['confidence'] as num?)?.toDouble(),
      imagePath: json['imagePath'] as String?,
      barcode: json['barcode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'calories': calories,
      'scannedAt': scannedAt.toIso8601String(),
      'mode': mode.name,
      'method': method.name,
      'confidence': confidence,
      'imagePath': imagePath,
      'barcode': barcode,
    };
  }
}
