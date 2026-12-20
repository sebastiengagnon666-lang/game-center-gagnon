import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WavelengthScreen extends StatefulWidget {
  const WavelengthScreen({super.key});
  @override
  State<WavelengthScreen> createState() => _WavelengthScreenState();
}

class _WavelengthScreenState extends State<WavelengthScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final scales = [['Froid', 'Chaud'], ['Petit', 'Grand'], ['Pire', 'Meilleur'], ['Rare', 'Commun'], ['Sombre', 'Lumineux']];
  late int scaleIdx;
  late double target; // 0-1
  double guess = 0.5;
  int score = 0;
  String status = 'Estime la position du concept';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    scaleIdx = _random.nextInt(scales.length);
    target = 0.15 + _random.nextDouble() * 0.7;
    guess = 0.5;
    status = 'Où se situe l’idée sur l’échelle ?';
    setState(() {});
  }

  void _confirm() {
    final diff = (guess - target).abs();
    int pts = diff < 0.05 ? 4 : diff < 0.12 ? 3 : diff < 0.2 ? 2 : 0;
    setState(() {
      score += pts;
      status = pts > 0 ? '+$pts points (cible ${(target*100).round()}%)' : 'Raté (cible ${(target*100).round()}%)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = scales[scaleIdx];
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('WAVELENGTH', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: () { score=0; _new(); })]),
      body: SafeArea(child: Padding(padding: EdgeInsets.all(20), child: Column(children: [
        Text(status, style: TextStyle(color: Colors.white70)),
        Text('Score $score', style: TextStyle(color: _gold, fontSize: 18)),
        SizedBox(height: 30),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(s[0], style: TextStyle(color: Colors.white)),
          Text(s[1], style: TextStyle(color: Colors.white)),
        ]),
        Slider(value: guess, onChanged: (v) => setState(() => guess = v), activeColor: _gold),
        Spacer(),
        FilledButton(onPressed: _confirm, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: Text('VALIDER')),
        SizedBox(height: 8),
        OutlinedButton(onPressed: _new, style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('NOUVELLE ÉCHELLE')),
      ]))),
    );
  }
}
