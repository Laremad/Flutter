import 'package:flutter/material.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(DeApp());
}

class DeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jeu de Dés',
      theme: ThemeData(
        primarySwatch: Colors.pink,
      ),
      home: DeHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DeHomePage extends StatefulWidget {
  @override
  _DeHomePageState createState() => _DeHomePageState();
}

class _DeHomePageState extends State<DeHomePage> {
  int de1 = 1;
  int de2 = 1;
  int scoreChaima = 0;
  int scoreZahra = 0;
  bool joueur1Tour = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> playSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/dice_roll.mp3'));
    } catch (e) {
      print('Erreur de lecture audio: $e');
    }
  }

  void rollDice() async {
    setState(() {
      de1 = Random().nextInt(6) + 1;
      de2 = Random().nextInt(6) + 1;
    });

    await playSound();

    setState(() {
      int scoreTour = de1 + de2;
      joueur1Tour ? scoreChaima += scoreTour : scoreZahra += scoreTour;
      joueur1Tour = !joueur1Tour;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/dicee_logo.png', 
              height: 50,
            ),
            SizedBox(width: 10),
            //Text( style: TextStyle(color: Colors.white)),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/f.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: EdgeInsets.all(20),
              padding: EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color.fromARGB(255, 218, 55, 55), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    joueur1Tour ? "Tour de Chaima" : "Tour de Zahra",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 10.0,
                          color: Colors.black,
                          offset: Offset(2.0, 2.0),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/de$de1.png', height: 100),
                      SizedBox(width: 20),
                      Image.asset('assets/de$de2.png', height: 100),
                    ],
                  ),
                  SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: rollDice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 207, 36, 36),
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Lancer les dés',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Score Chaima: $scoreChaima",
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Score Zahra: $scoreZahra",
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}