import 'dart:async';

import 'package:flutter/widgets.dart';

/// SR9: calls [onIdle] after [timeout] without a touch.
/// Two checks, because a timer alone is not enough:
/// - a timer, for a phone left on the desk with the app open;
/// - a clock check when the app comes back, for a locked phone
///   (Android pauses the app, so the timer stops counting while it sleeps).
class IdleSignOut extends StatefulWidget {
  const IdleSignOut({
    super.key,
    required this.onIdle,
    required this.child,
    this.timeout = const Duration(minutes: 5),
    this.now = DateTime.now,
  });

  final VoidCallback onIdle;
  final Widget child;
  final Duration timeout;

  /// The clock; tests pass a fake one.
  final DateTime Function() now;

  @override
  State<IdleSignOut> createState() => _IdleSignOutState();
}

class _IdleSignOutState extends State<IdleSignOut> with WidgetsBindingObserver {
  Timer? _timer;
  late DateTime _lastTouch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restart();
  }

  void _restart() {
    _lastTouch = widget.now();
    _timer?.cancel();
    _timer = Timer(widget.timeout, widget.onIdle);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (widget.now().difference(_lastTouch) >= widget.timeout) widget.onIdle();
    _restart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // translucent: sees every touch without stealing it from the screen.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _restart(),
      child: widget.child,
    );
  }
}
