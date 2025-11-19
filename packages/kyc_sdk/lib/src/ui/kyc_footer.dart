import 'package:flutter/material.dart';

class KycFooter extends StatelessWidget {
  final String versionLabel;

  const KycFooter({
    super.key,
    required this.versionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Powered by KYC SDK',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              versionLabel,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
