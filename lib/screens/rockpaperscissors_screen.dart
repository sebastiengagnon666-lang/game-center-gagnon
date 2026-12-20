import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RockPaperScissorsScreen extends StatefulWidget {
  const RockPaperScissorsScreen({super.key});
  @override
  State<RockPaperScissorsScreen> createState() => _RockPaperScissorsScreenState();
}

class _RockPaperScissorsScreenState extends State<RockPaperScissorsScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _options = ['✊', '✋', '✌️'];
  final _names = ['Pierre', 'Feuille', 'Ciseaux'];
  int? _player;
  int? _ai;
  int _pScore = 0, _aScore = 0;
  String _result = 'Fais ton choix';

  void _play(int choice) {
    final ai = _random.nextInt(3);
    String res;
    if (choice == ai) res = 'Égalité';
    else if ((choice == 0 && ai == 2) || (choice == 1 && ai == 0) || (choice == 2 && ai == 1)) {
      res = 'Tu gagnes !';
      _pScore++;
    } else {
      res = 'L’IA gagne';
      _aScore++;
    }
    setState(() {
      _player = choice;
      _ai = ai;
      _result = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('PIERRE FEUILLE CISEAUX', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF10131D),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _scoreBox('Toi', _pScore),
                _scoreBox('IA', _aScore),
              ],
            ),
            const SizedBox(height: 30),
            Text(_result, style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            if (_player != null && _ai != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _choiceDisplay(_options[_player!], 'Toi'),
                  Text('VS', style: TextStyle(color: Colors.white38, fontSize: 20)),
                  _choiceDisplay(_options[_ai!], 'IA'),
                ],
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        onTap: () => _play(i),
                        child: Container(
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1E2A3A), Color(0xFF121820)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _gold.withOpacity(0.4)),
                            boxShadow: [BoxShadow(color: _gold.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_options[i], style: const TextStyle(fontSize: 32)),
                              const SizedBox(height: 4),
                              Text(_names[i], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreBox(String label, int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151B28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          Text('$score', style: TextStyle(color: _gold, fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _choiceDisplay(String emoji, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 56)),
        Text(label, style: const TextStyle(color: Colors.white54)),
      ],
    );
  }
}
