import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kyc_sdk/kyc_sdk.dart';


typedef KycDocumentStepCompleted = void Function(KycDocumentInfo info);

class KycDocumentStep extends StatefulWidget {
  const KycDocumentStep({
    super.key,
    required this.onEvent,
    required this.onCompleted,
  });

  final void Function(KycEvent event) onEvent;
  final KycDocumentStepCompleted onCompleted;

  @override
  State<KycDocumentStep> createState() => _KycDocumentStepState();
}

class _KycDocumentStepState extends State<KycDocumentStep> {
  KycDocumentType _selectedType = KycDocumentType.pan;
  bool _isCapturing = false;
  bool _hasCaptured = false;
  bool _isRunningOcr = false;
  KycDocumentInfo? _extractedInfo;

  Future<void> _simulateCapture() async {
    if (_isCapturing || _isRunningOcr) return;

    setState(() {
      _isCapturing = true;
      _hasCaptured = false;
      _extractedInfo = null;
    });

    widget.onEvent(
      KycEvent.documentCaptureStarted(_selectedType.name.toUpperCase()),
    );

    // Simulate camera delay
    await Future<void>.delayed(const Duration(seconds: 1));

    setState(() {
      _isCapturing = false;
      _hasCaptured = true;
    });

    widget.onEvent(
      KycEvent.documentCaptured(_selectedType.name.toUpperCase()),
    );

    // Automatically run OCR after capture
    await _simulateOcr();
  }

  Future<void> _simulateOcr() async {
    setState(() {
      _isRunningOcr = true;
    });

    widget.onEvent(
      KycEvent.ocrStarted(_selectedType.name.toUpperCase()),
    );

    await Future<void>.delayed(const Duration(seconds: 2));

    // Mocked extracted info – you can later randomize or change per type
    final info = KycDocumentInfo(
      type: _selectedType,
      documentNumber: _selectedType == KycDocumentType.pan
          ? 'ABCDE1234F'
          : _selectedType == KycDocumentType.aadhaar
          ? '1234 5678 9012'
          : _selectedType == KycDocumentType.passport
          ? 'N1234567'
          : 'MH14 2024 567890',
      holderName: 'JOHN DOE',
      dateOfBirth: '1990-01-01',
      addressLine: '221B, Baker Street, Mumbai',
    );

    setState(() {
      _isRunningOcr = false;
      _extractedInfo = info;
    });

    widget.onEvent(
      KycEvent.ocrCompleted(info.toJson()),
    );

    // Notify parent (flow) that document step is complete
    widget.onCompleted(info);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isBusy = _isCapturing || _isRunningOcr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Document Verification',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Upload or capture a KYC document. The SDK will (mock) extract key '
              'details using OCR and pass them back to the host app.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 18),

        // Document type selector
        Text(
          'Select document type',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<KycDocumentType>(
          value: _selectedType,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: const [
            DropdownMenuItem(
              value: KycDocumentType.pan,
              child: Text('PAN Card'),
            ),
            DropdownMenuItem(
              value: KycDocumentType.aadhaar,
              child: Text('Aadhaar Card'),
            ),
            DropdownMenuItem(
              value: KycDocumentType.passport,
              child: Text('Passport'),
            ),
            DropdownMenuItem(
              value: KycDocumentType.drivingLicense,
              child: Text('Driving Licence'),
            ),
          ],
          onChanged: isBusy
              ? null
              : (value) {
            if (value != null) {
              setState(() {
                _selectedType = value;
              });
            }
          },
        ),

        const SizedBox(height: 18),

        // Capture / upload section
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capture or upload document',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isBusy ? null : _simulateCapture,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Capture'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy ? null : _simulateCapture,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Upload'),
                    ),
                  ),
                ],
              ),
              if (_isCapturing) ...[
                const SizedBox(height: 10),
                _buildStatusRow(
                  theme,
                  icon: Icons.photo_camera_back_outlined,
                  text: 'Capturing document image…',
                ),
              ] else if (_isRunningOcr) ...[
                const SizedBox(height: 10),
                _buildStatusRow(
                  theme,
                  icon: Icons.document_scanner_outlined,
                  text: 'Running OCR on the captured document…',
                ),
              ] else if (_hasCaptured && _extractedInfo != null) ...[
                const SizedBox(height: 10),
                _buildStatusRow(
                  theme,
                  icon: Icons.check_circle_outline,
                  text: 'Document processed successfully.',
                  color: Colors.green.shade700,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Extracted info preview
        if (_extractedInfo != null)
          _ExtractedInfoCard(info: _extractedInfo!),
      ],
    );
  }

  Widget _buildStatusRow(
      ThemeData theme, {
        required IconData icon,
        required String text,
        Color? color,
      }) {
    final c = color ?? Colors.grey.shade800;
    return Row(
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(c),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: c,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExtractedInfoCard extends StatelessWidget {
  const _ExtractedInfoCard({required this.info});

  final KycDocumentInfo info;

  String _typeLabel() {
    switch (info.type) {
      case KycDocumentType.pan:
        return 'PAN Card';
      case KycDocumentType.aadhaar:
        return 'Aadhaar Card';
      case KycDocumentType.passport:
        return 'Passport';
      case KycDocumentType.drivingLicense:
        return 'Driving Licence';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Extracted Document Details (mock)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.green.shade800,
            ),
          ),
          const SizedBox(height: 6),
          _row(theme, 'Document type', _typeLabel()),
          _row(theme, 'Document no.', info.documentNumber),
          _row(theme, 'Holder name', info.holderName),
          if (info.dateOfBirth != null)
            _row(theme, 'Date of birth', info.dateOfBirth!),
          if (info.addressLine != null)
            _row(theme, 'Address', info.addressLine!),
        ],
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
