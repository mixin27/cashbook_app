import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CategoryPieChart extends StatefulWidget {
  final String title;
  final Map<String, double> categoryData;
  final bool isExpense;

  const CategoryPieChart({
    super.key,
    required this.title,
    required this.categoryData,
    required this.isExpense,
  });

  @override
  State<CategoryPieChart> createState() => CategoryPieChartState();
}

class CategoryPieChartState extends State<CategoryPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryData.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = widget.categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final total = sortedEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.value,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            Row(
              spacing: 6,
              children: [
                // Pie chart
                Expanded(
                  flex: 2,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback:
                              (FlTouchEvent event, pieTouchResponse) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      pieTouchResponse == null ||
                                      pieTouchResponse.touchedSection == null) {
                                    touchedIndex = -1;
                                    return;
                                  }
                                  touchedIndex = pieTouchResponse
                                      .touchedSection!
                                      .touchedSectionIndex;
                                });
                              },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 20,
                        sections: _generateSections(sortedEntries, total),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Legend
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: sortedEntries.take(5).map((entry) {
                      final index = sortedEntries.indexOf(entry);
                      final percentage = (entry.value / total * 100);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _getColor(index),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${entry.value.toStringAsFixed(2)} (${percentage.toStringAsFixed(1)}%)',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            if (sortedEntries.length > 5) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '+${sortedEntries.length - 5} more categories',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _generateSections(
    List<MapEntry<String, double>> entries,
    double total,
  ) {
    return entries.asMap().entries.map((entry) {
      final index = entry.key;
      final isTouched = index == touchedIndex;
      final fontSize = isTouched ? 16.0 : 12.0;
      final radius = isTouched ? 60.0 : 50.0;

      final percentage = (entry.value.value / total * 100);

      return PieChartSectionData(
        color: _getColor(index),
        value: entry.value.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Color _getColor(int index) {
    final colors = widget.isExpense
        ? [
            Colors.red.shade400,
            Colors.red.shade300,
            Colors.red.shade200,
            Colors.red.shade100,
            Colors.orange.shade400,
            Colors.orange.shade300,
            Colors.orange.shade200,
            Colors.deepOrange.shade400,
            Colors.deepOrange.shade300,
            Colors.pink.shade300,
          ]
        : [
            Colors.green.shade400,
            Colors.green.shade300,
            Colors.green.shade200,
            Colors.lightGreen.shade400,
            Colors.lightGreen.shade300,
            Colors.teal.shade400,
            Colors.teal.shade300,
            Colors.cyan.shade400,
            Colors.cyan.shade300,
            Colors.blue.shade300,
          ];

    return colors[index % colors.length];
  }
}
