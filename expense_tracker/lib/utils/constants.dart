import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // AJOUTER CET IMPORT

class AppConstants {
  // Couleurs de l'application
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color surfaceColor = Color(0xFFFFFBFE);
  static const Color backgroundColor = Color(0xFFF5F5F5);

  // Couleurs pour les catégories
  static const Map<String, Color> categoryColors = {
    'alimentation': Color.fromARGB(255, 236, 90, 171),
    'transport': Color(0xFF2196F3),
    'loisirs': Color.fromARGB(255, 221, 97, 243),
    'sante': Color(0xFF4CAF50),
    'logement': Color.fromARGB(255, 226, 123, 85),
    'autres': Color.fromARGB(255, 140, 198, 228),
  };

  // Espacements
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Rayons de bordure
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Tailles de texte
  static const double textSizeS = 12.0;
  static const double textSizeM = 14.0;
  static const double textSizeL = 16.0;
  static const double textSizeXL = 18.0;
  static const double textSizeXXL = 24.0;
  static const double textSizeXXXL = 32.0;

  // Tailles d'icônes
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;

  // Contraintes
  static const double maxFormWidth = 400.0;
  static const double minButtonHeight = 48.0;

  // Animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration quickAnimation = Duration(milliseconds: 150);

  // Formats de date
  static const String dateFormatDisplay = 'dd/MM/yyyy';
  static const String dateFormatFull = 'EEEE dd MMMM yyyy';
  static const String monthFormat = 'MMMM yyyy';

  // Messages
  static const String appTitle = 'Gestionnaire de Dépenses';
  static const String noExpensesMessage = 'Aucune dépense enregistrée';
  static const String addFirstExpenseMessage =
      'Appuyez sur + pour ajouter votre première dépense';
  static const String deleteConfirmTitle = 'Supprimer la dépense';
  static const String deleteConfirmMessage =
      'Êtes-vous sûr de vouloir supprimer cette dépense ?';
  static const String expenseAddedMessage = 'Dépense ajoutée !';
  static const String expenseDeletedMessage = 'Dépense supprimée';
  static const String expenseUpdatedMessage = 'Dépense modifiée !';

  // Validation
  static const String requiredFieldMessage = 'Ce champ est obligatoire';
  static const String invalidAmountMessage = 'Montant invalide';
  static const String titleRequiredMessage = 'Veuillez saisir un titre';
  static const String amountRequiredMessage = 'Veuillez saisir un montant';

  // Limites pour CFA
  static const double maxExpenseAmount = 10000000;
  static const int maxTitleLength = 50;
  static const int maxNoteLength = 200;

  // FONCTION DE FORMATAGE CFA
  static String formatAmountCFA(double amount) {
  final formatter = NumberFormat('#,##0', 'fr_FR');
  return '${formatter.format(amount.toInt())} Fcfa';
}
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.dark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
