import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

enum AlertType { error, success, info, warning }

class CustomAlert {
  static void show({
    required BuildContext context,
    required String message,
    required String? title,
    AlertType type = AlertType.info,
    String? confirmText,
    VoidCallback? onConfirm,
  }) {
    Color bgColor;

    switch (type) {
      case AlertType.error:
        bgColor = Colors.red.shade400;
        break;
      case AlertType.success:
        bgColor = Colors.green.shade400;
        break;
      case AlertType.warning:
        bgColor = Colors.orange.shade400;
        break;
      case AlertType.info:
        bgColor = Colors.blue.shade400;
        break;
    }

    showDialog(
      context: context,
      barrierDismissible: false, // المستخدم لازم يضغط الزر
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title!,
                  style: TextStyle(
                    color: bgColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Gap(7),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bgColor,
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onConfirm != null) onConfirm();
                    },
                    child: Text(
                      confirmText ?? "OK",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
