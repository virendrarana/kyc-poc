import 'package:flutter/material.dart';

import 'kyc_repository.dart';
import 'kyc_sdk_config.dart';
import 'ui/kyc_flow_screen.dart';

class KycSdk {
  KycSdk._(); // private constructor

  /// Start the KYC flow as a full-screen route.
  static Future<KycResult> startKycFlow(
      BuildContext context, {
        required KycSdkConfig config,
      }) async {
    final repo = KycRepository();

    // Emit initialized event
    config.onEvent?.call(
      KycEvent(
        type: KycEventType.initialized,
        message:
        'KYC SDK initialized in mode: ${config.mode.name}, userId: ${config.userId}',
      ),
    );

    final result = await Navigator.of(context).push<KycResult>(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (_, __, ___) => KycFlowScreen(
          config: config,
          repository: repo,
        ),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );

    final finalResult = result ??
        const KycResult(
          success: false,
          message: 'User cancelled KYC flow.',
        );

    // Emit completed/cancelled event
    config.onEvent?.call(
      KycEvent(
        type:
        finalResult.success ? KycEventType.completed : KycEventType.cancelled,
        message: 'KYC flow ended. success=${finalResult.success}.',
        meta: {
          'message': finalResult.message,
        },
      ),
    );

    // Notify host via completion callback
    config.onCompleted?.call(finalResult);

    return finalResult;
  }
}
