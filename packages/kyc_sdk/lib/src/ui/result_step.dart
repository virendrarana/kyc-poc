import 'package:flutter/material.dart';
import 'package:kyc_sdk/kyc_sdk.dart';


class ResultStep extends StatelessWidget {
  final KycMode mode;
  final VoidCallback onDone;
  final Color primaryColor;
  final Color accentColor;

  const ResultStep({
    super.key,
    required this.mode,
    required this.onDone,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isUpdate = mode == KycMode.update;

    final title = isUpdate ? 'KYC Updated' : 'KYC Verified';
    final subtitle = isUpdate
        ? 'Your KYC details have been successfully updated.'
        : 'Your KYC verification is complete.\nYou are now ready to invest.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        Container(
          height: 72,
          width: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [primaryColor, accentColor],
            ),
          ),
          child: const Icon(
            Icons.check,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: onDone,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
