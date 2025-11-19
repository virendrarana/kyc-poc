import 'package:flutter/material.dart';
import 'package:kyc_sdk/src/ui/basic_details_step.dart';
import 'package:kyc_sdk/src/ui/kyc_footer.dart';
import 'package:kyc_sdk/src/ui/kyc_header.dart';
import 'package:kyc_sdk/src/ui/kyc_info_banner.dart';
import 'package:kyc_sdk/src/ui/kyc_liveliness_step.dart';
import 'package:kyc_sdk/src/ui/kyc_status_pill.dart';
import 'package:kyc_sdk/src/ui/kyc_step_indicator.dart';
import 'package:kyc_sdk/src/ui/otp_step.dart';
import 'package:kyc_sdk/src/ui/photo_capture_step.dart';
import 'package:kyc_sdk/src/ui/result_step.dart';
import 'package:kyc_sdk/src/ui/kyc_document_step.dart'; // 👈 NEW

import '../kyc_repository.dart';
import '../kyc_sdk_config.dart';


class KycFlowScreen extends StatefulWidget {
  final KycSdkConfig config;
  final KycRepository repository;

  const KycFlowScreen({
    super.key,
    required this.config,
    required this.repository,
  });

  @override
  State<KycFlowScreen> createState() => _KycFlowScreenState();
}

class _KycFlowScreenState extends State<KycFlowScreen> {
  int _step = 0;
  bool _isLoading = false;

  // Existing KYC status (for update mode)
  bool _isStatusLoading = false;
  String? _existingStatusMessage;

  // Step 1 fields
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  DateTime? _selectedDob;

  // Step 2 (Photo)
  bool _hasCapturedPhoto = false;

  // Step 3 (OTP)
  final _otpCtrl = TextEditingController();

  String? _errorText;
  String? _infoMessage;
  String? _lastEventLabel;

  // Document OCR result (Step 1.5)
  KycDocumentInfo? _documentInfo;

  bool _livelinessPassed = false;


  @override
  void initState() {
    super.initState();
    _emitEvent(
      KycEventType.screenOpened,
      'KYC flow screen opened.',
    );
    _maybeFetchExistingStatus();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _panCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Color get primaryColor => widget.config.primaryColor;
  Color get accentColor => widget.config.accentColor;

  // --------- EVENT EMITTER ---------

  void _emitEvent(
      KycEventType type,
      String message, {
        Map<String, dynamic>? meta,
      }) {
    final event = KycEvent(
      type: type,
      message: message,
      meta: meta,
    );

    // Forward to parent app immediately
    widget.config.onEvent?.call(event);

    // Defer UI update to next frame to avoid "setState during build"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _lastEventLabel = message;
      });
    });
  }

  /// Helper to forward full KycEvent objects (used by document / liveliness steps)
  void _forwardSdkEvent(KycEvent event) {
    _emitEvent(event.type, event.message, meta: event.meta);
  }

  // --------- MOCK API CALLS ---------

  Future<void> _maybeFetchExistingStatus() async {
    if (widget.config.mode != KycMode.update) return;

    setState(() {
      _isStatusLoading = true;
    });

    _emitEvent(
      KycEventType.existingStatusFetched,
      'Fetching existing KYC status for user ${widget.config.userId}...',
    );

    final resp =
    await widget.repository.fetchExistingKycStatus(widget.config.userId);

    setState(() {
      _isStatusLoading = false;
      _existingStatusMessage = resp.message;
      _infoMessage = resp.message;
    });
  }

  Future<void> _submitUserDetails() async {
    if (!_formKey.currentState!.validate() || _selectedDob == null) {
      setState(() {
        _errorText =
        _selectedDob == null ? 'Please select your Date of Birth.' : null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
      _infoMessage = null;
    });

    final data = KycUserData(
      fullName: _nameCtrl.text.trim(),
      pan: _panCtrl.text.trim(),
      dob: _selectedDob!,
    );

    _emitEvent(
      KycEventType.userDataSubmitted,
      'Submitting user details to KYC backend...',
      meta: {'pan': data.pan},
    );

    final resp = await widget.repository.submitUserData(data);

    setState(() {
      _isLoading = false;
      _infoMessage = resp.message;
    });

    if (resp.success) {
      _emitEvent(
        KycEventType.userDataAccepted,
        'User details accepted. Proceed to document verification.',
      );
      setState(() {
        _step = 1; // 👉 go to Document step now (was photo earlier)
      });
    } else {
      _emitEvent(
        KycEventType.userDataRejected,
        'User details rejected by backend mock.',
      );
      setState(() {
        _errorText = resp.message;
      });
    }
  }

  Future<void> _capturePhotoMock() async {
    _emitEvent(
      KycEventType.photoCaptureStarted,
      'Opening mocked camera for photo capture.',
    );

    // For now we just simulate success instantly.
    setState(() {
      _hasCapturedPhoto = true;
      _errorText = null;
      _infoMessage = 'Photo captured (mock). Ready to upload.';
    });

    _emitEvent(
      KycEventType.photoCaptured,
      'Mock photo captured by user.',
    );
  }

  Future<void> _completePhotoStep() async {
    if (!_hasCapturedPhoto) {
      setState(() {
        _errorText = 'Please capture your photo before continuing.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
      _infoMessage = null;
    });

    _emitEvent(
      KycEventType.photoUploadStarted,
      'Uploading captured photo to backend (mock)...',
    );

    final photo = KycPhoto(
      id: 'mock-selfie-${widget.config.userId}',
      description: 'Selfie for user ${widget.config.userId}',
    );

    final resp = await widget.repository.uploadPhoto(photo);

    setState(() {
      _isLoading = false;
      _infoMessage = resp.message;
    });

    if (resp.success) {
      _emitEvent(
        KycEventType.photoUploadSuccess,
        'Photo uploaded successfully (mock). Proceeding to OTP.',
      );
      _emitEvent(
        KycEventType.otpRequested,
        'OTP request simulated for demo.',
      );
      setState(() {
        _step = 3;
        _infoMessage =
        'Photo uploaded (mock). Next, complete the liveliness check.';
      });
    } else {
      _emitEvent(
        KycEventType.photoUploadFailed,
        'Photo upload failed (mock).',
      );
      setState(() {
        _errorText = resp.message;
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCtrl.text.trim().isEmpty) {
      setState(() {
        _errorText = 'Please enter the OTP.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
      _infoMessage = null;
    });

    _emitEvent(
      KycEventType.otpRequested,
      'Verifying OTP with backend mock...',
    );

    final resp = await widget.repository.verifyOtp(_otpCtrl.text.trim());

    setState(() {
      _isLoading = false;
      _infoMessage = resp.message;
    });

    if (resp.success) {
      _emitEvent(
        KycEventType.otpVerified,
        'OTP verified successfully.',
      );
      setState(() {
        _step = 5; // 👉 Result step index shifted (was 3 earlier)
      });
    } else {
      _emitEvent(
        KycEventType.otpFailed,
        'OTP verification failed.',
      );
      setState(() {
        _errorText = resp.message;
      });
    }
  }

  void _finishFlow({required bool success, required String message}) {
    if (success) {
      _emitEvent(
        KycEventType.completed,
        'KYC flow completed successfully.',
      );
    } else {
      _emitEvent(
        KycEventType.cancelled,
        'KYC flow cancelled by user.',
      );
    }

    Navigator.of(context).pop(
      KycResult(success: success, message: message),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initialDate = DateTime(now.year - 25, now.month, now.day);

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              primary: primaryColor,
              secondary: accentColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedDob = selected;
      });
    }
  }

  // --------- UI ---------

  @override
  Widget build(BuildContext context) {
    final modeText = widget.config.mode == KycMode.verify
        ? 'KYC Verification'
        : 'KYC Update';

    return Scaffold(
      backgroundColor: primaryColor.withOpacity(0.98),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryColor.withOpacity(0.98),
                Colors.white,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: _buildCard(modeText),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String modeText) {
    return Card(
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      shadowColor: Colors.black.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KycHeader(
              title: modeText,
              subtitle:
              'Securely verify your identity in a few simple steps.',
              primaryColor: primaryColor,
              accentColor: accentColor,
              onClose: () => _finishFlow(
                success: false,
                message: 'User cancelled KYC flow.',
              ),
            ),
            const SizedBox(height: 12),
            KycStepIndicator(
              totalSteps: 6,
              currentStep: _step,
              primaryColor: primaryColor,
              accentColor: accentColor,
            ),
            const SizedBox(height: 8),
            if (_isStatusLoading) const LinearProgressIndicator(minHeight: 2),
            if (_existingStatusMessage != null && !_isStatusLoading)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: KycInfoBanner(
                  text: _existingStatusMessage!,
                  color: Colors.blue.shade50,
                  icon: Icons.shield_moon_outlined,
                ),
              ),
            const SizedBox(height: 12),
            if (_lastEventLabel != null)
              Align(
                alignment: Alignment.centerLeft,
                child: KycStatusPill(
                  text: _lastEventLabel!,
                  color: primaryColor,
                ),
              ),
            const SizedBox(height: 10),
            if (_infoMessage != null)
              KycInfoBanner(
                text: _infoMessage!,
                color: Colors.green.shade50,
                icon: Icons.info_outline,
              ),
            if (_errorText != null)
              KycInfoBanner(
                text: _errorText!,
                color: Colors.red.shade50,
                icon: Icons.error_outline,
              ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildStepContent(),
            ),
            const SizedBox(height: 16),
            const KycFooter(
              versionLabel: 'v0.0.1 (mock)',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
      // Basic details
        return BasicDetailsStep(
          key: const ValueKey('step_0'),
          formKey: _formKey,
          nameController: _nameCtrl,
          panController: _panCtrl,
          selectedDob: _selectedDob,
          primaryColor: primaryColor,
          isLoading: _isLoading,
          onPickDob: _pickDob,
          onCancel: () => _finishFlow(
            success: false,
            message: 'User cancelled KYC flow.',
          ),
          onContinue: _submitUserDetails,
        );

      case 1:
      // NEW: Document step (mock OCR)
        return KycDocumentStep(
          key: const ValueKey('step_1'),
          onEvent: _forwardSdkEvent,
          onCompleted: (info) {
            setState(() {
              _documentInfo = info;
              _step = 2;
              _errorText = null;
              _infoMessage =
              'Document details extracted (mock). Proceed to photo capture.';
            });
          },
        );

      case 2:
      // Photo capture
        return PhotoCaptureStep(
          key: const ValueKey('step_2'),
          hasCapturedPhoto: _hasCapturedPhoto,
          isUploading: _isLoading,
          primaryColor: primaryColor,
          onCaptureMock: _capturePhotoMock,
          onBack: () {
            setState(() {
              _step = 1; // 👉 back to document step
              _errorText = null;
              _infoMessage = null;
            });
          },
          onContinue: _completePhotoStep,
        );

      case 3:
      // NEW: Liveliness check
        return KycLivelinessStep(
          key: const ValueKey('step_3'),
          primaryColor: primaryColor,
          onBack: () {
            setState(() {
              _step = 2; // back to photo step
              _errorText = null;
              _infoMessage = null;
            });
          },
          onEvent: _forwardSdkEvent,
          onCompleted: (bool passed) {
            setState(() {
              _livelinessPassed = passed;
            });

            if (passed) {
              _emitEvent(
                KycEventType.livelinessPassed,
                'Liveliness check passed.',
              );
              _emitEvent(
                KycEventType.otpRequested,
                'OTP request simulated for demo.',
              );
              setState(() {
                _step = 4; // move to OTP
                _errorText = null;
                _infoMessage =
                'Liveliness passed. OTP has been sent to your mobile (mock).';
              });
            } else {
              _emitEvent(
                KycEventType.livelinessFailed,
                'Liveliness check failed.',
              );
              setState(() {
                _errorText =
                'Liveliness check failed (mock). You can retry or cancel.';
              });
            }
          },
        );


      case 4:
      // OTP
        return OtpStep(
          key: const ValueKey('step_3'),
          otpController: _otpCtrl,
          primaryColor: primaryColor,
          isLoading: _isLoading,
          onBack: () {
            setState(() {
              _step = 2; // 👉 back to photo step
              _errorText = null;
              _infoMessage = null;
            });
          },
          onVerify: _verifyOtp,
        );

      case 5:
      default:
      // Result
        return ResultStep(
          key: const ValueKey('step_4'),
          primaryColor: primaryColor,
          accentColor: accentColor,
          mode: widget.config.mode,
          onDone: () => _finishFlow(
            success: true,
            message: widget.config.mode == KycMode.update
                ? 'KYC Updated'
                : 'KYC Verified',
          ),
        );
    }
  }
}
