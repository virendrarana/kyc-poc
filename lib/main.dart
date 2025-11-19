import 'package:flutter/material.dart';
import 'package:kyc_sdk/kyc_sdk.dart';

import 'widgets/kyc_event_log_panel.dart';
import 'widgets/kyc_intro_card.dart';

void main() {
  runApp(const KycPocApp());
}

class KycPocApp extends StatelessWidget {
  const KycPocApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1D3557),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'KYC SDK POC',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        appBarTheme: baseTheme.appBarTheme.copyWith(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: baseTheme.colorScheme.onSurface,
          centerTitle: false,
        ),
        cardTheme: baseTheme.cardTheme.copyWith(
          elevation: 4,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const KycPocHomeScreen(),
    );
  }
}

class KycPocHomeScreen extends StatefulWidget {
  const KycPocHomeScreen({super.key});

  @override
  State<KycPocHomeScreen> createState() => _KycPocHomeScreenState();
}

class _KycPocHomeScreenState extends State<KycPocHomeScreen> {
  final List<KycEvent> _events = <KycEvent>[];
  KycResult? _lastResult;
  bool _isKycInProgress = false;

  /// Handles all SDK lifecycle events (onEvent callback).
  void _handleSdkEvent(KycEvent event) {
    // Defer state update to the next frame to avoid "setState during build"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        // Newest events at the top
        _events.insert(0, event);
      });
    });

    debugPrint('[KYC SDK EVENT] ${event.type.name} – ${event.message}');
  }

  /// Handles the final KYC flow result (onCompleted callback).
  void _handleSdkCompleted(KycResult result) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _lastResult = result;
        _isKycInProgress = false;
      });

      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            result.success
                ? 'KYC flow completed successfully.'
                : 'KYC flow ended: ${result.message}',
          ),
        ),
      );
    });
  }

  /// Launches the KYC flow via the SDK.
  Future<void> _startKyc(KycMode mode) async {
    if (_isKycInProgress) return;

    setState(() {
      _isKycInProgress = true;
    });

    final result = await KycSdk.startKycFlow(
      context,
      config: KycSdkConfig(
        userId: 'USER_12345',
        mode: mode,
        primaryColor: const Color(0xFF1D3557),
        accentColor: const Color(0xFFE63946),
        onEvent: _handleSdkEvent,
        onCompleted: _handleSdkCompleted,
      ),
    );

    if (!mounted) return;

    // Keep last result in sync with the Future outcome as well.
    setState(() {
      _lastResult = result;
      _isKycInProgress = false;
    });
  }

  /// Clears all collected callbacks and last result.
  void _clearLogs() {
    setState(() {
      _events.clear();
      _lastResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1D3557),
                    Color(0xFFE63946),
                  ],
                ),
              ),
              child: const Icon(
                Icons.extension_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'KYC SDK – Plug & Play',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (_events.isNotEmpty || _lastResult != null)
            TextButton.icon(
              onPressed: _clearLogs,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Clear logs'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 950;

            if (isWide) {
              // Side-by-side layout for larger screens
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: KycIntroCard(
                      isKycInProgress: _isKycInProgress,
                      onStartVerify: () => _startKyc(KycMode.verify),
                      onStartUpdate: () => _startKyc(KycMode.update),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: KycEventLogPanel(
                      events: _events,
                      lastResult: _lastResult,
                    ),
                  ),
                ],
              );
            }

            // Stacked layout for mobile
            return SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  KycIntroCard(
                    isKycInProgress: _isKycInProgress,
                    onStartVerify: () => _startKyc(KycMode.verify),
                    onStartUpdate: () => _startKyc(KycMode.update),
                  ),
                  const SizedBox(height: 16),
                  KycEventLogPanel(
                    events: _events,
                    lastResult: _lastResult,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
