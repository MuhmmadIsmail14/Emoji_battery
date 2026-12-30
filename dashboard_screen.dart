import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

import '../services/battery_service.dart';
import '../widgets/app_card.dart';
import '../widgets/battery_gauge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _status(BatteryState state) => switch (state) {
        BatteryState.charging => 'Charging',
        BatteryState.full => 'Fully charged',
        BatteryState.discharging => 'Discharging',
        _ => 'Battery status unavailable',
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Battery Guardian'), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert))]),
        body: AnimatedBuilder(
          animation: BatteryService.instance,
          builder: (context, _) {
            final reading = BatteryService.instance.reading;
            final color = reading.state == BatteryState.charging || reading.state == BatteryState.full ? Colors.green : Theme.of(context).colorScheme.primary;
            return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
              Text('Your device at a glance', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 18),
              AppCard(child: Column(children: [
                BatteryGauge(level: reading.level),
                const SizedBox(height: 16),
                Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(reading.state == BatteryState.charging ? Icons.bolt : Icons.battery_std, size: 17, color: color), const SizedBox(width: 6), Text(_status(reading.state), style: const TextStyle(fontWeight: FontWeight.w600))])),
                if (reading.isPowerSave) ...[const SizedBox(height: 9), const Text('Power saver is on', style: TextStyle(fontWeight: FontWeight.w500))],
              ])),
              const SizedBox(height: 14),
              const Row(children: [Expanded(child: StatTile(label: 'Voltage', value: '3.92 V', icon: Icons.electrical_services, detail: 'Typical')), SizedBox(width: 12), Expanded(child: StatTile(label: 'Temperature', value: '31°C', icon: Icons.thermostat, detail: 'Mock estimate'))]),
              const SizedBox(height: 12),
              const Row(children: [Expanded(child: StatTile(label: 'Battery health', value: '94%', icon: Icons.favorite, detail: 'Wear estimate')), SizedBox(width: 12), Expanded(child: StatTile(label: 'Full capacity', value: '4,180 mAh', icon: Icons.battery_std, detail: 'Estimated'))]),
              const SizedBox(height: 14),
              AppCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.primary)),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Smart tip', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(reading.level >= 80 ? 'Your charge is above 80%. Unplugging now can help reduce long-term wear.' : 'Your battery is in a comfortable range. Avoid prolonged heat while charging.')]))
              ])),
              const SizedBox(height: 12),
              Text(reading.isFallback ? 'Using safe demo reading · device battery API unavailable' : 'Live device reading${reading.isPowerSave ? ' · power saver on' : ''}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
            ]);
          },
        ),
      );
}
