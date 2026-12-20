import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SushiGoScreen extends StatefulWidget {
  const SushiGoScreen({super.key});
  @override
  State<SushiGoScreen> createState() => _SushiGoScreenState();
}

class _SushiGoScreenState extends State<SushiGoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _names = ['Nigiri', 'Maki', 'Sashimi', 'Tempura', 'Dumpling', 'Pudding'];
  final _colors = [
    Color(0xFFFF8A65),
    Color(0xFFE53935),
    Color(0xFF42A5F5),
    Color(0xFFFFCA28),
    Color(0xFF8D6E63),
    Color(0xFFAB47BC),
  ];
  late List<int> hand;
  late List<int> played;
  int score = 0;
  int round = 1;
  String status = 'Choisis une carte à garder';

  @override
  void initState() {
    super.initState();
    _deal();
  }

  void _deal() {
    hand = List.generate(8, (_) => _random.nextInt(6));
    played = [];
    status = 'Manche $round — choisis 1 carte';
    setState(() {});
  }

  void _pick(int i) {
    setState(() {
      played.add(hand.removeAt(i));
      if (hand.isEmpty || played.length >= 8) {
        score += _scorePlayed();
        if (round >= 3) {
          status = 'Fin ! Score total: $score';
        } else {
          round++;
          _deal();
          status = 'Manche $round — Score: $score';
        }
      } else {
        hand = List.generate(hand.length, (_) => _random.nextInt(6));
        status = 'Carte prise — continue';
      }
    });
  }

  int _scorePlayed() {
    var s = 0;
    final counts = List.filled(6, 0);
    for (final c in played) {
      counts[c]++;
    }
    s += counts[0] * 3;
    s += (counts[1] ~/ 3) * 6;
    s += (counts[2] ~/ 3) * 10;
    s += (counts[3] ~/ 2) * 5;
    final dump = counts[4].clamp(0, 5);
    s += [0, 1, 3, 6, 10, 15][dump];
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SUSHI GO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _gold),
            onPressed: () {
              score = 0;
              round = 1;
              _deal();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('$status — $score pts', style: const TextStyle(color: Colors.white70)),
            ),
            if (played.isNotEmpty)
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final c in played)
                      Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: _colors[c],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            _names[c][0],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.75,
                ),
                itemCount: hand.length,
                itemBuilder: (_, i) {
                  final c = hand[i];
                  return GestureDetector(
                    onTap: () => _pick(i),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_colors[c], Color.lerp(_colors[c], Colors.black, 0.4)!],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Center(
                        child: Text(
                          _names[c],
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
