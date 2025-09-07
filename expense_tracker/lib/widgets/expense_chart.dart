import 'package:flutter/material.dart';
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
        _buildSimpleChart(context),
        if (showLegend) ...[
          SizedBox(height: AppConstants.paddingL),
          _buildLegend(context),
        ],
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: 200,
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

  Widget _buildSimpleChart(BuildContext context) {
    return Container(
      height: 200,
      padding: EdgeInsets.all(AppConstants.paddingM),
      child: Column(
        children: [
          Text(
            'Répartition des dépenses',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          SizedBox(height: AppConstants.paddingM),
          Expanded(
            child: ListView.builder(
              itemCount:
                  categoryTotals.entries.where((e) => e.value > 0).length,
              itemBuilder: (context, index) {
                final entries =
                    categoryTotals.entries.where((e) => e.value > 0).toList();
                final entry = entries[index];
                final percentage = (entry.value / totalAmount * 100);
                final color =
                    AppConstants.categoryColors[entry.key.name] ?? Colors.grey;

                return Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: AppConstants.paddingXS),
                  child: Row(
                    children: [
                      Text(entry.key.icon, style: TextStyle(fontSize: 20)),
                      SizedBox(width: AppConstants.paddingS),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key.displayName),
                                Text(
                                    '${entry.value.toStringAsFixed(0)}Fcfa (${percentage.toStringAsFixed(1)}%)'),
                              ],
                            ),
                            SizedBox(height: AppConstants.paddingXS),
                            LinearProgressIndicator(
                              value: percentage / 100,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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

  Widget _buildLegendItem(
      BuildContext context, ExpenseCategory category, double amount) {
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
          Text(category.icon),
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
                '${amount.toStringAsFixed(0)}Fcfa (${percentage.toStringAsFixed(1)}%)',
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
