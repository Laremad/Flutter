import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import '../widgets/custom_input_field.dart';

class AddExpense extends StatefulWidget {
  final Expense? expenseToEdit;

  const AddExpense({Key? key, this.expenseToEdit}) : super(key: key);

  @override
  _AddExpenseState createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  ExpenseCategory _selectedCategory = ExpenseCategory.autres;
  DateTime _selectedDate = DateTime.now();

  bool get isEditing => widget.expenseToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final expense = widget.expenseToEdit!;
      _titleController.text = expense.titre;
      _amountController.text = expense.montant.toString();
      _noteController.text = expense.note ?? '';
      _selectedCategory = expense.category;
      _selectedDate = expense.date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier Dépense' : 'Nouvelle Dépense'),
        actions: [
          TextButton(
            onPressed: _saveExpense,
            child: Text(
              'SAUVER',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(AppConstants.paddingM),
          children: [
            TitleInputField(
              controller: _titleController,
            ),
            SizedBox(height: AppConstants.paddingM),
            
            AmountInputField(
              controller: _amountController,
            ),
            SizedBox(height: AppConstants.paddingM),
            
            _buildCategoryDropdown(),
            SizedBox(height: AppConstants.paddingM),
            
            _buildDateSelector(),
            SizedBox(height: AppConstants.paddingM),
            
            NoteInputField(
              controller: _noteController,
            ),
            SizedBox(height: AppConstants.paddingL),
            
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<ExpenseCategory>(
      value: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Catégorie',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
      ),
      items: ExpenseCategory.values.map((category) {
        return DropdownMenuItem(
          value: category,
          child: Row(
            children: [
              Text(category.icon, style: TextStyle(fontSize: 20)),
              SizedBox(width: AppConstants.paddingS),
              Text(category.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCategory = value!;
        });
      },
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          suffixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(DateFormat(AppConstants.dateFormatDisplay).format(_selectedDate)),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _saveExpense,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, AppConstants.minButtonHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
      ),
      child: Text(
        isEditing ? 'MODIFIER' : 'AJOUTER',
        style: TextStyle(
          fontSize: AppConstants.textSizeL,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveExpense() {
    if (_formKey.currentState!.validate()) {
      final expense = Expense(
        id: isEditing ? widget.expenseToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        titre: _titleController.text,
        montant: double.parse(_amountController.text),
        category: _selectedCategory,
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      final provider = Provider.of<ExpenseProvider>(context, listen: false);
      
      if (isEditing) {
        provider.updateExpense(expense);
      } else {
        provider.addExpense(expense);
      }
      
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? AppConstants.expenseUpdatedMessage : AppConstants.expenseAddedMessage),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}