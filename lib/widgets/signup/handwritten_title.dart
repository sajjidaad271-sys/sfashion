import 'package:flutter/material.dart';

import '../login/luxe_handwriting.dart';
import 'create_account_script_data.dart';

/// "Create Account", written letter by letter as if by a pen.
class HandwrittenTitle extends StatelessWidget {
  const HandwrittenTitle({super.key, required this.progress});

  static final HandwritingScript _script = HandwritingScript(
    width: kCreateAccountWidth,
    height: kCreateAccountHeight,
    outline: kCreateAccountOutline,
    pen: kCreateAccountPen,
  );

  /// From 0 (blank) to 1 (fully written).
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => LuxeHandwriting(
        script: _script,
        progress: progress,
        semanticLabel: 'Create Account',
      );
}
