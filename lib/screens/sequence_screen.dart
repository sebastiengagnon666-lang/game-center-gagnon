import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SequenceScreen extends StatefulWidget {
  const SequenceScreen({super.key});
  @override
  State<SequenceScreen> createState() => _SequenceScreenState();
}

class _SequenceScreenState extends State<SequenceScreen> {
  static const _gold = Color(0xFFFFD783);
  late List<List<int>> board;
  int turn = 1;
  String status = 'Joueur 1';

  @override
  void initState() {
    super.initState();
    board = List.generate(8, (_) => List.filled(8, 0));
  }

  void _new() {
    setState(() {
      board = List.generate(8, (_) => List.filled(8, 0));
      turn = 1;
      status = 'Joueur 1';
    });
  }

  void _play(int r, int c) {
    if (board[r][c] != 0) return;
    setState(() {
      board[r][c] = turn;
      turn = 3 - turn;
      status = 'Joueur $turn';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SEQUENCE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(status, style: const TextStyle(color: Colors.white70)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: 64,
                  itemBuilder: (context, i) {
                    final r = i ~/ 8;
                    final c = i % 8;
                    Color col = const Color(0xFF1A2030);
                    if (board[r][c] == 1) col = const Color(0xFFE53935);
                    if (board[r][c] == 2) col = const Color(0xFF1E88E5);
                    return GestureDetector(
                      onTap: () => _play(r, c),
                      child: Container(
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white12),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
