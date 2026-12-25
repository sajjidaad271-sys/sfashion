import 'package:flutter/material.dart';

/// Who is signed in. Build it from your user record.
@immutable
class AccountUser {
  const AccountUser({required this.name, required this.contact, this.photo});

  final String name;

  /// Email or phone number.
  final String contact;

  /// The illustration of the design is shown when this is null.
  final ImageProvider? photo;
}

/// One line of the menu.
@immutable
class AccountItem {
  const AccountItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count = 0,
  }) : switchValue = null;

  /// A line with a switch; [onTap] should flip the value.
  const AccountItem.toggle({
    required this.icon,
    required this.label,
    required this.onTap,
    required bool value,
  })  : count = 0,
        switchValue = value;

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Small number before the arrow, hidden when it is 0.
  final int count;
  final bool? switchValue;
}
