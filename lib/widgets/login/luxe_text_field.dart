import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../home/script_text.dart';
import 'luxe_painters.dart';
import 'luxe_theme.dart';

/// Gold-rimmed pill input with an icon, a gold divider and focus animation.
///
/// It is a [FormField], so it works with `Form.validate()`. The error message
/// opens below the pill and never changes the size of the pill itself.
class LuxeTextField extends StatefulWidget {
  const LuxeTextField({
    super.key,
    required this.metrics,
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.isPassword = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.reveal,
  });

  final LuxeMetrics metrics;
  final TextEditingController controller;
  final String hint;
  final CustomPainter icon;
  final FormFieldValidator<String>? validator;
  final bool isPassword;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  /// When given, the gold outline is drawn and a light crosses the field while
  /// it goes from 0 to 1.
  final Animation<double>? reveal;

  @override
  State<LuxeTextField> createState() => _LuxeTextFieldState();
}

class _LuxeTextFieldState extends State<LuxeTextField>
    with TickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _focus = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );
  late final Animation<double> _glow =
      _focus.drive(CurveTween(curve: Curves.easeInOut));
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _shimmer =
      (widget.reveal ?? const AlwaysStoppedAnimation<double>(1))
          .drive(CurveTween(curve: const Interval(.4, 1)));

  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _focus.dispose();
    _hover.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _focus.forward();
    } else {
      _focus.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (FormFieldState<String> field) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildPill(field),
          _ErrorText(message: field.errorText, metrics: widget.metrics),
        ],
      ),
    );
  }

  Widget _buildPill(FormFieldState<String> field) {
    final LuxeMetrics m = widget.metrics;
    final double height = m.atLeast(90, 46);

    return MouseRegion(
      onEnter: (_) => _hover.forward(),
      onExit: (_) => _hover.reverse(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _focusNode.requestFocus : null,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: field.hasError ? 1 : 0),
          duration: const Duration(milliseconds: 260),
          child: _buildContent(field),
          builder: (BuildContext context, double error, Widget? content) {
            return AnimatedBuilder(
              animation: Listenable.merge(
                <Listenable?>[_glow, _hover, widget.reveal],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  content!,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(height / 2),
                    child: GoldShimmer(progress: _shimmer),
                  ),
                ],
              ),
              builder: (BuildContext context, Widget? child) {
                final double lit = math.max(_glow.value, _hover.value * .6);
                return Container(
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height / 2),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        LuxeColors.fieldTop,
                        LuxeColors.fieldBottom,
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: LuxeColors.shadow,
                        blurRadius: m(18),
                        offset: Offset(0, m(8)),
                      ),
                      BoxShadow(
                        color: Color.lerp(
                          const Color(0x00E4AB64),
                          const Color(0x73E4AB64),
                          lit,
                        )!,
                        blurRadius: m(26),
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    foregroundPainter: GoldOutlinePainter(
                      strokeWidth: m.atLeast(2.6, 1.1),
                      emphasis: lit,
                      error: error,
                      drawn: widget.reveal?.value ?? 1,
                    ),
                    child: child,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(FormFieldState<String> field) {
    final LuxeMetrics m = widget.metrics;
    final double fontSize = m.atLeast(28, 13.5);

    return Row(
      children: <Widget>[
        SizedBox(width: m(43)),
        AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_focus, _hover]),
          child: CustomPaint(
            size: Size.square(m(54)),
            painter: widget.icon,
          ),
          builder: (BuildContext context, Widget? child) => Transform.scale(
            scale: 1 +
                .12 *
                    Curves.easeOutBack
                        .transform(math.max(_focus.value, _hover.value)),
            child: child,
          ),
        ),
        SizedBox(width: m(35)),
        SizedBox(
          width: 1,
          height: m(48),
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  LuxeColors.divider,
                  LuxeColors.gold,
                  LuxeColors.divider,
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: m(29)),
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            obscureText: widget.isPassword && _obscured,
            enableSuggestions: !widget.isPassword,
            autocorrect: false,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onSubmitted: widget.onSubmitted,
            onChanged: (String value) {
              field.didChange(value);
              // Once an error is visible, clear it as soon as it is fixed.
              if (field.hasError) field.validate();
            },
            scrollPadding: EdgeInsets.all(m(120)),
            cursorColor: LuxeColors.goldDeep,
            cursorWidth: 1.6,
            style: LuxeText.body(fontSize),
            decoration: InputDecoration(
              isCollapsed: true,
              filled: false,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              hintText: widget.hint,
              hintMaxLines: 1,
              hintStyle: LuxeText.body(
                fontSize,
                color: LuxeColors.hint,
                weight: FontWeight.w400,
              ),
            ),
          ),
        ),
        if (widget.isPassword)
          _EyeButton(
            obscured: _obscured,
            iconSize: m.atLeast(50, 21),
            onPressed: () => setState(() => _obscured = !_obscured),
          ),
        SizedBox(width: widget.isPassword ? m(20) : m(40)),
      ],
    );
  }
}

/// Show / hide password toggle. The slash is drawn and erased smoothly.
class _EyeButton extends StatelessWidget {
  const _EyeButton({
    required this.obscured,
    required this.iconSize,
    required this.onPressed,
  });

  final bool obscured;
  final double iconSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: obscured ? 'Show password' : 'Hide password',
      // Its own ink layer, because the pill would hide a ripple below it.
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          radius: iconSize * .95,
          splashFactory: InkRipple.splashFactory,
          splashColor: const Color(0x40C58B46),
          highlightColor: const Color(0x1AC58B46),
          child: Padding(
            padding: EdgeInsets.all(iconSize * .38),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: obscured ? 1 : 0),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOut,
              builder: (BuildContext context, double value, Widget? child) {
                // Dips slightly half-way through the change, like a blink.
                final double blink = 1 - .28 * (1 - (2 * value - 1).abs());
                return Transform.scale(
                  scaleY: blink,
                  child: CustomPaint(
                    size: Size.square(iconSize),
                    painter: EyePainter(slash: value),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message, required this.metrics});

  final String? message;
  final LuxeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final String? text = message;
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: EdgeInsets.fromLTRB(metrics(43), 5, metrics(30), 0),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  text,
                  style: LuxeText.body(
                    metrics.atLeast(23, 11.5),
                    color: LuxeColors.error,
                  ),
                ),
              ),
            ),
    );
  }
}
