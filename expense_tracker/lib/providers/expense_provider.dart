import 'package:flutter/foundation.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  
  // Filtres
  ExpenseCategory? _selectedCategory;
  DateTime? _startDate;
  DateTime? _endDate;
  String _searchQuery = '';
  
  // Getters
  List<Expense> get expenses => _getFilteredExpenses();
  List<Expense> get allExpenses => _expenses;
  ExpenseCategory? get selectedCategory => _selectedCategory;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get searchQuery => _searchQuery;
  
  // Total des dépenses (avec filtres appliqués)
  double get totalExpenses {
    return _getFilteredExpenses().fold(0, (sum, expense) => sum + expense.montant);
  }
  
  // Total de toutes les dépenses (sans filtres)
  double get totalAllExpenses {
    return _expenses.fold(0, (sum, expense) => sum + expense.montant);
  }
  
  // Nombre de dépenses
  int get expenseCount => _getFilteredExpenses().length;
  int get totalExpenseCount => _expenses.length;
  
  // Moyenne des dépenses
  double get averageExpense {
    final filteredExpenses = _getFilteredExpenses();
    return filteredExpenses.isEmpty ? 0 : totalExpenses / filteredExpenses.length;
  }

  /// Ajoute une nouvelle dépense
  Future<void> addExpense(Expense expense) async {
    _expenses.insert(0, expense); // Ajouter en premier
    notifyListeners();
  }

  /// Supprime une dépense
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  /// Met à jour une dépense existante
  Future<void> updateExpense(Expense updatedExpense) async {
    final index = _expenses.indexWhere((expense) => expense.id == updatedExpense.id);
    if (index != -1) {
      _expenses[index] = updatedExpense;
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  // === FILTRES ===

  /// Applique un filtre par catégorie
  void filterByCategory(ExpenseCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Applique un filtre par période
  void filterByDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  /// Applique un filtre de recherche textuelle
  void searchExpenses(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  /// Efface tous les filtres
  void clearFilters() {
    _selectedCategory = null;
    _startDate = null;
    _endDate = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// Retourne les dépenses filtrées
  List<Expense> _getFilteredExpenses() {
    List<Expense> filtered = List.from(_expenses);

    // Filtre par catégorie
    if (_selectedCategory != null) {
      filtered = filtered.where((expense) => expense.category == _selectedCategory).toList();
    }

    // Filtre par date
    if (_startDate != null) {
      filtered = filtered.where((expense) => 
        expense.date.isAfter(_startDate!) || 
        expense.date.isAtSameMomentAs(_startDate!)
      ).toList();
    }
    
    if (_endDate != null) {
      filtered = filtered.where((expense) => 
        expense.date.isBefore(_endDate!.add(Duration(days: 1)))
      ).toList();
    }

    // Filtre par recherche textuelle
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((expense) {
        return expense.titre.toLowerCase().contains(_searchQuery) ||
               expense.category.displayName.toLowerCase().contains(_searchQuery) ||
               (expense.note?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }

    return filtered;
  }

  /// Retourne le total par catégorie
  Map<ExpenseCategory, double> getCategoryTotals({bool includeFilters = true}) {
    Map<ExpenseCategory, double> totals = {};
    final expensesToAnalyze = includeFilters ? _getFilteredExpenses() : _expenses;
    
    for (ExpenseCategory category in ExpenseCategory.values) {
      totals[category] = 0;
    }
    
    for (Expense expense in expensesToAnalyze) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.montant;
    }
    
    return totals;
  }

  /// Retourne les dépenses du mois actuel
  List<Expense> getCurrentMonthExpenses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return _expenses.where((expense) {
      return expense.date.isAfter(startOfMonth.subtract(Duration(days: 1))) &&
             expense.date.isBefore(endOfMonth.add(Duration(days: 1)));
    }).toList();
  }

  /// Retourne le total du mois actuel
  double getCurrentMonthTotal() {
    return getCurrentMonthExpenses().fold(0, (sum, expense) => sum + expense.montant);
  }

  bool get hasActiveFilters {
    return _selectedCategory != null || 
           _startDate != null || 
           _endDate != null || 
           _searchQuery.isNotEmpty;
  }
}
