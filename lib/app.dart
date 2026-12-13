import 'package:flutter/material.dart';
import 'package:trulink/models/scan_result.dart';
import 'package:trulink/screens/about_screen.dart';
import 'package:trulink/screens/history_screen.dart';
import 'package:trulink/screens/home_screen.dart';
import 'package:trulink/screens/result_screen.dart';
import 'package:trulink/screens/scanner_screen.dart';
import 'package:trulink/screens/splash_screen.dart';
import 'package:trulink/services/demo_scanner_service.dart';
import 'package:trulink/theme/app_theme.dart';
import 'package:trulink/widgets/bottom_navigation.dart';

/// Root widget of the TRULink mobile application.
class TruLinkApp extends StatefulWidget {
  const TruLinkApp({
    super.key,
    this.scannerService,
    this.splashDuration = const Duration(milliseconds: 1600),
    this.skipSplash = false,
  });

  final DemoScannerService? scannerService;
  final Duration splashDuration;
  final bool skipSplash;

  @override
  State<TruLinkApp> createState() => _TruLinkAppState();
}

class _TruLinkAppState extends State<TruLinkApp> {
  late final DemoScannerService _scannerService;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.scannerService == null;
    _scannerService = widget.scannerService ?? DemoScannerService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _scannerService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TRULink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: widget.skipSplash
          ? MainShell(scannerService: _scannerService)
          : _SplashGate(
              scannerService: _scannerService,
              splashDuration: widget.splashDuration,
            ),
    );
  }
}

class _SplashGate extends StatelessWidget {
  const _SplashGate({
    required this.scannerService,
    required this.splashDuration,
  });

  final DemoScannerService scannerService;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      duration: splashDuration,
      onComplete: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => MainShell(scannerService: scannerService),
          ),
        );
      },
    );
  }
}

/// Primary 4-tab navigation shell hosting Home, Scan, History, and About.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.scannerService,
  });

  final DemoScannerService scannerService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _openResultScreen(ScanResult result) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ResultScreen(
          result: result,
          onScanAnother: () {
            Navigator.of(routeContext).pop();
            _selectTab(1);
          },
          onBackToDashboard: () {
            Navigator.of(routeContext).pop();
            _selectTab(0);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            scannerService: widget.scannerService,
            onScanCompleted: _openResultScreen,
            onViewAllHistory: () => _selectTab(2),
            onOpenResult: _openResultScreen,
            onOpenAbout: () => _selectTab(3),
          ),
          ScannerScreen(
            scannerService: widget.scannerService,
            onScanCompleted: _openResultScreen,
          ),
          HistoryScreen(
            scannerService: widget.scannerService,
            onOpenResult: _openResultScreen,
            onGoToScanner: () => _selectTab(1),
          ),
          const AboutScreen(),
        ],
      ),
      bottomNavigationBar: TruLinkBottomNavigation(
        currentIndex: _currentIndex,
        onDestinationSelected: _selectTab,
      ),
    );
  }
}
