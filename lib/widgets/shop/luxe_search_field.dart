import 'package:flutter/material.dart';

import '../home/home_motion.dart';
import '../login/luxe_theme.dart';

/// Cream pill to search while typing.
class LuxeSearchField extends StatelessWidget {
  const LuxeSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint = 'Search the whole shop...',
    this.autofocus = false,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final String hint;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Container(
      height: s(42),
      margin: EdgeInsets.only(top: s(10), bottom: s(2)),
      padding: EdgeInsets.symmetric(horizontal: s(14)),
      decoration: const ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: LuxeColors.gold)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF6EE), LuxeColors.fieldBottom],
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search_rounded, size: s(18), color: LuxeColors.icon),
          SizedBox(width: s(8)),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              onChanged: (_) => onChanged(),
              textInputAction: TextInputAction.search,
              cursorColor: LuxeColors.goldDeep,
              style: LuxeText.body(s(13)),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: LuxeText.body(s(13), color: LuxeColors.hint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
