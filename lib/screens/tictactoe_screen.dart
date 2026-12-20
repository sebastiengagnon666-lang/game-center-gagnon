import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});
  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  List<String> board = List.filled(9, '');
  bool playerTurn = true;
  String status = 'À toi (X)';
  bool over = false;

  void _new() {
    board = List.filled(9, '');
    playerTurn = true;
    over = false;
    status = 'À toi (X)';
    setState(() {});
  }

  void _tap(int i) {
    if (over || board[i].isNotEmpty || !playerTurn) return;
    setState(() {
      board[i] = 'X';
      if (_win('X')) { over = true; status = 'Tu gagnes !'; return; }
      if (board.every((c) => c.isNotEmpty)) { over = true; status = 'Match nul'; return; }
      playerTurn = false;
      status = 'Tour de l’IA…';
    });
    Future.delayed(const Duration(milliseconds: 500), _ai);
  }

  void _ai() {
    if (over) return;
    // Gagner si possible
    for (var i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'O';
        if (_win('O')) { setState(() { over = true; status = 'L’IA gagne'; }); return; }
        board[i] = '';
      }
    }
    // Bloquer le joueur
    for (var i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'X';
        if (_win('X')) { board[i] = 'O'; setState(() { playerTurn = true; status = 'À toi (X)'; }); return; }
        board[i] = '';
      }
    }
    // Centre / coin / random
    final prefs = [4, 0, 2, 6, 8, 1, 3, 5, 7];
    for (final i in prefs) {
      if (board[i].isEmpty) {
        board[i] = 'O';
        break;
      }
    }
    setState(() {
      if (_win('O')) { over = true; status = 'L’IA gagne'; }
      else if (board.every((c) => c.isNotEmpty)) { over = true; status = 'Match nul'; }
      else { playerTurn = true; status = 'À toi (X)'; }
    });
  }

  bool _win(String p) {
    const lines = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];
    return lines.any((l) => board[l[0]] == p && board[l[1]] == p && board[l[2]] == p);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('MORPION', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(status, style: TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            SizedBox(
              width: 300,
              height: 300,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: 9,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _tap(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF151B28),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Center(
                      child: Text(board[i], style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: board[i] == 'X' ? _gold : const Color(0xFF64B5F6),
                      )),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            if (over)
              Padding(
                padding: const EdgeInsets.all(20),
                child: FilledButton(
                  onPressed: _new,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                  child: const Text('RECOMMENCER', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
