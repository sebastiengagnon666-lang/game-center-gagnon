import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KingOfTokyoScreen extends StatefulWidget {
  const KingOfTokyoScreen({super.key});
  @override
  State<KingOfTokyoScreen> createState() => _KingOfTokyoScreenState();
}

class _KingOfTokyoScreenState extends State<KingOfTokyoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  int hp = 10, points = 0, energy = 0;
  int aiHp = 10, aiPoints = 0;
  bool inTokyo = false;
  String status = 'Lance les dés';
  List<String> dice = [];

  void _roll() {
    final faces = ['1','2','3','❤️','⚡','爪'];
    dice = List.generate(6, (_) => faces[_random.nextInt(6)]);
    setState(() {
      int heal = dice.where((d) => d == '❤️').length;
      int atk = dice.where((d) => d == '爪').length;
      energy += dice.where((d) => d == '⚡').length;
      for (final v in ['1','2','3']) {
        final n = dice.where((d) => d == v).length;
        if (n >= 3) points += int.parse(v) + (n - 3);
      }
      if (heal > 0 && !inTokyo) hp = (hp + heal).clamp(0, 10);
      if (atk > 0) {
        if (inTokyo) { aiHp -= atk; status = 'Attaque depuis Tokyo -$atk'; }
        else { status = 'Attaque $atk — entre à Tokyo ?'; inTokyo = true; points += 1; }
      } else {
        status = 'Dés résolus';
      }
      if (aiHp <= 0 || points >= 20) status = 'Victoire !';
      if (hp <= 0) status = 'K.O. — perdu';
      // AI
      aiPoints += _random.nextInt(2);
      if (inTokyo && _random.nextBool()) { hp -= 1 + _random.nextInt(2); }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('KING OF TOKYO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: () => setState(() { hp=10; points=0; energy=0; aiHp=10; aiPoints=0; inTokyo=false; dice=[]; status='Lance'; }))]),
      body: SafeArea(child: Padding(padding: EdgeInsets.all(16), child: Column(children: [
        Text(status, style: TextStyle(color: Colors.white70)),
        SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Text('❤️ $hp  ⭐ $points  ⚡ $energy', style: TextStyle(color: _gold, fontSize: 16)),
          Text('IA ❤️ $aiHp  ⭐ $aiPoints', style: TextStyle(color: Colors.redAccent)),
        ]),
        if (inTokyo) Text('📍 TU ES À TOKYO', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Wrap(spacing: 8, children: dice.map((d) => Container(
          width: 48, height: 48, decoration: BoxDecoration(color: Color(0xFF1A2030), borderRadius: BorderRadius.circular(8), border: Border.all(color: _gold.withOpacity(0.5))),
          child: Center(child: Text(d, style: TextStyle(fontSize: 20))),
        )).toList()),
        Spacer(),
        FilledButton(onPressed: hp > 0 && aiHp > 0 && points < 20 ? _roll : null, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 52)), child: Text('LANCER LES DÉS')),
      ]))),
    );
  }
}
