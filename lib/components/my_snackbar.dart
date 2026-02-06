import 'package:flutter/material.dart';

class MySnackBar {
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Theme.of(context).colorScheme.secondary),
        ),
        content: Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
