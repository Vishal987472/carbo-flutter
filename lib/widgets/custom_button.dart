import 'package:flutter/material.dart';


class CustomButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onPressed;


  const CustomButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onPressed,
  });


  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(text),
      onPressed: onPressed,
    );
  }
}