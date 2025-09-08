import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String titre;
  
  @HiveField(2)
  final double montant;
  
  @HiveField(3)
  final ExpenseCategory category;
  
  @HiveField(4)
  final DateTime date;
  
  @HiveField(5)
  final String? note;

  Expense({
    required this.id,
    required this.titre,
    required this.montant,
    required this.category,
    required this.date,
    this.note,
  });

  // Formatage avec séparateur de milliers pour CFA
  String get formattedAmount {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(montant.round())} Fcfa';
  }
}

@HiveType(typeId: 1)
enum ExpenseCategory {
  @HiveField(0)
  alimentation,
  @HiveField(1)
  transport,
  @HiveField(2)
  loisirs,
  @HiveField(3)
  sante,
  @HiveField(4)
  logement,
  @HiveField(5)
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
        return '🍚'; // Riz (plus représentatif du Sénégal)
      case ExpenseCategory.transport:
        return '🚌'; // Bus/car rapide
      case ExpenseCategory.loisirs:
        return '🎭'; // Culture/loisirs
      case ExpenseCategory.sante:
        return '🏥'; // Santé
      case ExpenseCategory.logement:
        return '🏠'; // Logement
      case ExpenseCategory.autres:
        return '📦'; // Autres
    }
  }
}