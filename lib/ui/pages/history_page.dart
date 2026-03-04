import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/scan_history_item.dart';
import '../../repositories/scan_history_repository.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    required this.historyRepository,
    required this.historyVersion,
    super.key,
  });

  final ScanHistoryRepository historyRepository;
  final int historyVersion;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<ScanHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = widget.historyRepository.load();
  }

  @override
  void didUpdateWidget(covariant HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.historyVersion != widget.historyVersion) {
      _reload();
    }
  }

  void _reload() {
    setState(() {
      _historyFuture = widget.historyRepository.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<ScanHistoryItem>>(
        future: _historyFuture,
        builder: (BuildContext context,
            AsyncSnapshot<List<ScanHistoryItem>> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<ScanHistoryItem> items =
              snapshot.data ?? <ScanHistoryItem>[];

          if (items.isEmpty) {
            return Center(
              child: Text(
                '스캔 기록이 없습니다.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _historyFuture;
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final ScanHistoryItem item = items[index];
                return Card(
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          item.calories != null
                              ? '칼로리: ${item.calories!.toStringAsFixed(0)} kcal'
                              : '칼로리 정보 없음',
                        ),
                        Text(
                          '모드: ${item.mode.name} · 방식: ${item.method.name} · ${DateFormat('yyyy-MM-dd HH:mm').format(item.scannedAt)}',
                        ),
                        if (item.barcode != null) Text('바코드: ${item.barcode}'),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
