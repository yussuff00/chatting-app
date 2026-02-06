import 'package:flutter/material.dart';

class CustomizedBtn extends StatelessWidget {
  final void Function()? onPressed;
  final Widget title;
  final Color color;
  const CustomizedBtn({
    super.key,
    required this.onPressed,
    required this.title,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: MaterialButton(
        padding: EdgeInsets.symmetric(vertical: 15),
        onPressed: onPressed,
        color: color,
        elevation: 0,
        child: title,
      ),
    );
  }
}
