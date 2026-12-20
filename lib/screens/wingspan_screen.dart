import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WingspanScreen extends StatefulWidget {
  const WingspanScreen({super.key});
  @override
  State<WingspanScreen> createState() => _WingspanScreenState();
}

class _WingspanScreenState extends State<WingspanScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final birds = ['Mésange', 'Aigle', 'Hibou', 'Canard', 'Rouge-gorge', 'Faucon', 'Cigogne', 'Pingouin'];
  List<String> habitats = [];
  int food = 3;
  int score = 0;
  String status = 'Joue des oiseaux ou gagne de la nourriture';

  void _gainFood() {
    setState(() {
      food += 1 + _random.nextInt(2);
      status = 'Nourriture: $food';
    });
  }

  void _playBird() {
    if (food < 1) {
      setState(() => status = 'Pas assez de nourriture');
      return;
    }
    setState(() {
      food--;
      final b = birds[_random.nextInt(birds.length)];
      habitats.add(b);
      score += 1 + _random.nextInt(3);
      status = '$b joué — Score $score';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('WINGSPAN', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _gold),
            onPressed: () {
              setState(() {
                habitats.clear();
                food = 3;
                score = 0;
                status = 'Nouvelle partie';
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(status, style: const TextStyle(color: Colors.white70)),
              Text('🍎 $food   ⭐ $score   🐦 ${habitats.length}', style: const TextStyle(color: _gold, fontSize: 18)),
              Expanded(
                child: ListView(
                  children: [
                    for (final b in habitats)
                      Card(
                        color: const Color(0xFF1B5E20),
                        child: ListTile(title: Text(b, style: const TextStyle(color: Colors.white))),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _gainFood,
                      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                      child: const Text('NOURRITURE'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: _playBird,
                      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                      child: const Text('OISEAU'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
