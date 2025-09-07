import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/local.dart';
import '../widgets/todo_form.dart';

enum TodoFilter { all, pending, completed }

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;
  final Local_storage = LocalStorageService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await Local_storage.loadTodos();
    setState(() {
      _todos = todos;
    });
  }

  Future<void> _saveTodos() async {
    await Local_storage.saveTodos(_todos);
  }

  void _addTodo() {
    if (_titleController.text.trim().isEmpty) return;

    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      createdAt: DateTime.now(),
    );

    setState(() {
      _todos.insert(0, newTodo);
    });

    _titleController.clear();
    _descriptionController.clear();
    _saveTodos();
    Navigator.of(context).pop();
  }

  void _toggleTodo(String todoId) {
    setState(() {
      final index = _todos.indexWhere((todo) => todo.id == todoId);
      if (index != -1) {
        final todo = _todos[index];
        _todos[index] = todo.copyWith(
          isCompleted: !todo.isCompleted,
          completedAt: !todo.isCompleted ? DateTime.now() : null,
        );
      }
    });
    _saveTodos();
  }

  void _deleteTodo(String todoId) {
    setState(() {
      _todos.removeWhere((todo) => todo.id == todoId);
    });
    _saveTodos();
  }

  void _editTodo(Todo todo) {
    _titleController.text = todo.title;
    _descriptionController.text = todo.description;
    
    _showTodoDialog('Modifier la tâche', () {
      if (_titleController.text.trim().isNotEmpty) {
        setState(() {
          final index = _todos.indexWhere((t) => t.id == todo.id);
          if (index != -1) {
            _todos[index] = todo.copyWith(
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
            );
          }
        });
        _titleController.clear();
        _descriptionController.clear();
        _saveTodos();
        Navigator.of(context).pop();
      }
    });
  }

  List<Todo> get _filteredTodos {
    switch (_currentFilter) {
      case TodoFilter.completed:
        return _todos.where((todo) => todo.isCompleted).toList();
      case TodoFilter.pending:
        return _todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.all:
      default:
        return _todos;
    }
  }

  void _showTodoDialog(String title, VoidCallback onSubmit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Titre de la tâche *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _titleController.clear();
              _descriptionController.clear();
              Navigator.of(context).pop();
            },
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: onSubmit,
            child: Text(title.contains('Modifier') ? 'Modifier' : 'Ajouter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTodos = _filteredTodos;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Ma liste de tâches'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          PopupMenuButton<TodoFilter>(
            onSelected: (filter) {
              setState(() {
                _currentFilter = filter;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: TodoFilter.all, 
                child: Row(
                  children: [
                    Icon(Icons.list, size: 20),
                    SizedBox(width: 8),
                    Text('Toutes les tâches'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: TodoFilter.pending, 
                child: Row(
                  children: [
                    Icon(Icons.schedule, size: 20, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('En cours'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: TodoFilter.completed, 
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 20, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Terminées'),
                  ],
                ),
              ),
            ],
            icon: Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsSection(),
          Expanded(
            child: filteredTodos.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    itemCount: filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = filteredTodos[index];
                      return TodoForm(
                        todo: todo,
                        onToggle: () => _toggleTodo(todo.id),
                        onDelete: () => _deleteTodo(todo.id),
                        onEdit: () => _editTodo(todo),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog('Nouvelle tâche', _addTodo),
        child: Icon(Icons.add),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter une tâche',
      ),
    );
  }

  Widget _buildStatsSection() {
    final totalTodos = _todos.length;
    final completedTodos = _todos.where((todo) => todo.isCompleted).length;
    final pendingTodos = totalTodos - completedTodos;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('Total', totalTodos, Colors.pink, Icons.list),
          _buildStatCard('En cours', pendingTodos, Colors.blue, Icons.schedule),
          _buildStatCard('Terminées', completedTodos, Colors.green, Icons.check_circle),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        SizedBox(height: 8),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12, 
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    String message;
    IconData icon;
    
    switch (_currentFilter) {
      case TodoFilter.completed:
        message = 'Aucune tâche terminée';
        icon = Icons.check_circle_outline;
        break;
      case TodoFilter.pending:
        message = 'Aucune tâche en cours';
        icon = Icons.schedule;
        break;
      case TodoFilter.all:
      default:
        message = 'Aucune tâche ajoutée';
        icon = Icons.task_alt;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18, 
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_currentFilter == TodoFilter.all) ...[
            SizedBox(height: 8),
            Text(
              'Appuyez sur + pour commencer !',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}