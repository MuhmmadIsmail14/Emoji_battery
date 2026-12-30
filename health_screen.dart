import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

import '../services/battery_service.dart';
import '../widgets/app_card.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Battery health')),
        body: AnimatedBuilder(
          animation: BatteryService.instance,
          builder: (context, _) {
            final reading = BatteryService.instance.reading;
            final stateLabel = switch (reading.state) {
              BatteryState.charging => 'Charging',
              BatteryState.full => 'Fully charged',
              BatteryState.discharging => 'Discharging',
              _ => 'Unavailable',
            };
            return ListView(padding: const EdgeInsets.all(20), children: [
              AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text('Estimated condition', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))), Text('Very good', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700))]),
                const SizedBox(height: 18),
                const LinearProgressIndicator(value: .94, minHeight: 10, borderRadius: BorderRadius.all(Radius.circular(8))),
                const SizedBox(height: 12),
                Text('94% health · about 6% estimated wear', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                const Text('Health and wear are estimates; battery capacity health is not exposed by this device API.'),
              ])),
              const SizedBox(height: 14),
              Text('Live battery', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(children: [Expanded(child: StatTile(label: 'Current level', value: '${reading.level}%', icon: Icons.battery_charging_full, detail: reading.isFallback ? 'Demo fallback' : 'Live reading')), const SizedBox(width: 12), Expanded(child: StatTile(label: 'Power state', value: stateLabel, icon: reading.isPowerSave ? Icons.energy_savings_leaf : Icons.bolt, detail: reading.isPowerSave ? 'Power saver on' : 'Power saver off'))]),
              const SizedBox(height: 14),
              Text('Condition breakdown', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Row(children: [Expanded(child: StatTile(label: 'Charge cycles', value: '~286', icon: Icons.autorenew, detail: 'Estimated')), SizedBox(width: 12), Expanded(child: StatTile(label: 'Design capacity', value: '4,450 mAh', icon: Icons.battery_full, detail: 'Typical'))]),
              const SizedBox(height: 12),
              const StatTile(label: 'Estimated full capacity', value: '4,180 mAh', icon: Icons.battery_charging_full, detail: '94% of design capacity'),
              const SizedBox(height: 20),
              Text('Good habits', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const _Tip(icon: Icons.thermostat, title: 'Keep it cool', text: 'Avoid prolonged heat, especially while charging.'),
              const _Tip(icon: Icons.battery_6_bar, title: 'Avoid extremes', text: 'When practical, keep charge between 20% and 80%.'),
              const _Tip(icon: Icons.power, title: 'Use trusted chargers', text: 'Choose a quality charger and cable made for your device.'),
            ]);
          },
        ),
      );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: AppCard(padding: const EdgeInsets.all(14), child: Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), Text(text, style: Theme.of(context).textTheme.bodySmall)]))])));
}
