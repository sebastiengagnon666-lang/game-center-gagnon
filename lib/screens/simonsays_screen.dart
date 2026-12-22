import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Simon Says — mémorise et reproduis la séquence de couleurs.

class SimonSaysScreen extends StatefulWidget {
  const SimonSaysScreen({super.key});
  @override
  State<SimonSaysScreen> createState() => _SimonSaysScreenState();
}

class _SimonSaysScreenState extends State<SimonSaysScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _colors = [
    const Color(0xFFE53935),
    const Color(0xFF1E88E5),
    const Color(0xFF43A047),
    const Color(0xFFFDD835),
  ];
  List<int> _sequence = [];
  int _playerStep = 0;
  int _score = 0;
  bool _playing = false;
  bool _inputEnabled = false;
  int? _lit;
  String _status = 'Appuie sur START';

  void _start() {
    _sequence = [];
    _score = 0;
    _playerStep = 0;
    _playing = true;
    _nextRound();
  }

  void _nextRound() {
    _sequence.add(_random.nextInt(4));
    _playerStep = 0;
    _inputEnabled = false;
    setState(() => _status = 'Observe…');
    _playSequence();
  }

  Future<void> _playSequence() async {
    await Future.delayed(const Duration(milliseconds: 400));
    for (final idx in _sequence) {
      setState(() => _lit = idx);
      await Future.delayed(const Duration(milliseconds: 450));
      setState(() => _lit = null);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    setState(() {
      _inputEnabled = true;
      _status = 'À toi !';
    });
  }

  void _press(int idx) {
    if (!_inputEnabled || !_playing) return;
    setState(() => _lit = idx);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _lit = null);
    });
    if (idx == _sequence[_playerStep]) {
      _playerStep++;
      if (_playerStep >= _sequence.length) {
        _score++;
        setState(() => _status = 'Bien ! Score $_score');
        _inputEnabled = false;
        Future.delayed(const Duration(milliseconds: 600), _nextRound);
      }
    } else {
      setState(() {
        _playing = false;
        _inputEnabled = false;
        _status = 'Raté ! Score final : $_score';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SIMON', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(_status, style: TextStyle(color: _gold, fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Score : $_score', style: const TextStyle(color: Colors.white54)),
            const Spacer(),
            SizedBox(
              width: 280,
              height: 280,
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(4, (i) {
                  final lit = _lit == i;
                  return GestureDetector(
                    onTap: () => _press(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      decoration: BoxDecoration(
                        color: lit ? _colors[i] : _colors[i].withOpacity(0.35),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: lit
                            ? [BoxShadow(color: _colors[i].withOpacity(0.7), blurRadius: 20, spreadRadius: 2)]
                            : [],
                        border: Border.all(color: Colors.white24, width: 2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                onPressed: _playing ? null : _start,
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text(_playing ? 'En cours…' : 'START', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
