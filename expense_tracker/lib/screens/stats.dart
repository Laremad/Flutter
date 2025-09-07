import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import '../widgets/expense_chart.dart';

class Stats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Statistiques'),
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          final categoryTotals = expenseProvider.getCategoryTotals(includeFilters: false);
          final totalExpenses = expenseProvider.totalAllExpenses;

          if (totalExpenses == 0) {
            return _buildEmptyState(context);
          }

          return ListView(
            padding: EdgeInsets.all(AppConstants.paddingM),
            children: [
              _buildOverviewCards(context, expenseProvider),
              SizedBox(height: AppConstants.paddingL),
              
              _buildSectionTitle(context, 'Répartition par catégorie'),
              SizedBox(height: AppConstants.paddingM),
              
              ExpenseChart(
                categoryTotals: categoryTotals,
                totalAmount: totalExpenses,
              ),
              SizedBox(height: AppConstants.paddingL),
              
              _buildCategoryDetails(context, categoryTotals, totalExpenses),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: AppConstants.iconSizeXL * 1.5,
            color: Colors.grey,
          ),
          SizedBox(height: AppConstants.paddingM),
          Text(
            'Aucune donnée à afficher',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCards(BuildContext context, ExpenseProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
           'Total',
            AppConstants.formatAmountCFA(provider.totalAllExpenses),
            Icons.money,
          AppConstants.primaryColor,
          ),
        ),
        SizedBox(width: AppConstants.paddingM),
        Expanded(
          child: _buildStatCard(
            context,
            'Dépenses',
            '${provider.totalExpenseCount}',
            Icons.receipt,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppConstants.iconSizeL),
            SizedBox(height: AppConstants.paddingS),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: AppConstants.paddingXS),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCategoryDetails(BuildContext context, Map<ExpenseCategory, double> categoryTotals, double totalExpenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Détails par catégorie'),
        SizedBox(height: AppConstants.paddingM),
        ...ExpenseCategory.values
            .where((category) => (categoryTotals[category] ?? 0) > 0)
            .map((category) => _buildCategoryDetailItem(
              context, 
              category, 
              categoryTotals[category] ?? 0, 
              totalExpenses
            )),
      ],
    );
  }

  Widget _buildCategoryDetailItem(BuildContext context, ExpenseCategory category, double amount, double total) {
    final percentage = (amount / total * 100);
    final color = AppConstants.categoryColors[category.name] ?? Colors.grey;
    
    return Card(
      margin: EdgeInsets.only(bottom: AppConstants.paddingS),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingM),
        child: Row(
          children: [
            Container(
              width: AppConstants.iconSizeL,
              height: AppConstants.iconSizeL,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Center(
                child: Text(category.icon, style: TextStyle(fontSize: 16)),
              ),
            ),
            SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
            SizedBox(width: AppConstants.paddingM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
               Text(
              '${amount.toInt()} CFA', // Supprime complètement les décimales
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
             Text(
             '${percentage.toStringAsFixed(1)}%', // Garde 1 décimale pour le pourcentage
               style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}