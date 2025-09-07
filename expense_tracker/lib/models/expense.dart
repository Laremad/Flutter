// models/expense.dart
class Expense {
  final String id;
  final String titre;
  final double montant;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;

  Expense({
    required this.id,
    required this.titre,
    required this.montant,
    required this.category,
    required this.date,
    this.note,
  });

  String get formattedAmount => '${montant.toStringAsFixed(2)} Fcfa';
}

enum ExpenseCategory {
  alimentation,
  transport,
  loisirs,
  sante,
  logement,
  autres,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.alimentation:
        return 'Alimentation';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.loisirs:
        return 'Loisirs';
      case ExpenseCategory.sante:
        return 'Santé';
      case ExpenseCategory.logement:
        return 'Logement';
      case ExpenseCategory.autres:
        return 'Autres';
    }
  }

  String get icon {
    switch (this) {
      case ExpenseCategory.alimentation:
        return '🍕';
      case ExpenseCategory.transport:
        return '🚗';
      case ExpenseCategory.loisirs:
        return '🎬';
      case ExpenseCategory.sante:
        return '⚕️';
      case ExpenseCategory.logement:
        return '🏠';
      case ExpenseCategory.autres:
        return '📦';
    }
  }
}