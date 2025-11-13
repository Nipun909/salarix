import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CategoryPieChart extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;

  const CategoryPieChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    // ✅ Filter this month's expenses
    final currentMonthExpenses = transactions.where((t) {
      if (t['type'] != 'expense' || t['date'] == null) return false;
      final date = t['date'] is DateTime
          ? t['date']
          : DateTime.tryParse(t['date'].toString());
      return date != null &&
          date.month == now.month &&
          date.year == now.year;
    }).toList();

    if (currentMonthExpenses.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            SizedBox(height: 10),
            Text(
              "No expenses recorded this month 💸",
              style: TextStyle(color: Colors.black54, fontSize: 15),
            ),
          ],
        ),
      );
    }

    // ✅ Calculate totals per category
    final Map<String, double> categoryTotals = {};
    for (var tx in currentMonthExpenses) {
      final category = tx['category'] ?? tx['title'] ?? "Other";
      categoryTotals[category] =
          (categoryTotals[category] ?? 0) + tx['amount'];
    }

    final totalExpense =
    categoryTotals.values.fold(0.0, (sum, value) => sum + value);

    // ✅ Create colors and chart sections
    final colors = _generateModernPalette(categoryTotals.length);
    final pieSections = <PieChartSectionData>[];

    int colorIndex = 0;
    categoryTotals.forEach((category, amount) {
      final percent = (amount / totalExpense) * 100;
      pieSections.add(
        PieChartSectionData(
          color: colors[colorIndex % colors.length],
          value: amount,
          title: "${percent.toStringAsFixed(1)}%",
          radius: 70,
          titleStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
      );
      colorIndex++;
    });

    // ✅ Modern container design
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      child: Container(
        key: ValueKey(categoryTotals.toString()),
        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 4),
            Text(
              "Expenses – ${_getMonthName(now.month)}",
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 16),

            // ✅ Pie Chart
            SizedBox(
              height: 230,
              child: PieChart(
                PieChartData(
                  sections: pieSections,
                  sectionsSpace: 3,
                  centerSpaceRadius: 50,
                  borderData: FlBorderData(show: false),
                ),
                swapAnimationDuration: const Duration(milliseconds: 800),
                swapAnimationCurve: Curves.easeOutCubic,
              ),
            ),

            const SizedBox(height: 24),

            // ✅ Modern Legends
            Wrap(
              spacing: 16,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(categoryTotals.keys.length, (i) {
                final category = categoryTotals.keys.elementAt(i);
                final amount = categoryTotals[category]!;
                return _buildLegend(
                  colors[i % colors.length],
                  category,
                  amount,
                  totalExpense,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 🎨 Modern Color Palette (Soft yet distinct)
  List<Color> _generateModernPalette(int count) {
    final palette = [
      const Color(0xFF6C63FF), // violet
      const Color(0xFF00BFA6), // teal
      const Color(0xFFFF8A65), // coral
      const Color(0xFF4DB6AC), // mint
      const Color(0xFF9575CD), // lavender
      const Color(0xFFFFB74D), // amber
      const Color(0xFFBA68C8), // purple
      const Color(0xFF64B5F6), // blue
      const Color(0xFF81C784), // green
      const Color(0xFFE57373), // red
    ];

    return List.generate(count, (i) => palette[i % palette.length]);
  }

  // 🧩 Modern Legend Widget
  Widget _buildLegend(
      Color color, String label, double amount, double totalExpense) {
    final percent = (amount / totalExpense) * 100;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration:
            BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(width: 6),
          Text(
            "(${percent.toStringAsFixed(1)}%)",
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // 📅 Helper: Month Name
  String _getMonthName(int month) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return months[month - 1];
  }
}
