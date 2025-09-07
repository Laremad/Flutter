import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import '../widgets/expense_list_item.dart';
import 'add_expense.dart';
import 'stats.dart';

class Home extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appTitle),
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Stats()),
              );
            },
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          if (expenseProvider.expenses.isEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            children: [
              _buildTotalCard(context, expenseProvider),
              _buildFilterChips(context, expenseProvider),
              Expanded(
                child: ListView.builder(
                  itemCount: expenseProvider.expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenseProvider.expenses[index];
                    return ExpenseListItem(expense: expense);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddExpense()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: AppConstants.iconSizeXL * 1.5,
            color: Colors.grey,
          ),
          SizedBox(height: AppConstants.paddingM),
          Text(
            AppConstants.noExpensesMessage,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: AppConstants.paddingS),
          Text(
            AppConstants.addFirstExpenseMessage,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context, ExpenseProvider provider) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(AppConstants.paddingM),
      padding: EdgeInsets.all(AppConstants.paddingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            provider.hasActiveFilters ? 'Total filtré' : 'Total dépensé',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppConstants.textSizeL,
            ),
          ),
          SizedBox(height: AppConstants.paddingS),
          Text(
            '${provider.totalExpenses.toStringAsFixed(2)} €',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppConstants.textSizeXXXL,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (provider.hasActiveFilters) ...[
            SizedBox(height: AppConstants.paddingXS),
            Text(
              '${provider.expenseCount} dépense(s)',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: AppConstants.textSizeM,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, ExpenseProvider provider) {
    return Container(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
        children: [
          _buildFilterChip(
            context,
            'Toutes',
            provider.selectedCategory == null,
            () => provider.filterByCategory(null),
          ),
          ...ExpenseCategory.values.map((category) =>
            _buildFilterChip(
              context,
              '${category.icon} ${category.displayName}',
              provider.selectedCategory == category,
              () => provider.filterByCategory(category),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(right: AppConstants.paddingS),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }
}
