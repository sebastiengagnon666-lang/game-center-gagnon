import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RiskScreen extends StatefulWidget {
  const RiskScreen({super.key});
  @override
  State<RiskScreen> createState() => _RiskScreenState();
}

class _RiskScreenState extends State<RiskScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<int> territories;
  late List<int> aiTroops;
  int selected = -1;
  String status = 'Sélectionne un territoire puis attaque';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    territories = List.generate(8, (_) => 2 + _random.nextInt(4));
    aiTroops = List.generate(8, (_) => 2 + _random.nextInt(4));
    selected = -1;
    status = 'Choisis ton territoire puis une cible IA';
    setState(() {});
  }

  void _tap(int i, bool isAi) {
    if (!isAi) {
      setState(() { selected = i; status = 'Attaque depuis ${i + 1} (${territories[i]} troupes)'; });
      return;
    }
    if (selected < 0 || territories[selected] < 2) return;
    setState(() {
      final att = 1 + _random.nextInt(6);
      final def = 1 + _random.nextInt(6);
      if (att > def) {
        aiTroops[i]--;
        if (aiTroops[i] <= 0) {
          aiTroops[i] = 0;
          territories[selected] = (territories[selected] - 1).clamp(1, 99);
          status = 'Victoire $att vs $def — conquis !';
        } else {
          status = 'Attaque réussie $att vs $def';
        }
      } else {
        territories[selected]--;
        status = 'Défense tient $def >= $att';
      }
      selected = -1;
      if (aiTroops.every((t) => t <= 0)) status = 'Tu domines le monde !';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('RISK', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white70, fontSize: 13))),
        Text('Tes territoires', style: TextStyle(color: _gold)),
        Wrap(spacing: 8, children: List.generate(8, (i) => GestureDetector(
          onTap: () => _tap(i, false),
          child: Container(width: 64, height: 48, margin: EdgeInsets.all(4),
            decoration: BoxDecoration(color: selected == i ? _gold : Color(0xFF1565C0), borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text('${territories[i]}', style: TextStyle(color: selected == i ? Colors.black : Colors.white, fontWeight: FontWeight.bold)))),
        ))),
        SizedBox(height: 16),
        Text('Territoires IA', style: TextStyle(color: Colors.redAccent)),
        Wrap(spacing: 8, children: List.generate(8, (i) => GestureDetector(
          onTap: () => _tap(i, true),
          child: Container(width: 64, height: 48, margin: EdgeInsets.all(4),
            decoration: BoxDecoration(color: aiTroops[i] > 0 ? Color(0xFFC62828) : Color(0xFF333333), borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text('${aiTroops[i]}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
        ))),
      ])),
    );
  }
}
