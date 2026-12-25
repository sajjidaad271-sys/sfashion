import 'package:flutter/material.dart';

import '../login/login_options_row.dart';
import '../login/luxe_theme.dart';

/// Round gold checkbox for the terms.
///
/// It is a [FormField], so `Form.validate()` also checks the agreement.
class TermsField extends StatelessWidget {
  const TermsField({
    super.key,
    required this.metrics,
    required this.onOpenTerms,
    this.enabled = true,
  });

  final LuxeMetrics metrics;
  final VoidCallback onOpenTerms;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final LuxeMetrics m = metrics;
    final double fontSize = m.atLeast(25, 12.5);

    return FormField<bool>(
      initialValue: false,
      validator: (bool? accepted) => accepted == true
          ? null
          : 'Please accept the Terms & Conditions to continue',
      builder: (FormFieldState<bool> field) {
        final bool accepted = field.value ?? false;
        final String? error = field.errorText;

        void toggle() {
          field.didChange(!accepted);
          if (field.hasError) field.validate();
        }

        return Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.only(left: m(30), right: m(10)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  height: m.atLeast(58, 38),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Semantics(
                          checked: accepted,
                          child: InkWell(
                            onTap: enabled ? toggle : null,
                            borderRadius: BorderRadius.circular(m(54)),
                            splashColor: const Color(0x33C58B46),
                            highlightColor: const Color(0x14C58B46),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                m(12),
                                fontSize * .5,
                                fontSize * .05,
                                fontSize * .5,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  GoldCheck(
                                    size: m.atLeast(38, 18),
                                    checked: accepted,
                                  ),
                                  SizedBox(width: m(16)),
                                  Text(
                                    'I agree to the',
                                    style: LuxeText.body(fontSize),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        LuxeLink(
                          label: 'Terms & Conditions',
                          fontSize: fontSize,
                          onTap: onOpenTerms,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topLeft,
                  child: error == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: EdgeInsets.only(left: m(12), bottom: 4),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              style: LuxeText.body(
                                m.atLeast(23, 11.5),
                                color: LuxeColors.error,
                              ),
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
