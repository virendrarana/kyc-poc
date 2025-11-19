// lib/src/ui/kyc_liveliness_step.dart

import 'package:flutter/material.dart';

import '../kyc_sdk_config.dart'; // contains KycEvent, KycEventType

class KycLivelinessStep extends StatefulWidget {
  const KycLivelinessStep({
    super.key,
    required this.primaryColor,
    required this.onBack,
    required this.onEvent,
    required this.onCompleted,
  });

  final Color primaryColor;

  /// Go back to the previous step (Photo)
  final VoidCallback onBack;

  /// Emit raw KycEvent to parent (so it can forward to host app)
  final void Function(KycEvent event) onEvent;

  /// Called when liveliness flow finishes in this step
  /// `passed == true` → success, `false` → fail
  final void Function(bool passed) onCompleted;

  @override
  State<KycLivelinessStep> createState() => _KycLivelinessStepState();
}

class _KycLivelinessStepState extends State<KycLivelinessStep> {
  bool _started = false;

  @override
  void initState() {
    super.initState();

    // Avoid setState / parent event emission during build:
    // defer to next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startIfNeeded();
    });
  }

  void _startIfNeeded() {
    if (_started) return;
    _started = true;

    widget.onEvent(
      KycEvent(
        type: KycEventType.livelinessStarted,
        message: 'Liveliness check started.',
      ),
    );
  }

  Future<void> _showInstructions() async {
    widget.onEvent(
      KycEvent(
        type: KycEventType.livelinessInstructionRequested,
        message: 'Liveliness instructions opened by user.',
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.face_retouching_natural_outlined,
                    color: widget.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Liveliness Instructions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'For the real SDK you’d run your camera-based liveliness flow. '
                    'In this POC we simply explain what would happen:',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              _InstructionRow(
                icon: Icons.camera_front_outlined,
                text: 'Align your face within the frame.',
              ),
              const SizedBox(height: 8),
              _InstructionRow(
                icon: Icons.remove_red_eye_outlined,
                text: 'Blink gently when asked.',
              ),
              const SizedBox(height: 8),
              _InstructionRow(
                icon: Icons.rotate_right_outlined,
                text: 'Turn your head left and right.',
              ),
              const SizedBox(height: 8),
              _InstructionRow(
                icon: Icons.tag_faces_outlined,
                text: 'Smile to confirm liveliness.',
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        );
      },
    );

    widget.onEvent(
      KycEvent(
        type: KycEventType.livelinessInstructionCompleted,
        message: 'Liveliness instructions closed by user.',
      ),
    );
  }

  void _complete(bool passed) {
    // Parent screen decides how to move to OTP / show error.
    widget.onCompleted(passed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Liveliness Check',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'For this POC we mock the liveliness engine. In a real integration, '
              'this step would open the camera and perform face / motion analysis. '
              'Use the buttons below to simulate pass / fail.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade50,
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.face_retouching_natural_outlined,
                size: 40,
                color: widget.primaryColor,
              ),
              const SizedBox(height: 8),
              Text(
                'Mock Camera Preview',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Imagine a real-time selfie preview here with liveliness prompts.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: const [
                  _ChipHint(text: 'Center your face'),
                  _ChipHint(text: 'Good lighting'),
                  _ChipHint(text: 'No masks / sunglasses'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton.icon(
              onPressed: _showInstructions,
              icon: const Icon(Icons.help_outline),
              label: const Text('View Instructions'),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton(
              onPressed: widget.onBack,
              child: const Text('Back'),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _complete(false),
              child: const Text('Simulate Fail'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _complete(true),
              child: const Text('Mark as Passed'),
            ),
          ],
        ),
      ],
    );
  }
}

class _InstructionRow extends StatelessWidget {
  const _InstructionRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.grey.shade700,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _ChipHint extends StatelessWidget {
  const _ChipHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
