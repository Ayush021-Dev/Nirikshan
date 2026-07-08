import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

/// Live-ticking duty duration display, updates every second while
/// [shiftStart] is non-null.
class DutyTimer extends StatefulWidget {
  const DutyTimer({super.key, this.shiftStart});
  final DateTime? shiftStart;

  @override
  State<DutyTimer> createState() => _DutyTimerState();
}

class _DutyTimerState extends State<DutyTimer> {
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _update();
    _restartTicker();
  }

  @override
  void didUpdateWidget(covariant DutyTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shiftStart != oldWidget.shiftStart) {
      _update();
      _restartTicker();
    }
  }

  void _restartTicker() {
    _ticker?.cancel();
    if (widget.shiftStart != null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _update());
    }
  }

  void _update() {
    setState(() {
      _elapsed = widget.shiftStart == null
          ? Duration.zero
          : DateTime.now().difference(widget.shiftStart!);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(Formatters.durationClock(_elapsed), style: AppTextStyles.numeric);
  }
}