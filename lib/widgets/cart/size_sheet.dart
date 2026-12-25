import 'package:flutter/material.dart';

import '../home/gold_threads.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_theme.dart';
import '../shop/luxe_chip.dart';
import 'cart_models.dart';

/// Asks for the size of [line]; null when it is closed without choosing.
Future<String?> showSizeSheet(BuildContext context, CartLine line) =>
    showModalBottomSheet<String>(
      context: context,
      backgroundColor: LuxeColors.fieldTop,
      barrierColor: const Color(0x803A140A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: LuxeColors.gold),
      ),
      builder: (BuildContext context) => _SizeSheet(line: line),
    );

class _SizeSheet extends StatefulWidget {
  const _SizeSheet({required this.line});

  final CartLine line;

  @override
  State<_SizeSheet> createState() => _SizeSheetState();
}

class _SizeSheetState extends State<_SizeSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _write = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _write.value = 1;
    } else {
      _write.forward();
    }
  }

  @override
  void dispose() {
    _write.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(s(22), s(18), s(22), s(22)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: s(44),
              child: FittedBox(
                child: ScriptReveal(
                  text: 'Choose your size',
                  size: s(32),
                  progress: _write,
                ),
              ),
            ),
            GoldOrnament(width: s(200), height: s(14), progress: _write),
            SizedBox(height: s(6)),
            Text(widget.line.product.name, style: LuxeText.body(s(13))),
            SizedBox(height: s(16)),
            Wrap(
              spacing: s(10),
              runSpacing: s(10),
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final String size in widget.line.product.sizes)
                  SizedBox(
                    height: s(36),
                    child: LuxeChip(
                      label: size,
                      width: s(56),
                      selected: size == widget.line.size,
                      onTap: () => Navigator.pop(context, size),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
