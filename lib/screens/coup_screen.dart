import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Coup — version simplifiée 1v1. Influences: Duchesse, Assassin, Capitaine, Ambassadeur, Contesse.
class CoupScreen extends StatefulWidget {
  const CoupScreen({super.key});
  @override
  State<CoupScreen> createState() => _CoupScreenState();
}

class _CoupScreenState extends State<CoupScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _roles = ['Duchesse', 'Assassin', 'Capitaine', 'Ambassadeur', 'Contesse'];
  late List<String> _playerCards, _aiCards;
  int _playerCoins = 2, _aiCoins = 2;
  String _status = 'À toi de jouer';
  bool _over = false;

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    final deck = List<String>.from(_roles)..addAll(_roles)..addAll(_roles);
    deck.shuffle(_random);
    _playerCards = [deck.removeLast(), deck.removeLast()];
    _aiCards = [deck.removeLast(), deck.removeLast()];
    _playerCoins = 2; _aiCoins = 2;
    _over = false; _status = 'À toi — Revenu / Duchesse / Assassin / Capitaine';
    setState(() {});
  }

  void _income() {
    if (_over) return;
    setState(() { _playerCoins++; _status = 'Revenu +1'; });
    _aiTurn();
  }

  void _duke() {
    if (_over) return;
    setState(() { _playerCoins += 3; _status = 'Duchesse +3'; });
    _aiTurn();
  }

  void _assassinate() {
    if (_over || _playerCoins < 3 || _aiCards.isEmpty) return;
    setState(() {
      _playerCoins -= 3;
      if (_aiCards.isNotEmpty) _aiCards.removeLast();
      _status = 'Assassinat !';
      if (_aiCards.isEmpty) { _over = true; _status = 'Tu gagnes !'; }
    });
    if (!_over) _aiTurn();
  }

  void _steal() {
    if (_over || _aiCoins < 1) return;
    setState(() {
      final s = _aiCoins >= 2 ? 2 : 1;
      _aiCoins -= s; _playerCoins += s;
      _status = 'Vol +$s';
    });
    _aiTurn();
  }

  void _aiTurn() {
    if (_over) return;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted || _over) return;
      setState(() {
        if (_aiCoins >= 3 && _playerCards.isNotEmpty && _random.nextBool()) {
          _aiCoins -= 3;
          _playerCards.removeLast();
          _status = 'L’IA t’assassine !';
          if (_playerCards.isEmpty) { _over = true; _status = 'L’IA gagne'; }
        } else if (_playerCoins > 0 && _random.nextBool()) {
          final s = _playerCoins >= 2 ? 2 : 1;
          _playerCoins -= s; _aiCoins += s;
          _status = 'L’IA vole $s';
        } else if (_random.nextBool()) {
          _aiCoins += 3; _status = 'L’IA joue Duchesse';
        } else {
          _aiCoins++; _status = 'L’IA prend un revenu';
        }
        if (!_over) _status += ' — À toi';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('COUP', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Text(_status, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _box('Toi', _playerCoins, _playerCards.length),
          _box('IA', _aiCoins, _aiCards.length),
        ]),
        const SizedBox(height: 16),
        Text('Tes influences : ${_playerCards.join(", ")}', style: TextStyle(color: _gold)),
        const Spacer(),
        if (!_over) ...[
          _btn('Revenu (+1)', _income),
          _btn('Duchesse (+3)', _duke),
          _btn('Assassin (3 pièces)', _assassinate),
          _btn('Capitaine (vol)', _steal),
        ] else
          FilledButton(onPressed: _new, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)), child: const Text('RECOMMENCER')),
      ]))),
    );
  }

  Widget _box(String l, int c, int cards) => Container(
    padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF151B28), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)),
    child: Column(children: [Text(l, style: const TextStyle(color: Colors.white54)), Text('$c 🪙', style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)), Text('$cards carte(s)', style: const TextStyle(color: Colors.white38, fontSize: 12))]));

  Widget _btn(String t, VoidCallback f) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: OutlinedButton(onPressed: f, style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold.withOpacity(0.5)), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(t))));
}
