import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NumberGuessScreen extends StatefulWidget {
  const NumberGuessScreen({super.key});
  @override
  State<NumberGuessScreen> createState() => _NumberGuessScreenState();
}

class _NumberGuessScreenState extends State<NumberGuessScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _controller = TextEditingController();
  late int _secret;
  int _tries = 0;
  String _hint = 'Devine un nombre entre 1 et 100';
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    _secret = 1 + _random.nextInt(100);
    _tries = 0;
    _hint = 'Devine un nombre entre 1 et 100';
    _won = false;
    _controller.clear();
    setState(() {});
  }

  void _guess() {
    final n = int.tryParse(_controller.text.trim());
    if (n == null || n < 1 || n > 100) {
      setState(() => _hint = 'Entre un nombre de 1 à 100');
      return;
    }
    _tries++;
    if (n == _secret) {
      setState(() {
        _won = true;
        _hint = 'Bravo ! Trouvé en $_tries essais';
      });
    } else if (n < _secret) {
      setState(() => _hint = 'Plus grand ! (essai $_tries)');
    } else {
      setState(() => _hint = 'Plus petit ! (essai $_tries)');
    }
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('DEVINE LE NOMBRE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1A2030), Color(0xFF121820)]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _gold.withOpacity(0.3)),
                  boxShadow: [BoxShadow(color: _gold.withOpacity(0.1), blurRadius: 20)],
                ),
                child: Column(
                  children: [
                    Icon(Icons.psychology, color: _gold, size: 48),
                    const SizedBox(height: 16),
                    Text(_hint, textAlign: TextAlign.center, style: TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Essais : $_tries', style: const TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (!_won) ...[
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: '?',
                    hintStyle: const TextStyle(color: Colors.white24, fontSize: 24),
                    filled: true,
                    fillColor: const Color(0xFF171D2A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                  onSubmitted: (_) => _guess(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _guess,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 52)),
                  child: const Text('DEVINER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ] else
                FilledButton(
                  onPressed: _new,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 52)),
                  child: const Text('RECOMMENCER', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
