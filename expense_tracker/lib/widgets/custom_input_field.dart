import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

class CustomInputField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool obscureText;
  final int maxLines;
  final int? maxLength;
  final VoidCallback? onTap;
  final bool readOnly;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final bool enabled;

  const CustomInputField({
    Key? key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.suffixIcon,
    this.prefixIcon,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.onTap,
    this.readOnly = false,
    this.onChanged,
    this.focusNode,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      maxLines: maxLines,
      maxLength: maxLength,
      onTap: onTap,
      readOnly: readOnly,
      onChanged: onChanged,
      focusNode: focusNode,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          borderSide: BorderSide(
            color: AppConstants.errorColor,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
          borderSide: BorderSide(
            color: AppConstants.errorColor,
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: maxLines > 1 ? AppConstants.paddingM : AppConstants.paddingS,
        ),
        counterStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

// Champs spécialisés
class AmountInputField extends CustomInputField {
  AmountInputField({
    Key? key,
    String label = 'Montant (CFA)',
    TextEditingController? controller,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) : super(
    key: key,
    label: label,
    controller: controller,
    keyboardType: TextInputType.number, // Supprime les décimales
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly, // Uniquement des chiffres entiers
    ],
    validator: validator ?? _defaultAmountValidator,
    onChanged: onChanged,
    suffixIcon: Container(
      width: 60,
      child: Center(
        child: Text(
          'CFA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
      ),
    ),
  );

  static String? _defaultAmountValidator(String? value) {
    if (value?.isEmpty ?? true) {
      return AppConstants.amountRequiredMessage;
    }
    final amount = double.tryParse(value!);
    if (amount == null || amount <= 0) {
      return AppConstants.invalidAmountMessage;
    }
    if (amount > AppConstants.maxExpenseAmount) {
      return 'Montant trop élevé';
    }
    return null;
  }
}

class TitleInputField extends CustomInputField {
  TitleInputField({
    Key? key,
    String label = 'Titre',
    TextEditingController? controller,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) : super(
    key: key,
    label: label,
    controller: controller,
    maxLength: AppConstants.maxTitleLength,
    validator: validator ?? _defaultTitleValidator,
    onChanged: onChanged,
  );

  static String? _defaultTitleValidator(String? value) {
    if (value?.isEmpty ?? true) {
      return AppConstants.titleRequiredMessage;
    }
    if (value!.length > AppConstants.maxTitleLength) {
      return 'Titre trop long';
    }
    return null;
  }
}

class NoteInputField extends CustomInputField {
  NoteInputField({
    Key? key,
    String label = 'Note (optionnel)',
    TextEditingController? controller,
    Function(String)? onChanged,
  }) : super(
    key: key,
    label: label,
    controller: controller,
    maxLines: 3,
    maxLength: AppConstants.maxNoteLength,
    onChanged: onChanged,
  );
}

class SearchInputField extends CustomInputField {
  SearchInputField({
    Key? key,
    String label = 'Rechercher...',
    TextEditingController? controller,
    Function(String)? onChanged,
    VoidCallback? onClear,
  }) : super(
    key: key,
    label: label,
    controller: controller,
    onChanged: onChanged,
    prefixIcon: Icon(Icons.search),
    suffixIcon: controller?.text.isNotEmpty == true
        ? IconButton(
            icon: Icon(Icons.clear),
            onPressed: () {
              controller?.clear();
              onClear?.call();
            },
          )
        : null,
  );
}