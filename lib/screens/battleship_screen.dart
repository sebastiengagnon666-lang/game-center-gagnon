import 'dart:math';
import 'package:flutter/material.dart';

class BattleshipScreen extends StatefulWidget {
  const BattleshipScreen({super.key});
  @override
  State<BattleshipScreen> createState() => _BattleshipScreenState();
}

class _BattleshipScreenState extends State<BattleshipScreen> {
  static const int _size = 10;
  static const Color _gold = Color(0xFFFFD783);
  final Random _random = Random();
  late List<List<int>> _ships1;
  late List<List<int>> _ships2;
  late List<List<bool>> _shots1;
  late List<List<bool>> _shots2;
  late List<List<bool>> _hits1;
  late List<List<bool>> _hits2;
  int _player = 1;
  bool _awaitingReady = false;
  bool _finished = false;
  String _message = 'Joueur 1, à toi de commencer.';
  int _lastRow = -1;
  int _lastCol = -1;
  bool _lastHit = false;

  @override
  void initState() { super.initState(); _newGame(); }

  List<List<int>> _emptyShips() => List.generate(_size, (_) => List.filled(_size, 0));
  List<List<bool>> _emptyShots() => List.generate(_size, (_) => List.filled(_size, false));

  void _newGame() {
    _ships1 = _placeFleet(); _ships2 = _placeFleet();
    _shots1 = _emptyShots(); _shots2 = _emptyShots();
    _hits1 = _emptyShots(); _hits2 = _emptyShots();
    _player = 1; _awaitingReady = false; _finished = false;
    _message = 'Joueur 1, à toi de commencer.'; _lastRow = -1; _lastCol = -1; _lastHit = false;
  }

  List<List<int>> _placeFleet() {
    final board = _emptyShips();
    const lengths = [5,4,3,3,2];
    for (var id=0; id<lengths.length; id++) {
      final length = lengths[id];
      var placed = false;
      while (!placed) {
        final horizontal = _random.nextBool();
        final row = _random.nextInt(horizontal ? _size : _size-length+1);
        final col = _random.nextInt(horizontal ? _size-length+1 : _size);
        var clear = true;
        for (var i=0;i<length;i++) {
          if (board[row+(horizontal?0:i)][col+(horizontal?i:0)] != 0) { clear=false; break; }
        }
        if (clear) {
          for (var i=0;i<length;i++) { board[row+(horizontal?0:i)][col+(horizontal?i:0)] = id+1; }
          placed = true;
        }
      }
    }
    return board;
  }

  void _fire(int row, int col) {
    if (_finished || _awaitingReady) return;
    final shots = _player == 1 ? _shots2 : _shots1;
    final ownHits = _player == 1 ? _hits2 : _hits1;
    final enemyShips = _player == 1 ? _ships2 : _ships1;
    if (shots[row][col]) return;
    setState(() {
      shots[row][col] = true;
      final hit = enemyShips[row][col] != 0;
      ownHits[row][col] = hit;
      _lastRow=row; _lastCol=col; _lastHit=hit;
      if (_allSunk(enemyShips, ownHits)) {
        _finished = true;
        _message = 'Victoire du joueur $_player ! Toute la flotte adverse est coulée.';
      } else {
        _message = hit ? 'Touché !' : 'À l’eau !';
        _player = 3 - _player;
        _awaitingReady = true;
      }
    });
  }

  bool _allSunk(List<List<int>> ships, List<List<bool>> hits) {
    for (var r=0;r<_size;r++) { for (var c=0;c<_size;c++) { if (ships[r][c] != 0 && !hits[r][c]) return false; } }
    return true;
  }

  void _ready() => setState(() { _awaitingReady=false; _message='Joueur $_player, choisis une case sur la grille ennemie.'; });

  @override
  Widget build(BuildContext context) {
    final shots = _player == 1 ? _shots2 : _shots1;
    final hits = _player == 1 ? _hits2 : _hits1;
    return Scaffold(
      backgroundColor: const Color(0xFF081522),
      appBar: AppBar(title: const Text('BATTLESHIP',style: TextStyle(fontWeight:FontWeight.w900,letterSpacing:2)),backgroundColor:const Color(0xFF10283D)),
      body: SafeArea(child: _awaitingReady ? _handoff() : Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,14,14,8),child:Column(children:[
          Text('TOUR DU JOUEUR $_player',style:const TextStyle(color:_gold,fontWeight:FontWeight.w900,letterSpacing:1.5)),
          const SizedBox(height:5),Text(_message,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70)),
          const SizedBox(height:7),Text('Flotte coulée : ${_sunkCount(shots,hits)} / 5',style:const TextStyle(color:Colors.white54,fontSize:12)),
        ])),
        Expanded(child:Center(child:AspectRatio(aspectRatio:1,child:Padding(padding:const EdgeInsets.all(10),child:GridView.builder(
          physics:const NeverScrollableScrollPhysics(),itemCount:100,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:10,mainAxisSpacing:3,crossAxisSpacing:3),
          itemBuilder:(context,index){final r=index~/10,c=index%10;final fired=shots[r][c];final hit=hits[r][c];return InkWell(onTap:()=>_fire(r,c),borderRadius:BorderRadius.circular(4),child:Container(decoration:BoxDecoration(color:!fired?const Color(0xFF1B4965):hit?const Color(0xFFCE514B):const Color(0xFF526777),borderRadius:BorderRadius.circular(4),border:Border.all(color:Colors.white24)),child:Center(child:Text(!fired?'':hit?'✕':'•',style:TextStyle(color:hit?Colors.white:Colors.white70,fontSize:hit?19:16,fontWeight:FontWeight.w900)))));},
        ))))),
        const Padding(padding:EdgeInsets.only(bottom:8),child:Text('Bleu = inconnu   •   Rouge = touché   •   Gris = manqué',style:TextStyle(color:Colors.white54,fontSize:11))),
        Padding(padding:const EdgeInsets.fromLTRB(16,0,16,14),child:Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>setState(_newGame),icon:const Icon(Icons.refresh),label:const Text('NOUVELLE PARTIE'),style:OutlinedButton.styleFrom(foregroundColor:_gold,side:const BorderSide(color:_gold),padding:const EdgeInsets.symmetric(vertical:13)))),])),
      ])),
    );
  }

  int _sunkCount(List<List<bool>> shots,List<List<bool>> hits) {
    final ownShips = _player == 1 ? _ships2 : _ships1;
    var count=0;
    for(var id=1;id<=5;id++){
      var found=false, sunk=true;
      for(var r=0;r<_size;r++){for(var c=0;c<_size;c++){if(ownShips[r][c]==id){found=true;if(!hits[r][c])sunk=false;}}}
      if(found&&sunk)count++;
    }
    return count;
  }

  Widget _handoff() => Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    const Icon(Icons.swap_horiz_rounded,color:_gold,size:64),
    const SizedBox(height:20),Text('PASSE LE TÉLÉPHONE',style:const TextStyle(color:_gold,fontWeight:FontWeight.w900,fontSize:22,letterSpacing:1.2),textAlign:TextAlign.center),
    const SizedBox(height:12),Text('Le joueur $_player doit prendre le téléphone. La grille de tir sera affichée seulement lorsqu’il sera prêt.',style:const TextStyle(color:Colors.white70,fontSize:15,height:1.5),textAlign:TextAlign.center),
    const SizedBox(height:24),FilledButton(onPressed:_ready,style:FilledButton.styleFrom(backgroundColor:_gold,foregroundColor:Colors.black,padding:const EdgeInsets.symmetric(horizontal:30,vertical:15)),child:Text('JE SUIS LE JOUEUR $_player')),
  ])));
}
