import 'package:flutter/material.dart';

class BasicDetailsStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController panController;
  final DateTime? selectedDob;
  final VoidCallback onPickDob;
  final VoidCallback onCancel;
  final VoidCallback onContinue;
  final bool isLoading;
  final Color primaryColor;

  const BasicDetailsStep({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.panController,
    required this.selectedDob,
    required this.onPickDob,
    required this.onCancel,
    required this.onContinue,
    required this.isLoading,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final dobText = selectedDob == null
        ? 'Select Date of Birth'
        : '${selectedDob!.day.toString().padLeft(2, '0')}-'
        '${selectedDob!.month.toString().padLeft(2, '0')}-'
        '${selectedDob!.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Basic Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your name, PAN, and date of birth exactly as per your official documents.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 16),
        Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g. Virendra Singh Rana',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter your full name.';
                  }
                  if (v.trim().length < 3) {
                    return 'Name looks too short.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: panController,
                decoration: const InputDecoration(
                  labelText: 'PAN',
                  hintText: 'ABCDE1234F',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
                maxLength: 10,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter your PAN.';
                  }
                  if (v.trim().length != 10) {
                    return 'PAN should be exactly 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: onPickDob,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: Colors.grey.shade700,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        dobText,
                        style: TextStyle(
                          fontSize: 14,
                          color: selectedDob == null
                              ? Colors.grey.shade500
                              : Colors.black,
                        ),
                      ),
                    ],
                  ),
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
                onPressed: isLoading ? null : onCancel,
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isLoading ? null : onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
                    : const Text('Continue'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
