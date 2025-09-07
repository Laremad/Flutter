import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/citation.dart';

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com/quotes/random';

  // Récupère une citation aléatoire depuis l'API DummyJSON
  static Future<Citation> fetchRandomQuote() async {
    try {
      print('Appel API: $_baseUrl');
      
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
      );

        print(' Status code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print(' Citation reçue: ${jsonData['quote']}');
        
        return Citation.fromJson(jsonData);
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}: ${response.reasonPhrase}');
      }
    } on http.ClientException catch (e) {
      print(' Erreur réseau: $e');
      throw Exception('Problème de connexion internet');
    } on FormatException catch (e) {
      print(' Erreur JSON: $e');
      throw Exception('Erreur dans le format des données reçues');
    } catch (e) {
      print(' Erreur inconnue: $e');
      throw Exception('Une erreur inattendue s\'est produite: $e');
    }
  }

  // Teste la connexion à l'API
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl))
          .timeout(Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}