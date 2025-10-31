import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProgressChart extends StatelessWidget {
  final List<int> last7Days;
  
  const ProgressChart({
    super.key,
    required this.last7Days,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = last7Days.isEmpty ? 1 : last7Days.reduce((a, b) => a > b ? a : b);
    int step;
    if (maxValue <= 5) {
      step = 1;
    } else if (maxValue <= 10) {
      step = 2;
    } else if (maxValue <= 20) {
      step = 5;
    } else if (maxValue <= 50) {
      step = 10;
    } else if (maxValue <= 100) {
      step = 20;
    } else {
      step = 50;
    }
    final roundedMax = ((maxValue + step - 1) / step).floor() * step;
    
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (roundedMax + step).toDouble(),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index > 6) return const SizedBox.shrink();
                  final now = DateTime.now();
                  final day = DateTime(now.year, now.month, now.day)
                      .subtract(Duration(days: 6 - index));
                  final label = DateFormat('d MMM').format(day); // 24 Oct
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(label, style: const TextStyle(fontSize: 11)),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 12),
                  );
                },
                interval: step.toDouble(),
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),
          barGroups: last7Days.asMap().entries.map((entry) {
            final index = entry.key;
            final value = entry.value;
            
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: value.toDouble(),
                  color: Colors.green.shade400,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            );
          }).toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: step.toDouble(),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.shade200,
                strokeWidth: 1,
              );
            },
          ),
        ),
      ),
    );
  }
}