import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PandemicScreen extends StatefulWidget {
  const PandemicScreen({super.key});
  @override
  State<PandemicScreen> createState() => _PandemicScreenState();
}

class _PandemicScreenState extends State<PandemicScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final cities = ['Atlanta', 'Paris', 'Tokyo', 'Le Caire', 'Sydney', 'Lima'];
  late List<int> infection;
  int actions = 4;
  int cures = 0;
  String status = 'Soigne les villes, trouve des remèdes';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    infection = List.generate(6, (_) => _random.nextInt(3));
    actions = 4; cures = 0;
    status = '4 actions par tour';
    setState(() {});
  }

  void _treat(int i) {
    if (actions <= 0 || infection[i] <= 0) return;
    setState(() { infection[i]--; actions--; status = 'Soigné ${cities[i]}'; });
  }

  void _cure() {
    if (actions <= 0) return;
    setState(() {
      actions--; cures++;
      status = cures >= 4 ? 'Victoire — 4 remèdes !' : 'Remède ($cures/4)';
    });
  }

  void _endTurn() {
    setState(() {
      for (var i = 0; i < 2; i++) {
        final c = _random.nextInt(6);
        infection[c] = (infection[c] + 1).clamp(0, 3);
      }
      actions = 4;
      status = infection.any((v) => v >= 3) ? 'Épidémie critique !' : 'Nouveau tour';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('PANDEMIC', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status — Actions: $actions — Remèdes: $cures', style: TextStyle(color: Colors.white70, fontSize: 13))),
        Expanded(child: ListView.builder(padding: EdgeInsets.all(12), itemCount: 6, itemBuilder: (_, i) {
          final level = infection[i];
          return Card(color: Color(0xFF151B28), child: ListTile(
            onTap: () => _treat(i),
            title: Text(cities[i], style: TextStyle(color: Colors.white)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (k) => Icon(Icons.coronavirus, color: k < level ? Colors.red : Colors.white24, size: 20))),
          ));
        })),
        Padding(padding: EdgeInsets.all(12), child: Row(children: [
          Expanded(child: FilledButton(onPressed: _cure, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: Text('REMÈDE'))),
          SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: _endTurn, style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('FIN TOUR'))),
        ])),
      ])),
    );
  }
}
