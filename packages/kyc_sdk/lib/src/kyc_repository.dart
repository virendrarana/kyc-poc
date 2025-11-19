import 'dart:async';

/// Simple mock data structure to hold KYC request payload.
class KycUserData {
  final String fullName;
  final String pan;
  final DateTime dob;

  KycUserData({
    required this.fullName,
    required this.pan,
    required this.dob,
  });
}

/// Simple mock representation of a captured photo.
class KycPhoto {
  final String id;
  final String description;

  KycPhoto({
    required this.id,
    required this.description,
  });
}

/// Mocked backend response
class KycBackendResponse {
  final bool success;
  final String message;

  KycBackendResponse({
    required this.success,
    required this.message,
  });
}

/// Repository that simulates API calls with Future.delayed.
class KycRepository {
  Future<KycBackendResponse> fetchExistingKycStatus(String userId) async {
    await Future.delayed(const Duration(milliseconds: 600));

    return KycBackendResponse(
      success: true,
      message: 'Existing KYC record found for user $userId (mocked).',
    );
  }

  Future<KycBackendResponse> submitUserData(KycUserData data) async {
    await Future.delayed(const Duration(milliseconds: 900));

    // Mock validation logic
    if (data.pan.length == 10) {
      return KycBackendResponse(
        success: true,
        message:
        'User data validated. OTP has been sent to your registered mobile.',
      );
    } else {
      return KycBackendResponse(
        success: false,
        message: 'Invalid PAN number. Please re-check and try again.',
      );
    }
  }

  /// Mock photo upload – in a real implementation this would send
  /// a multipart/file payload to the backend.
  Future<KycBackendResponse> uploadPhoto(KycPhoto photo) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Always succeed for POC, but we keep the shape same
    return KycBackendResponse(
      success: true,
      message: 'Photo "${photo.description}" uploaded successfully (mock).',
    );
  }

  Future<KycBackendResponse> verifyOtp(String otp) async {
    await Future.delayed(const Duration(milliseconds: 900));

    // Simple mock rule: 123456 is success
    if (otp == '123456') {
      return KycBackendResponse(
        success: true,
        message: 'KYC verification successful (mocked).',
      );
    } else {
      return KycBackendResponse(
        success: false,
        message: 'Incorrect OTP. Please use 123456 for a success demo.',
      );
    }
  }
}
