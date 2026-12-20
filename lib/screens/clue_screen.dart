import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ClueScreen extends StatefulWidget {
  const ClueScreen({super.key});
  @override
  State<ClueScreen> createState() => _ClueScreenState();
}

class _ClueScreenState extends State<ClueScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final suspects = ['Moutarde', 'Pervenche', 'Olive', 'Orchidée', 'Violet', 'Rose'];
  final weapons = ['Corde', 'Poignard', 'Barre', 'Révolver', 'Chandelier', 'Clé'];
  final rooms = ['Cuisine', 'Salon', 'Bureau', 'Bibliothèque', 'Hall', 'Véranda'];
  late String secretS, secretW, secretR;
  late List<String> known;
  late List<String> pool;
  String status = 'Déduis le suspect, l’arme et le lieu';
  bool won = false;

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    secretS = suspects[_random.nextInt(suspects.length)];
    secretW = weapons[_random.nextInt(weapons.length)];
    secretR = rooms[_random.nextInt(rooms.length)];
    known = [];
    // reveal some cards
    pool = [...suspects, ...weapons, ...rooms];
    pool.remove(secretS); pool.remove(secretW); pool.remove(secretR);
    pool.shuffle(_random);
    known = pool.take(6).toList();
    won = false;
    status = 'Tu connais certaines cartes. Fais une accusation.';
    setState(() {});
  }


  void _accuse(String s, String w, String r) {
    setState(() {
      if (s == secretS && w == secretW && r == secretR) {
        won = true;
        status = 'Bravo ! $s avec $w dans $r';
      } else {
        status = 'Faux ! Ce n’est pas ça.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('CLUE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: ListView(padding: EdgeInsets.all(16), children: [
        Text(status, style: TextStyle(color: Colors.white70)),
        SizedBox(height: 12),
        Text('Cartes vues: ${known.join(", ")}', style: TextStyle(color: _gold, fontSize: 12)),
        SizedBox(height: 16),
        Text('Suspects', style: TextStyle(color: Colors.white54)),
        Wrap(spacing: 6, children: suspects.map((s) => ActionChip(label: Text(s), onPressed: () => _pickS(s))).toList()),
        Text('Armes', style: TextStyle(color: Colors.white54)),
        Wrap(spacing: 6, children: weapons.map((w) => ActionChip(label: Text(w), onPressed: () => _pickW(w))).toList()),
        Text('Lieux', style: TextStyle(color: Colors.white54)),
        Wrap(spacing: 6, children: rooms.map((r) => ActionChip(label: Text(r), onPressed: () => _pickR(r))).toList()),
        SizedBox(height: 16),
        if (_s != null && _w != null && _r != null)
          FilledButton(onPressed: won ? null : () => _accuse(_s!, _w!, _r!), style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: Text('ACCUSER: $_s / $_w / $_r')),
      ])),
    );
  }

  String? _s, _w, _r;
  void _pickS(String s) => setState(() => _s = s);
  void _pickW(String w) => setState(() => _w = w);
  void _pickR(String r) => setState(() => _r = r);
}
