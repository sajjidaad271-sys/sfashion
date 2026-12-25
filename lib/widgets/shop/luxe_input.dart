import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/home_motion.dart';
import '../login/luxe_theme.dart';

/// Field with its name above it, for the longer forms.
class LuxeInput extends StatelessWidget {
  const LuxeInput({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.lines = 1,
    this.maxLength,
    this.obscure = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int lines;
  final int? maxLength;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(s(18)),
          borderSide: BorderSide(color: color, width: width),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: s(6), bottom: s(5)),
          child: ExcludeSemantics(
            child: Text(label, style: LuxeText.body(s(12.5))),
          ),
        ),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            minLines: lines,
            maxLines: lines,
            maxLength: maxLength,
            obscureText: obscure,
            enableSuggestions: !obscure,
            autocorrect: !obscure,
            cursorColor: LuxeColors.goldDeep,
            style: LuxeText.body(s(13.5)),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: const Color(0xFFFFF6EE),
              counterText: '',
              hintText: hint,
              hintStyle: LuxeText.body(
                s(13),
                color: LuxeColors.hint,
                weight: FontWeight.w400,
              ),
              errorStyle: LuxeText.body(s(11), color: LuxeColors.error),
              contentPadding: EdgeInsets.symmetric(
                horizontal: s(15),
                vertical: s(12),
              ),
              enabledBorder: border(LuxeColors.gold),
              focusedBorder: border(LuxeColors.goldDeep, 1.6),
              errorBorder: border(LuxeColors.error),
              focusedErrorBorder: border(LuxeColors.error, 1.6),
            ),
          ),
        ),
      ],
    );
  }
}
