import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Brings up the keyboard for a field that has the focus from the start.
///
/// Android drops the request that comes with the focus while the window is
/// not in front yet, as after tapping a notification, or while another
/// screen's keyboard is closing. So it is repeated until the keyboard shows,
/// and then never again: whoever closes it wants it closed.
class OpenKeyboard extends StatefulWidget {
  final FocusNode focusNode;
  final Widget child;

  const OpenKeyboard({super.key, required this.focusNode, required this.child});

  @override
  State<OpenKeyboard> createState() => _OpenKeyboardState();
}

class _OpenKeyboardState extends State<OpenKeyboard> {
  static const _interval = Duration(milliseconds: 250);
  static const _maxTries = 12;

  late final Timer _timer;
  int _tries = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_interval, (_) => _try());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _try() {
    // Behind the lock screen nothing can show; that must not use up the tries.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    if (View.of(context).viewInsets.bottom > 0 || _tries++ >= _maxTries) {
      _timer.cancel();
      return;
    }
    if (widget.focusNode.hasFocus) {
      unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
