import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../repositories/local_food_repository.dart';
import '../repositories/scan_history_repository.dart';
import '../services/consent_repository.dart';
import '../services/scan_analyzer.dart';
import 'pages/history_page.dart';
import 'pages/scan_page.dart';
import 'widgets/banner_ad_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    this.foodRepository,
    this.historyRepository,
    this.analyzer,
    this.consentRepository,
    super.key,
  });

  final LocalFoodRepository? foodRepository;
  final ScanHistoryRepository? historyRepository;
  final ScanAnalyzer? analyzer;
  final ConsentRepository? consentRepository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LocalFoodRepository _foodRepository;
  late final ScanHistoryRepository _historyRepository;
  late final ScanAnalyzer _analyzer;
  late final ConsentRepository _consentRepository;

  late final bool _ownsAnalyzer;

  int _selectedIndex = 0;
  int _historyVersion = 0;
  bool _adsEnabled = false;
  bool _consentReady = false;

  @override
  void initState() {
    super.initState();
    _foodRepository = widget.foodRepository ?? LocalFoodRepository();
    _historyRepository = widget.historyRepository ?? ScanHistoryRepository();
    _analyzer =
        widget.analyzer ?? ScanAnalyzer(foodRepository: _foodRepository);
    _consentRepository = widget.consentRepository ?? ConsentRepository();
    _ownsAnalyzer = widget.analyzer == null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepareAdsConsent());
    });
  }

  Future<void> _prepareAdsConsent() async {
    final bool? savedConsent = await _consentRepository.readAdsConsent();

    bool granted;
    if (savedConsent == null) {
      if (!mounted) {
        return;
      }
      final bool? decision = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('광고 표시 동의'),
            content: const Text(
              'foodScan은 무료 제공을 위해 배너 광고를 사용할 수 있습니다.\n'
              '광고 표시를 허용하시겠습니까?',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('거부'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('동의'),
              ),
            ],
          );
        },
      );

      granted = decision ?? false;
      await _consentRepository.saveAdsConsent(granted);
    } else {
      granted = savedConsent;
    }

    if (granted) {
      await MobileAds.instance.initialize();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _adsEnabled = granted;
      _consentReady = true;
    });
  }

  void _handleHistoryUpdated() {
    setState(() {
      _historyVersion++;
    });
  }

  @override
  void dispose() {
    if (_ownsAnalyzer) {
      unawaited(_analyzer.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      ScanPage(
        analyzer: _analyzer,
        historyRepository: _historyRepository,
        onHistoryUpdated: _handleHistoryUpdated,
      ),
      HistoryPage(
        historyRepository: _historyRepository,
        historyVersion: _historyVersion,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('foodScan'),
        centerTitle: false,
      ),
      body: Column(
        children: <Widget>[
          if (!_consentReady)
            const LinearProgressIndicator(
              minHeight: 2,
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
          BannerAdPanel(enabled: _adsEnabled && _consentReady),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int value) {
          setState(() {
            _selectedIndex = value;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner),
            label: '스캔',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '히스토리',
          ),
        ],
      ),
    );
  }
}
