import 'package:flutter/material.dart';

import '../widgets/app_card.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});
  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  bool _chargeLimit = true;
  bool _lowBattery = true;
  bool _fastDrain = false;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Alerts & limits')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Stay in the know', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Choose the battery events you want to keep an eye on.'),
          const SizedBox(height: 16),
          AppCard(child: Column(children: [
            _AlertRow(icon: Icons.battery_charging_full, title: 'Charging limit', subtitle: 'Notify me at 80% charge', value: _chargeLimit, onChanged: (v) => setState(() => _chargeLimit = v)),
            const Divider(height: 22),
            _AlertRow(icon: Icons.battery_alert_outlined, title: 'Low battery', subtitle: 'Alert when charge drops below 20%', value: _lowBattery, onChanged: (v) => setState(() => _lowBattery = v)),
            const Divider(height: 22),
            _AlertRow(icon: Icons.trending_down, title: 'Fast drain', subtitle: 'Flag unusually high battery use', value: _fastDrain, onChanged: (v) => setState(() => _fastDrain = v)),
          ])),
          const SizedBox(height: 14),
          AppCard(child: Row(children: [Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 12), const Expanded(child: Text('Alert settings are saved for this demo session. Notifications will be connected in Phase 2.'))])),
        ]),
      );
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), Text(subtitle, style: Theme.of(context).textTheme.bodySmall)])), Switch(value: value, onChanged: onChanged)]);
}
