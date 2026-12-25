import 'package:flutter/material.dart';

import '../login/luxe_theme.dart';

/// Asks before something that cannot be undone. True when it is accepted.
Future<bool> confirmLuxe(
  BuildContext context, {
  required String title,
  required String message,
  required String accept,
  String refuse = 'Cancel',
}) async {
  final bool? answer = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x803A140A),
    builder: (BuildContext context) => AlertDialog(
      backgroundColor: LuxeColors.fieldTop,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: LuxeColors.gold),
      ),
      title: Text(title, style: LuxeText.body(19)),
      content: Text(
        message,
        style: LuxeText.body(14, weight: FontWeight.w400),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(refuse, style: LuxeText.body(14)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            accept,
            style: LuxeText.body(
              14,
              color: LuxeColors.error,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  return answer ?? false;
}
