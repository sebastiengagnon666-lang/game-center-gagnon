import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Memory / Concentration — paires d’icônes, version simple et claire.

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});
  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  static const _gold = Color(0xFFFFD783);
  final _icons = ['🍎','🚗','🐶','🌟','🎵','⚽','🌈','🐱','🍕','🚀','🎩','🔑'];
  late List<String> _cards;
  late List<bool> _flipped;
  late List<bool> _matched;
  int? _first;
  int _moves = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    final pairs = List<String>.from(_icons)..addAll(_icons);
    pairs.shuffle(Random());
    _cards = pairs;
    _flipped = List.filled(24, false);
    _matched = List.filled(24, false);
    _first = null;
    _moves = 0;
    _busy = false;
    setState(() {});
  }

  void _tap(int i) {
    if (_busy || _flipped[i] || _matched[i]) return;
    setState(() => _flipped[i] = true);
    if (_first == null) {
      _first = i;
    } else {
      _moves++;
      _busy = true;
      if (_cards[_first!] == _cards[i]) {
        _matched[_first!] = true;
        _matched[i] = true;
        _first = null;
        _busy = false;
        setState(() {});
      } else {
        final a = _first!, b = i;
        _first = null;
        Future.delayed(const Duration(milliseconds: 700), () {
          setState(() {
            _flipped[a] = false;
            _flipped[b] = false;
            _busy = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _matched.every((m) => m);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('MEMORY', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(done ? 'Bravo ! Terminé en $_moves coups' : 'Coups : $_moves',
                  style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: 24,
                itemBuilder: (_, i) {
                  final show = _flipped[i] || _matched[i];
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: show
                            ? const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A28)])
                            : const LinearGradient(colors: [Color(0xFF3A2A10), Color(0xFF1A1508)]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: show ? _gold.withOpacity(0.5) : Colors.white12),
                        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 6, offset: const Offset(1, 2))],
                      ),
                      child: Center(
                        child: Text(show ? _cards[i] : '?', style: TextStyle(fontSize: show ? 28 : 22, color: show ? null : _gold)),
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
