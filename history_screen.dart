import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/battery_service.dart';
import '../widgets/app_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Battery history')),
        body: AnimatedBuilder(
          animation: BatteryService.instance,
          builder: (context, _) {
            final service = BatteryService.instance;
            final samples = service.samples;
            final color = Theme.of(context).colorScheme.primary;
            final first = samples.first.time;
            final spots = [for (final sample in samples) FlSpot(sample.time.difference(first).inMinutes.toDouble(), sample.level.toDouble())];
            final endX = spots.isEmpty ? 10.0 : (spots.last.x <= 0 ? 10.0 : spots.last.x);
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text('Charge trend', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(service.reading.isFallback ? 'Demo trend · awaiting device reading' : 'Live readings from this app session'),
              const SizedBox(height: 14),
              AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Text('Battery level', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)), const Spacer(), Text('${service.reading.level}%', style: TextStyle(color: color, fontWeight: FontWeight.bold))]),
                const SizedBox(height: 20),
                SizedBox(height: 230, child: LineChart(LineChartData(
                  minX: 0,
                  maxX: endX,
                  minY: 0,
                  maxY: 100,
                  gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 20, getDrawingHorizontalLine: (_) => FlLine(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .45), strokeWidth: 1)),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 20, reservedSize: 34, getTitlesWidget: (value, meta) => Text('${value.toInt()}%', style: Theme.of(context).textTheme.labelSmall))),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 26, getTitlesWidget: (value, meta) {
                      if (value == 0) return const Text('Start', style: TextStyle(fontSize: 10));
                      if ((value - endX).abs() < 1) return const Text('Now', style: TextStyle(fontSize: 10));
                      return const SizedBox.shrink();
                    })),
                  ),
                  lineBarsData: [LineChartBarData(spots: spots, isCurved: true, color: color, barWidth: 3, dotData: FlDotData(show: spots.length < 12), belowBarData: BarAreaData(show: true, color: color.withValues(alpha: .12)))],
                  lineTouchData: LineTouchData(touchTooltipData: LineTouchTooltipData(getTooltipItems: (items) => items.map((item) => LineTooltipItem('${item.y.toInt()}%', TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontWeight: FontWeight.bold))).toList())),
                ))),
                const SizedBox(height: 4),
                Text('Charge level', style: Theme.of(context).textTheme.labelSmall),
              ])),
              const SizedBox(height: 14),
              Row(children: [Expanded(child: StatTile(label: 'Current level', value: '${service.reading.level}%', icon: Icons.battery_std, detail: 'Live')), const SizedBox(width: 12), Expanded(child: StatTile(label: 'Samples recorded', value: '${samples.length}', icon: Icons.analytics_outlined, detail: 'This session'))]),
              const SizedBox(height: 14),
              const AppCard(child: Row(children: [Icon(Icons.insights), SizedBox(width: 12), Expanded(child: Text('Readings are kept in memory during this session. Persistent history can be added with local storage or Firebase.'))])),
            ]);
          },
        ),
      );
}
