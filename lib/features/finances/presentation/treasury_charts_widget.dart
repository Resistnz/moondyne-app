import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';

enum TreasuryChartType {
  balanceOverTime,
  monthlyCashFlow,
}

class TreasuryChartsWidget extends StatefulWidget {
  final List<Finance> records;

  const TreasuryChartsWidget({
    super.key,
    required this.records,
  });

  @override
  State<TreasuryChartsWidget> createState() => _TreasuryChartsWidgetState();
}

class _TreasuryChartsWidgetState extends State<TreasuryChartsWidget> {
  TreasuryChartType _selectedChart = TreasuryChartType.balanceOverTime;
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.records.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with chart mode toggle & collapse button
            Row(
              children: [
                const Icon(Icons.insights, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'FINANCIAL TRENDS & ANALYTICS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _isCollapsed ? Icons.expand_more : Icons.expand_less,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                  tooltip: _isCollapsed ? 'Show Graph' : 'Hide Graph',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      _isCollapsed = !_isCollapsed;
                    });
                  },
                ),
              ],
            ),

            if (!_isCollapsed) ...[
              const SizedBox(height: 12),

              // Segmented Chart Switcher
              Row(
                children: [
                  Expanded(
                    child: _buildChartTypeChip(
                      title: 'Balance Over Time',
                      icon: Icons.show_chart,
                      type: TreasuryChartType.balanceOverTime,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildChartTypeChip(
                      title: 'Cash Flow (By Month)',
                      icon: Icons.bar_chart,
                      type: TreasuryChartType.monthlyCashFlow,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Chart Container
              SizedBox(
                height: 220,
                child: _selectedChart == TreasuryChartType.balanceOverTime
                    ? _buildBalanceLineChart()
                    : _buildMonthlyBarChart(),
              ),

              const SizedBox(height: 12),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 10),

              // Chart Legend / Key Metrics
              _buildChartLegend(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChartTypeChip({
    required String title,
    required IconData icon,
    required TreasuryChartType type,
  }) {
    final isSelected = _selectedChart == type;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => _selectedChart = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.18) : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cumulative Balance Line Chart
  Widget _buildBalanceLineChart() {
    final sorted = List<Finance>.from(widget.records)..sort((a, b) => a.date.compareTo(b.date));

    double runningBalance = 0.0;
    final List<FlSpot> spots = [];
    final List<DateTime> dates = [];
    final List<String> descriptions = [];

    // Initial baseline at 0
    spots.add(const FlSpot(0, 0));
    dates.add(sorted.isNotEmpty ? sorted.first.date.subtract(const Duration(days: 7)) : DateTime.now());
    descriptions.add('Initial Baseline');

    for (int i = 0; i < sorted.length; i++) {
      final r = sorted[i];
      final isPaid = r.invoiceStatus == 'paid';
      final isNeedToPay = r.invoiceStatus == 'need_to_pay' || (r.type == 'bill' && !isPaid);

      if (r.type == 'income') {
        runningBalance += r.amount;
      } else if (r.type == 'expense' && !isNeedToPay) {
        runningBalance -= r.amount;
      } else if (r.type == 'invoice' && isPaid) {
        runningBalance += r.amount;
      } else if (r.type == 'bill' && isPaid) {
        runningBalance -= r.amount;
      }

      spots.add(FlSpot((i + 1).toDouble(), runningBalance));
      dates.add(r.date);
      descriptions.add('${r.title} (${r.type == 'income' || (r.type == 'invoice' && isPaid) ? '+' : '-'}\$${r.amount.toStringAsFixed(0)})');
    }

    if (spots.length < 2) {
      return const Center(
        child: Text('Not enough transaction history to render trend line.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    final minY = spots.map((s) => s.y).reduce(min);
    final maxY = spots.map((s) => s.y).reduce(max);
    final yRange = (maxY - minY).abs();
    final paddedMinY = yRange == 0 ? minY - 200 : minY - (yRange * 0.15);
    final paddedMaxY = yRange == 0 ? maxY + 500 : maxY + (yRange * 0.15);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (spots.length - 1).toDouble(),
        minY: paddedMinY,
        maxY: paddedMaxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: max(200.0, ((paddedMaxY - paddedMinY) / 4).roundToDouble()),
          getDrawingHorizontalLine: (value) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: max(200.0, ((paddedMaxY - paddedMinY) / 4).roundToDouble()),
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) return const SizedBox.shrink();
                return Text(
                  '\$${value >= 1000 ? '${(value / 1000).toStringAsFixed(1)}k' : value.toInt()}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: max(1.0, (spots.length / 4).floorToDouble()),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat('MMM d').format(dates[idx]),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: AppColors.primary,
            barWidth: 3.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: AppColors.primary,
                  strokeWidth: 2,
                  strokeColor: AppColors.surface,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withValues(alpha: 0.35),
                  AppColors.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (List<LineBarSpot> touchedSpots) {
              return touchedSpots.map((barSpot) {
                final idx = barSpot.x.toInt();
                final dateStr = idx >= 0 && idx < dates.length ? DateFormat('MMM d, yyyy').format(dates[idx]) : '';
                final desc = idx >= 0 && idx < descriptions.length ? descriptions[idx] : '';
                return LineTooltipItem(
                  '${NumberFormat.simpleCurrency().format(barSpot.y)}\n$dateStr\n$desc',
                  const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  /// Monthly Cash Flow (Income vs Expenses) Bar Chart
  Widget _buildMonthlyBarChart() {
    final Map<String, _MonthlyFlow> monthlyData = {};
    final monthFormat = DateFormat('yyyy-MM');
    final monthLabelFormat = DateFormat('MMM');

    for (final r in widget.records) {
      final monthKey = monthFormat.format(r.date);
      final entry = monthlyData.putIfAbsent(monthKey, () => _MonthlyFlow(monthDate: r.date));

      final isPaid = r.invoiceStatus == 'paid';
      final isNeedToPay = r.invoiceStatus == 'need_to_pay' || (r.type == 'bill' && !isPaid);

      if (r.type == 'income') {
        entry.income += r.amount;
      } else if (r.type == 'invoice' && isPaid) {
        entry.income += r.amount;
      } else if (r.type == 'expense' && !isNeedToPay) {
        entry.expenses += r.amount;
      } else if (r.type == 'bill' && isPaid) {
        entry.expenses += r.amount;
      }
    }

    final sortedKeys = monthlyData.keys.toList()..sort();
    if (sortedKeys.isEmpty) {
      return const Center(
        child: Text('No monthly flow data available.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    final List<BarChartGroupData> barGroups = [];
    double maxVal = 500.0;

    for (int i = 0; i < sortedKeys.length; i++) {
      final key = sortedKeys[i];
      final flow = monthlyData[key]!;
      maxVal = max(maxVal, max(flow.income, flow.expenses));

      barGroups.add(
        BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: [
            BarChartRodData(
              toY: flow.income,
              color: AppColors.success,
              width: 9,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
            BarChartRodData(
              toY: flow.expenses,
              color: AppColors.error,
              width: 9,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        maxY: maxVal * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: max(200.0, (maxVal / 3).roundToDouble()),
          getDrawingHorizontalLine: (value) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: max(200.0, (maxVal / 3).roundToDouble()),
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) return const SizedBox.shrink();
                return Text(
                  '\$${value >= 1000 ? '${(value / 1000).toStringAsFixed(1)}k' : value.toInt()}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < sortedKeys.length) {
                  final flow = monthlyData[sortedKeys[idx]]!;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      monthLabelFormat.format(flow.monthDate),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final isIncome = rodIndex == 0;
              final key = sortedKeys[groupIndex];
              final flow = monthlyData[key]!;
              final label = DateFormat('MMM yyyy').format(flow.monthDate);
              return BarTooltipItem(
                '$label\n${isIncome ? 'Income: +' : 'Expenses: -'}\$${rod.toY.toStringAsFixed(2)}',
                TextStyle(
                  color: isIncome ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (_selectedChart == TreasuryChartType.balanceOverTime) ...[
          _buildLegendItem(AppColors.primary, 'Net Balance Trend'),
          const Text('•', style: TextStyle(color: AppColors.textMuted)),
          const Text('Touch line to inspect balances', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ] else ...[
          _buildLegendItem(AppColors.success, 'Total Income'),
          _buildLegendItem(AppColors.error, 'Total Expenses'),
          const Text('•', style: TextStyle(color: AppColors.textMuted)),
          const Text('Side-by-side by month', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ],
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _MonthlyFlow {
  final DateTime monthDate;
  double income = 0.0;
  double expenses = 0.0;

  _MonthlyFlow({
    required this.monthDate,
  });
}
