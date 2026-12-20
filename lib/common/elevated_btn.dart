import 'package:flutter/material.dart';

class CommonElevatedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String title;
  final bool loading;
  final Color backgroundColor;
  final Color disabledBackgroundColor;
  final Color textColor;
  final double borderRadius;
  final double elevation;
  final double height;
  final double fontSize;

  const CommonElevatedButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.loading = false,
    this.backgroundColor = const Color(0xFF0F6E56),
    this.disabledBackgroundColor = const Color(0xFF5DCAA5),
    this.textColor = Colors.white,
    this.borderRadius = 14,
    this.elevation = 0,
    this.height = 50,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: disabledBackgroundColor,
          foregroundColor: textColor,
          elevation: elevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                title,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}
