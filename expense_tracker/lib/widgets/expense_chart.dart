import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import '../utils/constants.dart';

class ExpenseChart extends StatelessWidget {
  final Map<ExpenseCategory, double> categoryTotals;
  final double totalAmount;
  final bool showPercentage;
  final bool showLegend;

  const ExpenseChart({
    Key? key,
    required this.categoryTotals,
    required this.totalAmount,
    this.showPercentage = true,
    this.showLegend = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (totalAmount == 0) {
      return _buildEmptyState(context);
    }

    return Column(
      children: [
        _buildPieChart(),
        if (showLegend) ...[
          SizedBox(height: AppConstants.paddingL),
          _buildLegend(context),
        ],
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: 250,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: AppConstants.iconSizeXL,
              color: Colors.grey,
            ),
            SizedBox(height: AppConstants.paddingS),
            Text(
              'Aucune donnée à afficher',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    return Container(
      height: 250,
      child: PieChart(
        PieChartData(
          sections: _createPieChartSections(),
          sectionsSpace: 3,
          centerSpaceRadius: 60,
          startDegreeOffset: -90,
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  List<PieChartSectionData> _createPieChartSections() {
    List<PieChartSectionData> sections = [];
    int index = 0;
    
    categoryTotals.forEach((category, amount) {
      if (amount > 0) {
        final percentage = (amount / totalAmount * 100);
        final color = AppConstants.categoryColors[category.name] ?? Colors.grey;
        
        sections.add(
          PieChartSectionData(
            color: color,
            value: amount,
            title: showPercentage ? '${percentage.toStringAsFixed(1)}%' : '',
            radius: 80,
            titleStyle: TextStyle(
              fontSize: AppConstants.textSizeS,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
            titlePositionPercentageOffset: 0.6,
          ),
        );
        index++;
      }
    });
    
    return sections;
  }

  Widget _buildLegend(BuildContext context) {
    return Wrap(
      spacing: AppConstants.paddingS,
      runSpacing: AppConstants.paddingS,
      children: categoryTotals.entries
          .where((entry) => entry.value > 0)
          .map((entry) => _buildLegendItem(context, entry.key, entry.value))
          .toList(),
    );
  }

  Widget _buildLegendItem(BuildContext context, ExpenseCategory category, double amount) {
    final percentage = (amount / totalAmount * 100);
    final color = AppConstants.categoryColors[category.name] ?? Colors.grey;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: AppConstants.paddingXS),
          Text(category.icon, style: TextStyle(fontSize: 16)),
          SizedBox(width: AppConstants.paddingXS),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category.displayName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${AppConstants.formatAmountCFA(amount)} (${percentage.toStringAsFixed(1)}%)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  fontSize: AppConstants.textSizeS,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}