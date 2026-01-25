import 'package:doctor_finder/common_ui/button/orion_buttons.dart';
import 'package:flutter/material.dart';

class OrionDoctorSearchCard extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearchPressed;

  const OrionDoctorSearchCard({
    super.key,
    required this.controller,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText:
                    'Describe your symptoms, I\'ll find the right doctor for you...',
                hintStyle: TextStyle(color: Colors.grey.shade700),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400,
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade500,
                    width: 1,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 16),
            OrionAccentButton(
              label: 'Search Doctors',
              variant: ButtonSizeVariant.extraLarge,
              fontWeight: FontWeight.w600,
              onPressed: onSearchPressed,
            ),
          ],
        ),
      ),
    );
  }
}
