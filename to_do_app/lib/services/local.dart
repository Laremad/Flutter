import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/todo.dart';

class LocalStorageService {
  static const String _todosKey = 'todos';
  
  // Singleton pattern
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  // Sauvegarder les todos
  Future<bool> saveTodos(List<Todo> todos) async {
    try {
      print(' Tentative de sauvegarde de ${todos.length} todos...');
      final prefs = await SharedPreferences.getInstance();
      print('SharedPreferences obtenu pour sauvegarde');
      
      final todosJson = todos
          .map((todo) {
            try {
              return json.encode(todo.toJson());
            } catch (e) {
              print(' Erreur encoding todo ${todo.title}: $e');
              return null;
            }
          })
          .where((jsonString) => jsonString != null)
          .cast<String>()
          .toList();
      
      print('📦 ${todosJson.length} todos encodés');
      
      final success = await prefs.setStringList(_todosKey, todosJson);
      print(success ? ' Sauvegarde réussie' : ' Échec de la sauvegarde');
      
      // Vérification immédiate
      final verification = prefs.getStringList(_todosKey) ?? [];
      print('🔍 Vérification: ${verification.length} éléments sauvés');
      
      return success;
    } catch (e) {
      print(' Erreur lors de la sauvegarde: $e');
      print(' Stack trace: ${StackTrace.current}');
      return false;
    }
  }

  // Charger les todos
  Future<List<Todo>> loadTodos() async {
    try {
      print(' Tentative de chargement des todos...');
      final prefs = await SharedPreferences.getInstance();
      print(' SharedPreferences obtenu');
      
      final todosJson = prefs.getStringList(_todosKey) ?? [];
      print(' Données brutes récupérées: ${todosJson.length} éléments');
      
      if (todosJson.isEmpty) {
        print('Aucune donnée trouvée dans SharedPreferences');
        return [];
      }
      
      final todos = todosJson
          .map((todoString) {
            try {
              return Todo.fromJson(json.decode(todoString));
            } catch (e) {
              print(' Erreur parsing todo: $e');
              return null;
            }
          })
          .where((todo) => todo != null)
          .cast<Todo>()
          .toList();
          
      print(' ${todos.length} todos chargés avec succès');
      return todos;
    } catch (e) {
      print(' Erreur lors du chargement: $e');
      print(' Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  // Effacer tous les todos
  Future<bool> clearTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_todosKey);
    } catch (e) {
      print('Erreur lors de la suppression: $e');
      return false;
    }
  }
}