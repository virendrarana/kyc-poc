// lib/widgets/kyc_event_log_panel.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:kyc_sdk/kyc_sdk.dart';

class KycEventLogPanel extends StatefulWidget {
  const KycEventLogPanel({
    super.key,
    required this.events,
    required this.lastResult,
  });

  final List<KycEvent> events;
  final KycResult? lastResult;

  @override
  State<KycEventLogPanel> createState() => _KycEventLogPanelState();
}

class _KycEventLogPanelState extends State<KycEventLogPanel> {
  late final ScrollController _scrollController;
  final JsonEncoder _encoder = const JsonEncoder.withIndent('  ');

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant KycEventLogPanel oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Auto-scroll to bottom when new events are added
    if (widget.events.length != oldWidget.events.length &&
        _scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Build a label like "SUCCESS · KYC completed" *if* such a field exists.
  String _formatResultLabel(KycResult result) {
    final status = result.success ? 'SUCCESS' : 'FAILED';

    // We don't know exact shape of KycResult, so we *safely* try common fields.
    try {
      final dynamic dyn = result;

      // Try `message`
      final String? msg = dyn.message as String?;
      if (msg != null && msg.trim().isNotEmpty) {
        return '$status · $msg';
      }

      // Try `reason`
      final String? reason = dyn.reason as String?;
      if (reason != null && reason.trim().isNotEmpty) {
        return '$status · $reason';
      }
    } catch (_) {
      // ignore – fall back to plain status
    }

    return status;
  }

  Color _resultColor(KycResult result) {
    if (result.success) return Colors.green.shade600;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = widget.events;

    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.grey.shade50,
                Colors.grey.shade100,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min, // important in scroll views
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ───────── Header ─────────
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.blue.shade50,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.bolt,
                            size: 16,
                            color: Colors.blue.shade600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'SDK Callback Monitor',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (widget.lastResult != null)
                      _KycResultPill(
                        label: _formatResultLabel(widget.lastResult!),
                        color: _resultColor(widget.lastResult!),
                      ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade200,
                      ),
                      child: Icon(
                        Icons.developer_board_outlined,
                        size: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Every lifecycle event emitted by the SDK appears here with '
                  'type, message, timestamp and payload. Use this as a live '
                  'contract between the host app and the KYC SDK.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // ───────── Event list ─────────
                SizedBox(
                  height: 260,
                  child: events.isEmpty
                      ? _EmptyState(theme: theme)
                      : Scrollbar(
                          thumbVisibility: true,
                          controller: _scrollController,
                          child: ListView.separated(
                            controller: _scrollController,
                            itemCount: events.length,
                            separatorBuilder: (_, __) =>
                                Divider(height: 1, color: Colors.grey.shade200),
                            itemBuilder: (context, index) {
                              final event = events[index];
                              final prettyJson = _buildEventJson(event);

                              return _KycEventTile(
                                event: event,
                                prettyJson: prettyJson,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build JSON string for event so we NEVER see "Instance of 'KycEvent'".
  String _buildEventJson(KycEvent event) {
    // We know the shape from your model: type, message, timestamp, meta.
    final map = <String, dynamic>{
      'type': event.type.name,
      'message': event.message,
      'timestamp': event.timestamp.toIso8601String(),
      if (event.meta != null) 'meta': event.meta,
    };

    try {
      return _encoder.convert(map);
    } catch (_) {
      return map.toString();
    }
  }
}

class _KycResultPill extends StatelessWidget {
  const _KycResultPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withOpacity(0.06),
        border: Border.all(
          color: color.withOpacity(0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(
            label.startsWith('SUCCESS') ? Icons.check_circle : Icons.error,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.3,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.stream_outlined,
            size: 32,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'No events yet',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start the KYC flow to see realtime callbacks here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Single event tile with premium styling + pretty JSON payload.
class _KycEventTile extends StatefulWidget {
  const _KycEventTile({
    required this.event,
    required this.prettyJson,
  });

  final KycEvent event;
  final String prettyJson;

  @override
  State<_KycEventTile> createState() => _KycEventTileState();
}

class _KycEventTileState extends State<_KycEventTile> {
  bool _expanded = false;

  IconData _typeIcon() {
    switch (widget.event.type) {
      case KycEventType.initialized:
      case KycEventType.screenOpened:
        return Icons.play_circle_outline;

      case KycEventType.userDataSubmitted:
        return Icons.send;
      case KycEventType.userDataAccepted:
        return Icons.verified_user;
      case KycEventType.userDataRejected:
        return Icons.block;

      case KycEventType.documentCaptureStarted:
        return Icons.document_scanner_outlined;
      case KycEventType.documentCaptured:
        return Icons.description_outlined;
      case KycEventType.ocrStarted:
        return Icons.text_snippet_outlined;
      case KycEventType.ocrCompleted:
        return Icons.text_snippet;
      case KycEventType.ocrFailed:
        return Icons.text_snippet;

      case KycEventType.photoCaptureStarted:
        return Icons.camera_alt_outlined;
      case KycEventType.photoCaptured:
        return Icons.camera_enhance;
      case KycEventType.photoUploadStarted:
        return Icons.cloud_upload_outlined;
      case KycEventType.photoUploadSuccess:
        return Icons.cloud_done;
      case KycEventType.photoUploadFailed:
        return Icons.cloud_off;

      case KycEventType.livelinessStarted:
        return Icons.face_retouching_natural_outlined;
      case KycEventType.livelinessPassed:
        return Icons.mood;
      case KycEventType.livelinessFailed:
        return Icons.mood_bad;

      case KycEventType.otpRequested:
        return Icons.sms_outlined;
      case KycEventType.otpVerified:
        return Icons.check_circle;
      case KycEventType.otpFailed:
        return Icons.sms_failed_outlined;

      case KycEventType.existingStatusFetched:
        return Icons.assignment_turned_in;

      case KycEventType.completed:
        return Icons.flag;

      case KycEventType.cancelled:
        return Icons.cancel;

      case KycEventType.error:
        return Icons.error_outline;

      case KycEventType.livelinessInstructionRequested:
        return Icons.info_outline;
      case KycEventType.livelinessInstructionCompleted:
        return Icons.checklist_rtl;
    }
  }

  Color _typeColor() {
    switch (widget.event.type) {
      case KycEventType.initialized:
      case KycEventType.screenOpened:
      case KycEventType.existingStatusFetched:
      case KycEventType.userDataSubmitted:
      case KycEventType.documentCaptureStarted:
      case KycEventType.ocrStarted:
      case KycEventType.photoCaptureStarted:
      case KycEventType.photoUploadStarted:
      case KycEventType.otpRequested:
      case KycEventType.livelinessStarted:
        return Colors.blue.shade600;

      case KycEventType.userDataAccepted:
      case KycEventType.documentCaptured:
      case KycEventType.ocrCompleted:
      case KycEventType.photoUploadSuccess:
      case KycEventType.photoCaptured:
      case KycEventType.otpVerified:
      case KycEventType.livelinessPassed:
      case KycEventType.completed:
      case KycEventType.livelinessInstructionCompleted:
        return Colors.green.shade600;

      case KycEventType.userDataRejected:
      case KycEventType.ocrFailed:
      case KycEventType.photoUploadFailed:
      case KycEventType.otpFailed:
      case KycEventType.livelinessFailed:
      case KycEventType.error:
        return Colors.red.shade600;

      case KycEventType.cancelled:
        return Colors.grey.shade700;

      case KycEventType.livelinessInstructionRequested:
        return Colors.amber.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _typeColor();
    final event = widget.event;

    return InkWell(
      onTap: () => setState(() => _expanded = !_expanded),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ────── Top row: icon + type + timestamp + expand arrow ──────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon chip
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.08),
                  ),
                  child: Icon(
                    _typeIcon(),
                    size: 18,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                // Type + message
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.type.name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatShortTimestamp(event.timestamp),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: Colors.grey.shade500,
                    ),
                  ],
                ),
              ],
            ),

            // ────── Pretty JSON payload ──────
            AnimatedCrossFade(
              crossFadeState: _expanded
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 200),
              firstChild: Padding(
                padding: const EdgeInsets.only(top: 8, left: 44),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.shade200,
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      widget.prettyJson,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.3,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),
              ),
              secondChild: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  String _formatShortTimestamp(DateTime ts) {
    final hours = ts.hour.toString().padLeft(2, '0');
    final mins = ts.minute.toString().padLeft(2, '0');
    final secs = ts.second.toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }
}
