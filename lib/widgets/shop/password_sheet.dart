import 'package:flutter/material.dart';

import '../home/home_controls.dart';
import '../home/home_motion.dart';
import '../login/luxe_theme.dart';
import 'luxe_input.dart';

/// Changes a password. [onSave] throws an [Exception] with a readable message
/// when it fails. True when the password was changed.
Future<bool> showPasswordSheet(
  BuildContext context, {
  required Future<void> Function(String current, String next) onSave,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LuxeColors.fieldTop,
      barrierColor: const Color(0x803A140A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: LuxeColors.gold),
      ),
      builder: (BuildContext context) => _PasswordSheet(onSave: onSave),
    ) ??
    false;

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet({required this.onSave});

  final Future<void> Function(String current, String next) onSave;

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _again = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_current.text, _next.text);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$error'.replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    final String? error = _error;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        s(22),
        s(20),
        s(22),
        s(22) + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: Column(
            children: <Widget>[
              Text('Change Password', style: LuxeText.body(s(18))),
              SizedBox(height: s(14)),
              LuxeInput(
                label: 'Current password',
                controller: _current,
                obscure: true,
                textInputAction: TextInputAction.next,
                validator: (String? value) => value == null || value.isEmpty
                    ? 'Write the current password'
                    : null,
              ),
              SizedBox(height: s(10)),
              LuxeInput(
                label: 'New password',
                controller: _next,
                obscure: true,
                textInputAction: TextInputAction.next,
                validator: (String? value) {
                  if (value == null || value.length < 6) {
                    return 'At least 6 characters';
                  }
                  return value == _current.text
                      ? 'Choose a different password'
                      : null;
                },
              ),
              SizedBox(height: s(10)),
              LuxeInput(
                label: 'Repeat the new password',
                controller: _again,
                obscure: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                validator: (String? value) =>
                    value == _next.text ? null : 'The passwords are different',
              ),
              if (error != null)
                Padding(
                  padding: EdgeInsets.only(top: s(10)),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: LuxeText.body(s(12.5), color: LuxeColors.error),
                    ),
                  ),
                ),
              SizedBox(height: s(18)),
              GoldButton(
                label: _saving ? 'Saving...' : 'Save Password',
                leading: Icons.lock_rounded,
                semanticLabel: 'Save the password',
                width: s(230),
                height: s(42),
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
