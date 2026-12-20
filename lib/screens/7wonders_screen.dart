import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SevenWondersScreen extends StatefulWidget {
  const SevenWondersScreen({super.key});
  @override
  State<SevenWondersScreen> createState() => _SevenWondersScreenState();
}

class _SevenWondersScreenState extends State<SevenWondersScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final types = ['Ressource', 'Civil', 'Militaire', 'Science', 'Commerce', 'Guilde'];
  final colors = [Color(0xFF8D6E63), Color(0xFF42A5F5), Color(0xFFE53935), Color(0xFF66BB6A), Color(0xFFFFCA28), Color(0xFFAB47BC)];
  late List<int> hand;
  late List<int> played;
  int coins = 3, military = 0, points = 0;
  int age = 1;
  String status = 'Choisis une carte à jouer';

  @override
  void initState() { super.initState(); _newAge(); }

  void _newAge() {
    hand = List.generate(7, (_) => _random.nextInt(types.length));
    if (age == 1) played = [];
    status = 'Âge $age — joue une carte';
    setState(() {});
  }

  void _play(int i) {
    setState(() {
      final t = hand.removeAt(i);
      played.add(t);
      if (t == 0) coins++;
      if (t == 1) points += 2;
      if (t == 2) military++;
      if (t == 3) points += 1;
      if (t == 4) coins += 2;
      if (t == 5) points += 3;
      status = '${types[t]} joué';
      if (hand.isEmpty) {
        if (age < 3) { age++; _newAge(); }
        else { points += military; status = 'Fin — Score $points (mil $military)'; }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('7 WONDERS', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: () { age=1; coins=3; military=0; points=0; _newAge(); })]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status — 🪙$coins ⭐$points ⚔️$military', style: TextStyle(color: Colors.white70))),
        Expanded(child: GridView.builder(
          padding: EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.8),
          itemCount: hand.length,
          itemBuilder: (_, i) {
            final t = hand[i];
            return GestureDetector(onTap: () => _play(i), child: Container(
              decoration: BoxDecoration(color: colors[t], borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(types[t], textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            ));
          },
        )),
      ])),
    );
  }
}
