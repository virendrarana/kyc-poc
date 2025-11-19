import 'package:flutter/material.dart';

/// Mode in which the SDK is being used.
enum KycMode {
  verify,
  update,
}

/// Final result of the KYC flow.
class KycResult {
  final bool success;
  final String message;

  const KycResult({
    required this.success,
    required this.message,
  });

  @override
  String toString() => 'KycResult(success: $success, message: $message)';
}

/// Types of lifecycle events emitted by the SDK.
enum KycEventType {
  initialized,
  screenOpened,
  existingStatusFetched,
  userDataSubmitted,
  userDataAccepted,
  userDataRejected,
  photoCaptureStarted,
  photoCaptured,
  photoUploadStarted,
  photoUploadSuccess,
  photoUploadFailed,
  otpRequested,
  otpVerified,
  otpFailed,
  completed,
  cancelled,
  error,
  documentCaptureStarted,
  documentCaptured,
  ocrStarted,
  ocrCompleted,
  ocrFailed,

  livelinessStarted,
  livelinessInstructionRequested,
  livelinessInstructionCompleted,
  livelinessPassed,
  livelinessFailed,

}

class KycEvent {
  final KycEventType type;
  final String message;
  final DateTime timestamp;
  final Map<String, dynamic>? meta;

  KycEvent({
    required this.type,
    required this.message,
    DateTime? timestamp,
    this.meta,
  }) : timestamp = timestamp ?? DateTime.now();

  // Convenience constructors (add if you like this style)
  factory KycEvent.documentCaptureStarted(String docType) => KycEvent(
    type: KycEventType.documentCaptureStarted,
    message: 'Document capture started for $docType',
    meta: {'documentType': docType},
  );

  factory KycEvent.documentCaptured(String docType) => KycEvent(
    type: KycEventType.documentCaptured,
    message: 'Document image captured for $docType',
    meta: {'documentType': docType},
  );

  factory KycEvent.ocrStarted(String docType) => KycEvent(
    type: KycEventType.ocrStarted,
    message: 'OCR started for $docType',
    meta: {'documentType': docType},
  );

  factory KycEvent.ocrCompleted(Map<String, dynamic> extracted) => KycEvent(
    type: KycEventType.ocrCompleted,
    message: 'OCR completed successfully',
    meta: extracted,
  );

  factory KycEvent.ocrFailed(String reason) => KycEvent(
    type: KycEventType.ocrFailed,
    message: 'OCR failed: $reason',
  );

  factory KycEvent.livelinessStarted() => KycEvent(
    type: KycEventType.livelinessStarted,
    message: 'Liveliness check started.',
  );

  factory KycEvent.livelinessInstructionRequested(String id, String label) =>
      KycEvent(
        type: KycEventType.livelinessInstructionRequested,
        message: 'Liveliness instruction requested: $label',
        meta: {'instructionId': id, 'label': label},
      );

  factory KycEvent.livelinessInstructionCompleted(String id, String label) =>
      KycEvent(
        type: KycEventType.livelinessInstructionCompleted,
        message: 'Liveliness instruction completed: $label',
        meta: {'instructionId': id, 'label': label},
      );

  factory KycEvent.livelinessPassed() => KycEvent(
    type: KycEventType.livelinessPassed,
    message: 'Liveliness check passed.',
  );

  factory KycEvent.livelinessFailed(String reason) => KycEvent(
    type: KycEventType.livelinessFailed,
    message: 'Liveliness check failed: $reason',
    meta: {'reason': reason},
  );
}


/// Configuration that host app passes into the SDK.
class KycSdkConfig {
  final String userId;
  final KycMode mode;

  /// Let host tweak colors to match brand.
  final Color primaryColor;
  final Color accentColor;

  /// Optional lifecycle callback from SDK to host.
  final void Function(KycEvent event)? onEvent;

  /// Optional completion callback (SDK will also return [KycResult]).
  final void Function(KycResult result)? onCompleted;

  const KycSdkConfig({
    required this.userId,
    this.mode = KycMode.verify,
    this.primaryColor = const Color(0xFF1D3557),
    this.accentColor = const Color(0xFFE63946),
    this.onEvent,
    this.onCompleted,
  });
}


enum KycDocumentType {
  pan,
  aadhaar,
  passport,
  drivingLicense,
}

@immutable
class KycDocumentInfo {
  final KycDocumentType type;
  final String documentNumber;
  final String holderName;
  final String? dateOfBirth;
  final String? addressLine;

  const KycDocumentInfo({
    required this.type,
    required this.documentNumber,
    required this.holderName,
    this.dateOfBirth,
    this.addressLine,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'type': type.name,
      'documentNumber': documentNumber,
      'holderName': holderName,
      'dateOfBirth': dateOfBirth,
      'addressLine': addressLine,
    };
  }
}
