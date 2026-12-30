import 'package:flutter/material.dart';

class BatteryGauge extends StatelessWidget {
  const BatteryGauge({super.key, required this.level, this.size = 206});
  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = level <= 20 ? Colors.orange : Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(
          value: level.clamp(0, 100) / 100,
          strokeWidth: 13,
          strokeCap: StrokeCap.round,
          backgroundColor: color.withValues(alpha: .12),
          valueColor: AlwaysStoppedAnimation(color),
        )),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.battery_charging_full_rounded, color: color, size: 30),
          Text('$level%', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
          Text('current charge', style: Theme.of(context).textTheme.bodySmall),
        ]),
      ]),
    );
  }
}
