import 'dart:async';

import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';

class LiveClockChip extends StatefulWidget {
  const LiveClockChip({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  State<LiveClockChip> createState() => _LiveClockChipState();
}

class _LiveClockChipState extends State<LiveClockChip> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.compact
        ? DateTimeUtils.formatTimeOnly(_now)
        : DateTimeUtils.formatDisplay(_now);
    return Chip(
      avatar: const Icon(Icons.schedule, size: 16),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
