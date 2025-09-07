import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("")),
     //
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          TextEditingController textEditingController = TextEditingController();

          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text("Entrez une ville"),
                content: TextField(controller: textEditingController),
                actions: [
                  TextButton(
                    onPressed: () async {
                      String city = textEditingController.text.trim();
                      Navigator.pop(context); // ferme la boîte de dialogue
                      if (city.isEmpty) return;

                      await getVilleTemps(city); // Appelle la fonction (n'affiche que dans le terminal)
                    },
                    child: Text("Submit"),
                  ),
                ],
              );
            },
          );
        },
        child: Text("+"),
      ),
    );
  }

  Future<void> getVilleTemps(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=6de76dba8c735d22e9311542de403586&units=metric",
        ),
      );

      //i//

      final data = jsonDecode(response.body);
      print("Ville : ${data["name"]}");
      print("Temperature : ${data["main"]["temp"]} °C");
      print("Temperature_min : ${data["main"]["temp_min"]} °C");
      print("Temperature_max : ${data["main"]["temp_max"]} °C");
      print("Humidité : ${data["main"]["humidite"]} %");
    } catch (e) {
      print("Erreur réseau ou JSON : $e");
    }
  }
}


