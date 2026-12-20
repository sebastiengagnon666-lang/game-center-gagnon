import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AventuriersScreen extends StatefulWidget {
  const AventuriersScreen({super.key});
  @override
  State<AventuriersScreen> createState() => _AventuriersScreenState();
}

class _AventuriersScreenState extends State<AventuriersScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final routes = [('Vancouver', 'Montréal', 3), ('Seattle', 'New York', 5), ('Portland', 'Nashville', 4), ('San Francisco', 'Atlanta', 6), ('Los Angeles', 'Miami', 7)];
  late List<int> trainCards; // 5 colors count
  late List<bool> claimed;
  int trains = 45;
  int score = 0;
  String status = 'Réclame des routes avec tes wagons';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    trainCards = List.generate(5, (_) => 2 + _random.nextInt(3));
    claimed = List.filled(routes.length, false);
    trains = 45; score = 0;
    status = 'Pioche ou réclame une route';
    setState(() {});
  }

  void _draw() {
    setState(() {
      trainCards[_random.nextInt(5)] += 2;
      status = 'Wagons piochés';
    });
  }

  void _claim(int i) {
    if (claimed[i] || trains < routes[i][2] as int) return;
    final need = routes[i][2] as int;
    final color = _random.nextInt(5);
    if (trainCards[color] < need) {
      setState(() => status = 'Pas assez de wagons de cette couleur');
      return;
    }
    setState(() {
      trainCards[color] -= need;
      trains -= need;
      claimed[i] = true;
      score += need;
      status = 'Route ${routes[i][0]} → ${routes[i][1]} ! +$need';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('AVENTURIERS DU RAIL', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status — Score $score — Trains $trains', style: TextStyle(color: Colors.white70, fontSize: 13))),
        Text('Wagons: ${trainCards.join(" | ")}', style: TextStyle(color: _gold, fontSize: 12)),
        Expanded(child: ListView.builder(padding: EdgeInsets.all(12), itemCount: routes.length, itemBuilder: (_, i) {
          final r = routes[i];
          return Card(color: claimed[i] ? Color(0xFF1B5E20) : Color(0xFF151B28), child: ListTile(
            title: Text('${r[0]} → ${r[1]}', style: TextStyle(color: Colors.white)),
            subtitle: Text('${r[2]} wagons', style: TextStyle(color: Colors.white54)),
            trailing: claimed[i] ? Icon(Icons.check, color: _gold) : TextButton(onPressed: () => _claim(i), child: Text('PRENDRE', style: TextStyle(color: _gold))),
          ));
        })),
        Padding(padding: EdgeInsets.all(12), child: FilledButton(onPressed: _draw, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: Text('PIOCHER WAGONS'))),
      ])),
    );
  }
}
