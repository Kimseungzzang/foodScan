import 'package:flutter/material.dart';

import '../../models/food_scan_result.dart';

class ScanResultCard extends StatelessWidget {
  const ScanResultCard({required this.result, super.key});

  final FoodScanResult result;

  String _modeText(ScanMode mode) {
    switch (mode) {
      case ScanMode.fresh:
        return '일반 음식';
      case ScanMode.packaged:
        return '포장 음식';
    }
  }

  String _methodText(DetectionMethod method) {
    switch (method) {
      case DetectionMethod.barcode:
        return '바코드';
      case DetectionMethod.ocr:
        return 'OCR';
      case DetectionMethod.imageLabel:
        return '이미지 라벨';
      case DetectionMethod.unknown:
        return '알 수 없음';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '스캔 결과',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('음식명: ${result.name}'),
            const SizedBox(height: 4),
            Text(
              result.calories != null
                  ? '칼로리: ${result.calories!.toStringAsFixed(0)} kcal'
                  : '칼로리: 인식 실패',
            ),
            const SizedBox(height: 4),
            Text('모드: ${_modeText(result.mode)}'),
            const SizedBox(height: 4),
            Text('분석 방식: ${_methodText(result.method)}'),
            const SizedBox(height: 4),
            Text('신뢰도: ${(result.confidence * 100).toStringAsFixed(1)}%'),
            if (result.barcode != null) ...<Widget>[
              const SizedBox(height: 4),
              Text('바코드: ${result.barcode}'),
            ],
            if (result.details != null &&
                result.details!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text('상세: ${result.details}'),
            ],
          ],
        ),
      ),
    );
  }
}
