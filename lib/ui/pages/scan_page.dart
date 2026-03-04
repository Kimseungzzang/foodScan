import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../models/food_scan_result.dart';
import '../../models/scan_history_item.dart';
import '../../repositories/scan_history_repository.dart';
import '../../services/scan_analyzer.dart';
import '../widgets/scan_result_card.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({
    required this.analyzer,
    required this.historyRepository,
    required this.onHistoryUpdated,
    super.key,
  });

  final ScanAnalyzer analyzer;
  final ScanHistoryRepository historyRepository;
  final VoidCallback onHistoryUpdated;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  ScanMode _mode = ScanMode.fresh;
  bool _isLoading = false;
  String? _imagePath;
  String? _error;
  FoodScanResult? _result;

  Future<void> _pickAndAnalyze(ImageSource source) async {
    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1280,
      );

      if (image == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }

      setState(() {
        _imagePath = image.path;
        _result = null;
      });

      final FoodScanResult analyzed = await widget.analyzer.analyze(
        imagePath: image.path,
        mode: _mode,
      );

      await widget.historyRepository.add(
        ScanHistoryItem.fromResult(
          id: _uuid.v4(),
          result: analyzed,
          imagePath: image.path,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _result = analyzed;
      });
      widget.onHistoryUpdated();
    } catch (e) {
      if (!mounted) {
        return;
      }
      debugPrint('Scan analyze error: $e');
      setState(() {
        _error = '스캔 중 오류가 발생했습니다. 다시 시도해주세요.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildModeSelector() {
    return Wrap(
      spacing: 8,
      children: <Widget>[
        ChoiceChip(
          label: const Text('일반 음식'),
          selected: _mode == ScanMode.fresh,
          onSelected: (_) {
            setState(() {
              _mode = ScanMode.fresh;
            });
          },
        ),
        ChoiceChip(
          label: const Text('포장 음식'),
          selected: _mode == ScanMode.packaged,
          onSelected: (_) {
            setState(() {
              _mode = ScanMode.packaged;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '카메라 또는 갤러리에서 이미지를 선택하면\n음식 이름/칼로리를 추정합니다.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            _buildModeSelector(),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndAnalyze(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('카메라 촬영'),
                ),
                OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndAnalyze(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('갤러리 선택'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_imagePath!),
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
            if (_isLoading) ...<Widget>[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_error != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_result != null) ...<Widget>[
              const SizedBox(height: 16),
              ScanResultCard(result: _result!),
            ],
            const SizedBox(height: 12),
            Text(
              '※ 칼로리는 로컬 데이터 및 이미지 분석 기반 추정치입니다.\n※ 의료 진단/치료 목적이 아닌 참고용 정보입니다.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
