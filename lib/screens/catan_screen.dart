import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CatanScreen extends StatefulWidget {
  const CatanScreen({super.key});
  @override
  State<CatanScreen> createState() => _CatanScreenState();
}

class _CatanScreenState extends State<CatanScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _resNames = ['Bois', 'Brique', 'Mouton', 'Blé', 'Minerai'];
  final _resColors = [Color(0xFF2E7D32), Color(0xFFC62828), Color(0xFFAED581), Color(0xFFF9A825), Color(0xFF546E7A)];
  late List<int> res;
  int vp = 0;
  String status = 'Collecte des ressources, construis';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    res = List.filled(5, 0);
    vp = 0;
    status = 'Lance le dé pour récolter';
    setState(() {});
  }

  void _roll() {
    final d = 2 + _random.nextInt(11);
    final r = _random.nextInt(5);
    final n = d >= 6 && d <= 8 ? 2 : 1;
    setState(() {
      res[r] += n;
      status = 'Dé $d → +$n ${_resNames[r]}';
    });
  }

  void _build(String what) {
    setState(() {
      if (what == 'route' && res[0] >= 1 && res[1] >= 1) {
        res[0]--; res[1]--; status = 'Route construite';
      } else if (what == 'colonie' && res[0] >= 1 && res[1] >= 1 && res[2] >= 1 && res[3] >= 1) {
        res[0]--; res[1]--; res[2]--; res[3]--; vp++; status = 'Colonie +1 PV';
      } else if (what == 'ville' && res[3] >= 2 && res[4] >= 3) {
        res[3] -= 2; res[4] -= 3; vp += 2; status = 'Ville +2 PV';
      } else {
        status = 'Ressources insuffisantes';
      }
      if (vp >= 10) status = 'Victoire ! $vp PV';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('CATAN', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Padding(padding: EdgeInsets.all(16), child: Column(children: [
        Text('$status — $vp PV', style: TextStyle(color: Colors.white70)),
        SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: List.generate(5, (i) => Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: _resColors[i], borderRadius: BorderRadius.circular(10)),
          child: Text('${_resNames[i]}: ${res[i]}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ))),
        Spacer(),
        FilledButton(onPressed: _roll, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: Text('LANCER LE DÉ')),
        SizedBox(height: 8),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => _build('route'), style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('Route'))),
          SizedBox(width: 6),
          Expanded(child: OutlinedButton(onPressed: () => _build('colonie'), style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('Colonie'))),
          SizedBox(width: 6),
          Expanded(child: OutlinedButton(onPressed: () => _build('ville'), style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('Ville'))),
        ]),
      ]))),
    );
  }
}
