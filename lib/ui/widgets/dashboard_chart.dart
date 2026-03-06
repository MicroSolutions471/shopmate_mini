import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/invoice_provider.dart';

class DashboardChart extends StatelessWidget {
  final List<ChartDataPoint> data;

  const DashboardChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text('No data available for this range')),
      );
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.only(right: 16, left: 0, top: 16, bottom: 0),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getInterval(),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).dividerColor.withOpacity(0.1),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: _getBottomInterval(),
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        data[value.toInt()].label,
                        style: TextStyle(
                          color: Theme.of(context).hintColor,
                          fontSize: 10,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: _getInterval(),
                getTitlesWidget: (value, meta) {
                  // Skip if the value is too close to the top to avoid overlap or duplicates
                  if (value > meta.max * 0.98) return const SizedBox.shrink();

                  return Text(
                    _formatCompact(value),
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 10,
                    ),
                  );
                },
                reservedSize: 38,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: 0,
          maxY: _getMaxY() * 1.2,
          lineBarsData: [
            _generateLineData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.sales))
                  .toList(),
              color: AppColors.primary,
              isFilled: true,
            ),
            _generateLineData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.profit))
                  .toList(),
              color: AppColors.success,
              isFilled: false,
            ),
            _generateLineData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.cost))
                  .toList(),
              color: AppColors.error,
              isFilled: false,
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => Theme.of(context).cardColor,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final metric = spot.barIndex == 0
                      ? 'Sale'
                      : (spot.barIndex == 1 ? 'Profit' : 'Cost');
                  final color = spot.barIndex == 0
                      ? AppColors.primary
                      : (spot.barIndex == 1
                            ? AppColors.success
                            : AppColors.error);
                  return LineTooltipItem(
                    '$metric: Rs.${CurrencyFormatter.format(spot.y)}',
                    TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  LineChartBarData _generateLineData({
    required List<FlSpot> spots,
    required Color color,
    required bool isFilled,
  }) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
      barWidth: 1,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: isFilled,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withOpacity(0.2), color.withOpacity(0.0)],
        ),
      ),
    );
  }

  double _getMaxY() {
    double max = 0;
    for (var p in data) {
      if (p.sales > max) max = p.sales;
      if (p.profit > max) max = p.profit;
      if (p.cost > max) max = p.cost;
    }
    return max == 0 ? 100 : max;
  }

  double _getInterval() {
    double max = _getMaxY();
    return (max / 5).clamp(1.0, double.infinity);
  }

  double _getBottomInterval() {
    if (data.length > 15) return 5.0;
    if (data.length > 7) return 2.0;
    return 1.0;
  }

  String _formatCompact(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
    return value.toStringAsFixed(0);
  }
}
