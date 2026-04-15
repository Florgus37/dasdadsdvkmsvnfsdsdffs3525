import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../viewmodels/transaction_view_model.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  static const _palette = [
    Color(0xFF0F766E),
    Color(0xFFF97316),
    Color(0xFFDC2626),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: 'ru_RU', symbol: 'RUB ');

    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        if (vm.records.isEmpty && !vm.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 12),
              const Text(
                'Статистика',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              if (vm.errorMessage != null) ...[
                _StatsInfoCard(
                  icon: Icons.warning_amber_rounded,
                  text: vm.errorMessage!,
                ),
                const SizedBox(height: 12),
              ],
              const _StatsEmptyState(),
            ],
          );
        }

        final categories = vm.expenseByCategory.entries.toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            Text(
              'Статистика',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Сводка по операциям и диаграммы расходов.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Доходы и расходы',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY:
                              (vm.totalIncome > vm.totalExpense
                                      ? vm.totalIncome
                                      : vm.totalExpense) *
                                  1.2 +
                              1,
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(
                            drawVerticalLine: false,
                            horizontalInterval: 1000,
                          ),
                          titlesData: FlTitlesData(
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  const titles = ['Доходы', 'Расходы'];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(titles[value.toInt()]),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            BarChartGroupData(
                              x: 0,
                              barRods: [
                                BarChartRodData(
                                  toY: vm.totalIncome,
                                  width: 34,
                                  color: const Color(0xFF0F766E),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 1,
                              barRods: [
                                BarChartRodData(
                                  toY: vm.totalExpense,
                                  width: 34,
                                  color: const Color(0xFFF97316),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Расходы по категориям',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 42,
                          sections: [
                            for (var i = 0; i < categories.length; i++)
                              PieChartSectionData(
                                color: _palette[i % _palette.length],
                                value: categories[i].value,
                                title: categories[i].value.toStringAsFixed(0),
                                radius: 58,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (categories.isEmpty)
                      Text(
                        'Расходов пока нет, диаграмма появится после добавления операции.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      )
                    else
                      ...categories.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _palette[entry.key % _palette.length],
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(entry.value.key)),
                              Text(money.format(entry.value.value)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatsEmptyState extends StatelessWidget {
  const _StatsEmptyState();

  @override
  Widget build(BuildContext context) {
    return const _StatsInfoCard(
      icon: Icons.bar_chart_rounded,
      text:
          'Добавьте операции, чтобы сформировать диаграмму и проверить аналитику.',
    );
  }
}

class _StatsInfoCard extends StatelessWidget {
  const _StatsInfoCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              icon,
              size: 44,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
