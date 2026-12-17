import 'package:flutter/material.dart';

class DemoRoleButton extends StatelessWidget {
  const DemoRoleButton({
    super.key,
    required this.title,
    required this.person,
    required this.onPressed,
  });

  final String title;
  final String person;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(86),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        foregroundColor: const Color(0xFF111111),
        side: const BorderSide(color: Color(0xFFC9D1D2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '($person)',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
