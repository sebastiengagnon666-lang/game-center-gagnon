import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Monopoly simplifié — plateau circulaire, dés, cases, argent.
class MonopolyScreen extends StatefulWidget {
  const MonopolyScreen({super.key});
  @override
  State<MonopolyScreen> createState() => _MonopolyScreenState();
}

class _MonopolyScreenState extends State<MonopolyScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _spaces = [
    'Départ', 'Belleville', 'Caisse', 'Lecourbe', 'Impôt',
    'Montparnasse', 'Vaugirard', 'Chance', 'Courcelles', 'République',
    'Prison', 'La Villette', 'Électricité', 'Neuilly', 'Paradis',
    'Lyon', 'Mozart', 'Caisse', 'Saint-Cour', 'Lafayette',
    'Parc', 'Breteuil', 'Chance', 'Foch', 'Capucines',
    'Saint-Lazare', 'Matignon', 'Malesherbes', 'Eau', 'Henri-Martin',
    'Allez prison', 'Saint-Honoré', 'Chance', 'La Paix', 'Luxe',
    'Gare du Nord',
  ];
  int pos = 0;
  int money = 1500;
  int aiPos = 0;
  int aiMoney = 1500;
  final owned = <int>{};
  final aiOwned = <int>{};
  String status = 'Lance les dés';
  int lastDice = 0;

  void _roll() {
    final d = 1 + _random.nextInt(6) + 1 + _random.nextInt(6);
    setState(() {
      lastDice = d;
      pos = (pos + d) % _spaces.length;
      final name = _spaces[pos];
      if (name == 'Départ') {
        money += 200;
        status = 'Case Départ +200 \$';
      } else if (name == 'Impôt' || name == 'Luxe') {
        money -= 100;
        status = '$name -100 \$';
      } else if (name == 'Allez prison') {
        pos = 10;
        status = 'Prison !';
      } else if (name == 'Chance' || name == 'Caisse') {
        final delta = (_random.nextBool() ? 1 : -1) * (50 + _random.nextInt(100));
        money += delta;
        status = '$name : ${delta > 0 ? "+" : ""}$delta \$';
      } else if (!owned.contains(pos) && !aiOwned.contains(pos) && money >= 100) {
        owned.add(pos);
        money -= 100;
        status = 'Acheté $name (-100 \$)';
      } else if (aiOwned.contains(pos)) {
        money -= 50;
        aiMoney += 50;
        status = 'Loyer à l’IA -50 \$';
      } else {
        status = 'Sur $name';
      }
      // AI turn
      final ad = 1 + _random.nextInt(6) + 1 + _random.nextInt(6);
      aiPos = (aiPos + ad) % _spaces.length;
      final an = _spaces[aiPos];
      if (an != 'Départ' && an != 'Prison' && an != 'Chance' && an != 'Caisse' && an != 'Impôt' && an != 'Luxe' && an != 'Allez prison' && an != 'Parc') {
        if (!owned.contains(aiPos) && !aiOwned.contains(aiPos) && aiMoney >= 100 && _random.nextBool()) {
          aiOwned.add(aiPos);
          aiMoney -= 100;
        }
      }
      if (owned.contains(aiPos)) {
        aiMoney -= 50;
        money += 50;
      }
      if (money <= 0) status = 'Faillite — l’IA gagne';
      if (aiMoney <= 0) status = 'L’IA est ruinée — tu gagnes !';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('MONOPOLY', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _gold),
            onPressed: () => setState(() {
              pos = 0;
              aiPos = 0;
              money = 1500;
              aiMoney = 1500;
              owned.clear();
              aiOwned.clear();
              status = 'Lance les dés';
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(status, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _moneyBox('Toi', money, pos, _spaces[pos]),
                  _moneyBox('IA', aiMoney, aiPos, _spaces[aiPos]),
                ],
              ),
              const SizedBox(height: 20),
              if (lastDice > 0) Text('Dés : $lastDice', style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('Propriétés : ${owned.length}  |  IA : ${aiOwned.length}', style: const TextStyle(color: Colors.white54)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: money > 0 && aiMoney > 0 ? _roll : null,
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 52)),
                child: const Text('LANCER LES DÉS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moneyBox(String label, int m, int p, String space) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151B28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Text('$m \$', style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(space, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}
