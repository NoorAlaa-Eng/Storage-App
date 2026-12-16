import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';

class MovementTrendChart extends StatelessWidget {
  const MovementTrendChart({super.key, required this.movements});

  final List<StockMovement> movements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = DateTime.now();
    final dates = List.generate(
      14,
      (index) => DateTime(today.year, today.month, today.day - 13 + index),
    );
    final inCounts = List<int>.filled(14, 0);
    final outCounts = List<int>.filled(14, 0);
    for (final movement in movements) {
      final localDate = movement.createdAt.toLocal();
      final day = DateTime(localDate.year, localDate.month, localDate.day);
      final index = dates.indexWhere(
        (date) =>
            date.year == day.year &&
            date.month == day.month &&
            date.day == day.day,
      );
      if (index < 0) continue;
      if (movement.type == StockMovementType.inStock ||
          movement.type == StockMovementType.openingBalance) {
        inCounts[index]++;
      } else if (movement.type == StockMovementType.outStock) {
        outCounts[index]++;
      }
    }

    final maxCount = [
      ...inCounts,
      ...outCounts,
    ].fold<int>(0, (maximum, count) => count > maximum ? count : maximum);
    final colors = theme.colorScheme;
    return Card(
      key: const Key('movement-trend-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.chartMovements14d, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                _ChartLegend(color: colors.primary, label: l10n.movementIn),
                const SizedBox(width: 16),
                _ChartLegend(color: colors.error, label: l10n.movementOut),
              ],
            ),
            const SizedBox(height: 14),
            if (maxCount == 0)
              _ChartEmptyState(message: l10n.chartNoMovements)
            else
              SizedBox(
                height: 190,
                child: BarChart(
                  BarChartData(
                    maxY: (maxCount + 1).toDouble(),
                    barGroups: [
                      for (var index = 0; index < dates.length; index++)
                        BarChartGroupData(
                          x: index,
                          barsSpace: 3,
                          barRods: [
                            BarChartRodData(
                              toY: inCounts[index].toDouble(),
                              color: colors.primary,
                              width: 7,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            BarChartRodData(
                              toY: outCounts[index].toDouble(),
                              color: colors.error,
                              width: 7,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                    ],
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: 1,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              value.toInt().toString(),
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: 3,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= dates.length) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                '${dates[index].day}',
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CategoryStockValueChart extends StatelessWidget {
  const CategoryStockValueChart({super.key, required this.items});

  final List<StorageItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final values = <String, double>{};
    for (final item in items) {
      values.update(
        item.category,
        (value) => value + item.stockValue,
        ifAbsent: () => item.stockValue,
      );
    }
    final rankedValues =
        values.entries.where((entry) => entry.value > 0).toList()
          ..sort((left, right) => right.value.compareTo(left.value));
    if (rankedValues.length > 6) {
      final otherValue = rankedValues
          .skip(5)
          .fold<double>(0, (total, entry) => total + entry.value);
      rankedValues
        ..removeRange(5, rankedValues.length)
        ..add(MapEntry('Other', otherValue));
    }

    final colors = theme.colorScheme;
    return Card(
      key: const Key('category-stock-value-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.chartStockValueTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 14),
            if (rankedValues.isEmpty)
              _ChartEmptyState(message: l10n.chartStockValueEmpty)
            else
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    maxY:
                        rankedValues
                            .map((entry) => entry.value)
                            .reduce(
                              (left, right) => left > right ? left : right,
                            ) *
                        1.15,
                    barGroups: [
                      for (var index = 0; index < rankedValues.length; index++)
                        BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: rankedValues[index].value,
                              color: colors.primary,
                              width: 22,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                    ],
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          interval:
                              rankedValues
                                  .map((entry) => entry.value)
                                  .reduce(
                                    (left, right) =>
                                        left > right ? left : right,
                                  ) /
                              4,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              value.toStringAsFixed(0),
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 34,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= rankedValues.length) {
                              return const SizedBox.shrink();
                            }
                            final category = localizedCategory(
                              l10n,
                              rankedValues[index].key,
                            );
                            final label = category.length > 8
                                ? '${category.substring(0, 7)}…'
                                : category;
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                label,
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CircleAvatar(radius: 5, backgroundColor: color),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

class _ChartEmptyState extends StatelessWidget {
  const _ChartEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 120,
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
  );
}
