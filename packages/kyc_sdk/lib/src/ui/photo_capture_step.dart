import 'package:flutter/material.dart';

class PhotoCaptureStep extends StatelessWidget {
  final bool hasCapturedPhoto;
  final bool isUploading;
  final Color primaryColor;
  final VoidCallback onCaptureMock;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  const PhotoCaptureStep({
    super.key,
    required this.hasCapturedPhoto,
    required this.isUploading,
    required this.primaryColor,
    required this.onCaptureMock,
    required this.onBack,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
    hasCapturedPhoto ? primaryColor : Colors.grey.shade300;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Capture Photo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'For this POC, we simulate a photo capture.\n'
              'In a real implementation this would open the device camera for a selfie or document scan.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
            color: hasCapturedPhoto
                ? primaryColor.withOpacity(0.04)
                : Colors.grey.shade50,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasCapturedPhoto
                    ? Icons.check_circle_outline
                    : Icons.camera_alt_outlined,
                size: 40,
                color: hasCapturedPhoto ? primaryColor : Colors.grey.shade600,
              ),
              const SizedBox(height: 8),
              Text(
                hasCapturedPhoto
                    ? 'Photo captured (mock). Ready to upload.'
                    : 'No photo captured yet.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: isUploading ? null : onCaptureMock,
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: Text(
                  hasCapturedPhoto ? 'Retake Photo (Mock)' : 'Capture Photo (Mock)',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isUploading ? null : onBack,
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed:
                isUploading ? null : onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isUploading
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
                    : const Text('Upload & Continue'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
