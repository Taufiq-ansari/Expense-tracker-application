import 'package:flutter/material.dart';

class CommonTextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String title;
  final double fontsize;
  final Color textColor;
  final EdgeInsetsGeometry padding;

  const CommonTextButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.padding = EdgeInsets.zero,
    this.textColor = const Color(0xFF888780),
    this.fontsize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: padding,
        minimumSize: Size.zero,
        // tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        title,
        style: TextStyle(color: textColor, fontSize: fontsize),
      ),
    );
  }
}
