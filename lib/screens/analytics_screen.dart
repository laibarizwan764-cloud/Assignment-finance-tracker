import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';

import '../controllers/transaction_controller.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TransactionController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F6FA),
      ),
      body: Obx(() {
        final expenses = controller.transactions
            .where((t) => !t.isIncome)
            .toList();

        final Map<String, double> categoryTotals = {};

        for (final item in expenses) {
          categoryTotals[item.category] =
              (categoryTotals[item.category] ?? 0) + item.amount;
        }

        final now = DateTime.now();

        final dailyTotals = List<double>.generate(7, (index) {
          final day = DateTime(now.year, now.month, now.day)
              .subtract(Duration(days: 6 - index));

          return expenses
              .where((item) =>
          item.date.year == day.year &&
              item.date.month == day.month &&
              item.date.day == day.day)
              .fold(0.0, (sum, item) => sum + item.amount);
        });

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Spending Pattern (Last 7 Days)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                height: 260,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    barGroups: List.generate(7, (index) {
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: dailyTotals[index],
                            color: const Color(0xFF5146C8),
                            width: 18,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final day = now.subtract(
                              Duration(days: 6 - value.toInt()),
                            );

                            const labels = [
                              'Sun', 'Mon', 'Tue', 'Wed',
                              'Thu', 'Fri', 'Sat'
                            ];

                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                labels[day.weekday % 7],
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: true),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Category-wise Expenses',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: categoryTotals.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('No expense data available'),
                )
                    : Column(
                  children: [
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sections: List.generate(
                            categoryTotals.length,
                                (index) {
                              final entry = categoryTotals.entries
                                  .elementAt(index);

                              final colors = [
                                Colors.blue,
                                Colors.orange,
                                Colors.green,
                                Colors.red,
                                Colors.purple,
                                Colors.teal,
                                Colors.pink,
                              ];

                              return PieChartSectionData(
                                value: entry.value,
                                color: colors[index % colors.length],
                                title: entry.key,
                                radius: 85,
                                titleStyle: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    ...categoryTotals.entries.map((entry) {
                      return ListTile(
                        title: Text(entry.key),
                        trailing: Text(
                          'Rs. ${entry.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}