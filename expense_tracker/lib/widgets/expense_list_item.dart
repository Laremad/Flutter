import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';

class ExpenseListItem extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;
  final bool showCategory;
  final bool enableDismiss;

  const ExpenseListItem({
    Key? key,
    required this.expense,
    this.onTap,
    this.showCategory = true,
    this.enableDismiss = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final widget = _buildListTile(context);
    
    if (!enableDismiss) {
      return widget;
    }
    
    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      confirmDismiss: (direction) => _confirmDelete(context),
      onDismissed: (direction) => _deleteExpense(context),
      child: widget,
    );
  }

  Widget _buildListTile(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingXS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            children: [
              _buildCategoryIcon(context),
              SizedBox(width: AppConstants.paddingM),
              Expanded(child: _buildExpenseInfo(context)),
              _buildAmount(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(BuildContext context) {
    return Container(
      width: AppConstants.iconSizeXL,
      height: AppConstants.iconSizeXL,
      decoration: BoxDecoration(
        color: AppConstants.categoryColors[expense.category.name] ?? Colors.grey,
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Center(
        child: Text(
          expense.category.icon, // CETTE LIGNE EST MAINTENANT CORRIGÉE
          style: TextStyle(fontSize: AppConstants.textSizeL),
        ),
      ),
    );
  }

  Widget _buildExpenseInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          expense.titre,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: AppConstants.paddingXS),
        if (showCategory) ...[
          Text(
            expense.category.displayName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppConstants.categoryColors[expense.category.name],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: AppConstants.paddingXS),
        ],
        Text(
          DateFormat(AppConstants.dateFormatDisplay).format(expense.date),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        if (expense.note != null && expense.note!.isNotEmpty) ...[
          SizedBox(height: AppConstants.paddingXS),
          Text(
            expense.note!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildAmount(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Text(
        expense.formattedAmount,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: EdgeInsets.only(right: AppConstants.paddingL),
      margin: EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: AppConstants.errorColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete, color: Colors.white, size: AppConstants.iconSizeL),
          SizedBox(height: AppConstants.paddingXS),
          Text(
            'Supprimer',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppConstants.textSizeS,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppConstants.deleteConfirmTitle),
        content: Text(AppConstants.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.errorColor,
            ),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _deleteExpense(BuildContext context) {
    Provider.of<ExpenseProvider>(context, listen: false)
        .deleteExpense(expense.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppConstants.expenseDeletedMessage),
        backgroundColor: AppConstants.errorColor,
      ),
    );
  }
}