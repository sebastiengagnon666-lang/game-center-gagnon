import 'package:flutter/material.dart';
import '../widgets/premium_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'mini_game_screen.dart';
import 'qwixx_screen.dart';
import 'battleship_screen.dart';
import 'scattegories_screen.dart';
import 'uno_screen.dart';
import 'set_screen.dart';
import 'quarto_screen.dart';
import 'love_letter_screen.dart';
import 'just_one_screen.dart';
import 'skipbo_screen.dart';
import 'dos_screen.dart';
import 'memory_screen.dart';
import 'simonsays_screen.dart';
import 'tictactoe_screen.dart';
import 'rockpaperscissors_screen.dart';
import 'numberguess_screen.dart';
import 'reaction_screen.dart';
import 'skyjo_screen.dart';
import 'sixquiprend_screen.dart';
import 'rami_screen.dart';
import 'coup_screen.dart';
import 'flip7_screen.dart';
import 'wizard_screen.dart';
import 'phase10_screen.dart';
import 'rushhour_screen.dart';
import 'kingdomino_screen.dart';
import 'codenames_screen.dart';
import 'azul_screen.dart';
import 'splendor_screen.dart';
import 'sushigo_screen.dart';
import 'pointsalad_screen.dart';
import 'encore_screen.dart';
import 'ubongo_screen.dart';
import 'blokus_screen.dart';
import 'sequence_screen.dart';
import 'tresfute_screen.dart';
import 'dekal_screen.dart';
import 'tacta_screen.dart';
import 'tapple_screen.dart';
import 'explodingkittens_screen.dart';
import 'clue_screen.dart';
import 'bandidos_screen.dart';
import 'hotel_screen.dart';
import 'labyrinthe_screen.dart';
import 'bombbusters_screen.dart';
import 'scout_screen.dart';
import 'seasalt_screen.dart';
import 'thecrew_screen.dart';
import 'mindbug_screen.dart';
import 'catan_screen.dart';
import 'aventuriers_screen.dart';
import 'carcassonne_screen.dart';
import 'wingspan_screen.dart';
import '7wonders_screen.dart';
import 'kingoftokyo_screen.dart';
import 'cascadia_screen.dart';
import 'harmonies_screen.dart';
import 'root_screen.dart';
import 'smallworld_screen.dart';
import 'railroad_screen.dart';
import 'monopoly_screen.dart';
import 'destins_screen.dart';
import 'risk_screen.dart';
import 'pandemic_screen.dart';
import 'dixit_screen.dart';
import 'wavelength_screen.dart';
import 'horrified_screen.dart';
import 'castlecombo_screen.dart';
import 'agentavenue_screen.dart';
import 'finspan_screen.dart';
import 'hotstreak_screen.dart';
import 'skyteam_screen.dart';
import 'heat_screen.dart';
import '7wondersduel_screen.dart';
import 'jokrummy_screen.dart';
import 'phase10flip_screen.dart';
import 'rummikub_screen.dart';

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final TextEditingController _search = TextEditingController();
  String _category = 'Tous';

  static const Color _gold = Color(0xFFFFD783);
  static const Color _muted = Color(0xFF9EACC3);

  static const List<_GameEntry> _games = [
    _GameEntry('THE GAME', 'Cartes • Coopération', Icons.style_rounded, [Color(0xFFB88735), Color(0xFF533C1D)], true, 'Ton jeu actuel : place tes cartes sur les quatre piles et vide ta main.'),
    _GameEntry('SKIP-BO', 'Cartes • Séquences', Icons.layers_rounded, [Color(0xFF35A6D8), Color(0xFF164D83)], true, 'Construis des suites numériques dans le bon ordre.'),
    _GameEntry('UNO', 'Cartes • Couleurs', Icons.palette_rounded, [Color(0xFFE94A50), Color(0xFF7B1D43)], true, 'Débarrasse-toi de tes cartes en associant couleurs et symboles.'),
    _GameEntry('WIZARD', 'Cartes • Prédictions', Icons.auto_awesome_rounded, [Color(0xFF7759C7), Color(0xFF30235E)], true, 'Prédit le nombre de plis que tu remporteras.'),
    _GameEntry('SKYJO', 'Cartes • Stratégie', Icons.grid_view_rounded, [Color(0xFF38A6A0), Color(0xFF155C67)], true, 'Réduis le total de points de tes cartes.'),
    _GameEntry('FLIP 7', 'Cartes • Prise de risque', Icons.flip_rounded, [Color(0xFFE7A33C), Color(0xFF87421C)], true, 'Continue de piger ou arrête-toi avant de doubler.'),
    _GameEntry('PHASE 10', 'Cartes • Combinaisons', Icons.view_carousel_rounded, [Color(0xFF4C91D5), Color(0xFF203B79)], true, 'Complète les dix phases dans l’ordre.'),
    _GameEntry('RUMMIKUB', 'Tuiles • Combinaisons', Icons.dashboard_rounded, [Color(0xFF4C9B73), Color(0xFF1C523F)], true, 'Forme des suites et des groupes avec tes tuiles.'),
    _GameEntry('6 QUI PREND !', 'Cartes • Tactique', Icons.format_list_numbered_rounded, [Color(0xFFD65B4B), Color(0xFF712D35)], true, 'Évite de ramasser les rangées qui rapportent des têtes de taureau.'),
    _GameEntry('EXPLODING KITTENS', 'Cartes • Surprises', Icons.pets_rounded, [Color(0xFFE28A43), Color(0xFF813C36)], true, 'Évite la carte explosive et utilise tes actions au bon moment.'),
    _GameEntry('SEQUENCE', 'Cartes • Plateau', Icons.linear_scale_rounded, [Color(0xFF397DBA), Color(0xFF1C385F)], true, 'Aligne tes jetons sur le plateau grâce aux cartes.'),
    _GameEntry('BLOKUS', 'Plateau • Placement', Icons.extension_rounded, [Color(0xFF8B6AC7), Color(0xFF40316E)], true, 'Place tes pièces et prends le plus de territoire possible.'),
    _GameEntry('RAMI', 'Cartes • Combinaisons', Icons.style, [Color(0xFF3C9D90), Color(0xFF20554E)], true, 'Forme des suites et des groupes pour vider ta main.'),
    _GameEntry('DOS', 'Cartes • Nombres', Icons.looks_two_rounded, [Color(0xFFD39B43), Color(0xFF76501D)], true, 'Associe les nombres et les couleurs pour te débarrasser de tes cartes.'),
    _GameEntry('PHASE 10 FLIP', 'Cartes • Recto verso', Icons.flip_camera_android_rounded, [Color(0xFF8A68C9), Color(0xFF44316E)], true, 'Une variante de Phase 10 avec des cartes recto verso.'),
    _GameEntry('AZUL', 'Tuiles • Réflexion', Icons.diamond_rounded, [Color(0xFF3C9DBD), Color(0xFF174A73)], true, 'Compose de beaux motifs de tuiles et marque des points.'),
    _GameEntry('SPLENDOR', 'Stratégie • Gemmes', Icons.diamond_outlined, [Color(0xFFB88B46), Color(0xFF5A3C22)], true, 'Collectionne des gemmes et développe ton commerce.'),
    _GameEntry('JOKRUMMY', 'Cartes • Rami', Icons.casino_rounded, [Color(0xFF4D9B82), Color(0xFF214D43)], true, 'Un jeu de rami avec jokers et combinaisons.'),
    _GameEntry('SCATTEGORIES', 'Mots • Catégories', Icons.abc_rounded, [Color(0xFFDA8B45), Color(0xFF794323)], true, 'Trouve des mots originaux qui commencent par la lettre tirée.'),
    _GameEntry('CLUE', 'Enquête • Déduction', Icons.search_rounded, [Color(0xFF8B6D9F), Color(0xFF45314F)], true, 'Résous le mystère en découvrant le coupable, l’arme et le lieu.'),
    _GameEntry('BATTLESHIP', 'Stratégie • Navale', Icons.directions_boat_rounded, [Color(0xFF3986B5), Color(0xFF183F65)], true, 'Localise et coule la flotte adverse.'),
    _GameEntry('MASTERMIND', 'Logique • Codes', Icons.psychology_rounded, [Color(0xFFB65C76), Color(0xFF5C2945)], true, 'Décode la combinaison secrète avec logique.'),
    _GameEntry('YAHTZEE', 'Dés • Combinaisons', Icons.casino_outlined, [Color(0xFF4A9B68), Color(0xFF225337)], true, 'Lance les dés et réalise les meilleures combinaisons.'),
    _GameEntry('CONNECT 4', 'Stratégie • Alignement', Icons.view_week_rounded, [Color(0xFFD65B4B), Color(0xFF74302D)], true, 'Aligne quatre jetons avant ton adversaire.'),
    _GameEntry('BANDIDOS', 'Cartes • Coopération', Icons.route_rounded, [Color(0xFF9A9A57), Color(0xFF4C512A)], true, 'Travaille ensemble pour bloquer les tunnels et empêcher l’évasion.'),

    _GameEntry('HOTEL', 'Plateau • Construction', Icons.grid_view_rounded, [Color(0xFF315A8C), Color(0xFF172B45)], true, 'Construis ton empire hôtelier, accueille les visiteurs et fais payer les séjours.'),
    _GameEntry('LABYRINTHE', 'Plateau • Parcours', Icons.grid_view_rounded, [Color(0xFF315F2F), Color(0xFF172E22)], true, 'Déplace les couloirs du labyrinthe pour trouver les trésors et rejoindre la sortie.'),
    _GameEntry('BOMB BUSTERS', 'Coopération • Déduction', Icons.auto_awesome_rounded, [Color(0xFF3163D2), Color(0xFF1730FF)], true, 'Collaborez pour désamorcer les bombes en résolvant les indices.'),
    _GameEntry('SCOUT', 'Cartes • Combinaisons', Icons.search_rounded, [Color(0xFF316875), Color(0xFF1733DC)], true, 'Joue tes cartes dans le bon ordre et améliore ta combinaison sans réorganiser ta main.'),
    _GameEntry('SEA SALT & PAPER', 'Cartes • Collection', Icons.diamond_rounded, [Color(0xFF316D18), Color(0xFF1736B9)], true, 'Collectionne des cartes et choisis le bon moment pour mettre fin à la manche.'),
    _GameEntry('THE CREW', 'Cartes • Coopération', Icons.groups_rounded, [Color(0xFF3171BB), Color(0xFF173996)], true, 'Accomplissez ensemble des missions de plis avec des objectifs précis.'),
    _GameEntry('COUP', 'Cartes • Bluff', Icons.auto_awesome_rounded, [Color(0xFF31765E), Color(0xFF173C73)], true, 'Bluffe, démasque tes adversaires et conserve tes influences.'),
    _GameEntry('LOVE LETTER', 'Cartes • Déduction', Icons.style_rounded, [Color(0xFF317B01), Color(0xFF173F50)], true, 'Fais parvenir ta lettre et protège ton secret jusqu\'à la fin de la manche.'),
    _GameEntry('SUSHI GO PARTY!', 'Cartes • Collection', Icons.restaurant_rounded, [Color(0xFF317FA4), Color(0xFF17422D)], true, 'Compose le meilleur repas en choisissant les cartes qui circulent autour de la table.'),
    _GameEntry('POINT SALAD', 'Cartes • Collection', Icons.grid_view_rounded, [Color(0xFF318447), Color(0xFF17450A)], true, 'Choisis des légumes et des objectifs pour créer les meilleures combinaisons.'),
    _GameEntry('MINDBUG', 'Cartes • Duel', Icons.pets_rounded, [Color(0xFF3188EA), Color(0xFF1747E7)], true, 'Invoque des créatures et utilise le contrôle mental pour remporter le duel.'),
    _GameEntry('CATAN', 'Plateau • Commerce', Icons.grid_view_rounded, [Color(0xFF318D8D), Color(0xFF174AC4)], true, 'Développe tes colonies, échange des ressources et construis des routes.'),
    _GameEntry('LES AVENTURIERS DU RAIL', 'Plateau • Réseau', Icons.route_rounded, [Color(0xFF319230), Color(0xFF174DA1)], true, 'Relie des villes avec tes wagons et complète tes billets de destination.'),
    _GameEntry('CARCASSONNE', 'Tuiles • Territoire', Icons.grid_view_rounded, [Color(0xFF3196D3), Color(0xFF17507E)], true, 'Pose des tuiles pour bâtir villes, routes, abbayes et champs.'),
    _GameEntry('WINGSPAN', 'Stratégie • Nature', Icons.pets_rounded, [Color(0xFF319B76), Color(0xFF17535B)], true, 'Attire des oiseaux dans tes habitats et déclenche leurs capacités.'),
    _GameEntry('7 WONDERS', 'Stratégie • Civilisation', Icons.diamond_rounded, [Color(0xFF31A019), Color(0xFF175638)], true, 'Développe ta civilisation grâce aux bâtiments, aux sciences et au commerce.'),
    _GameEntry('KING OF TOKYO', 'Dés • Combat', Icons.pets_rounded, [Color(0xFF31A4BC), Color(0xFF175915)], true, 'Lance les dés, gagne de l\'énergie et deviens le monstre dominant Tokyo.'),
    _GameEntry('CASCADIA', 'Tuiles • Nature', Icons.grid_view_rounded, [Color(0xFF31A95F), Color(0xFF175BF2)], true, 'Crée un paysage harmonieux et rassemble les animaux dans leurs habitats.'),
    _GameEntry('HARMONIES', 'Tuiles • Nature', Icons.grid_view_rounded, [Color(0xFF31AE02), Color(0xFF175ECF)], true, 'Construis des paysages en trois dimensions et accueille différentes espèces.'),
    _GameEntry('ROOT', 'Stratégie • Conquête', Icons.pets_rounded, [Color(0xFF31B2A5), Color(0xFF1761AC)], true, 'Dirige une faction animale avec ses propres objectifs et règles.'),
    _GameEntry('SMALL WORLD', 'Plateau • Conquête', Icons.grid_view_rounded, [Color(0xFF31B748), Color(0xFF176489)], true, 'Choisis des peuples fantastiques et conquiers un monde trop petit.'),
    _GameEntry('QWIXX', 'Dés • Rapidité', Icons.casino_rounded, [Color(0xFF31BBEB), Color(0xFF176766)], true, 'Coche les nombres dans tes rangées et marque un maximum de points.'),
    _GameEntry('KINGDOMINO', 'Tuiles • Royaume', Icons.grid_4x4_rounded, [Color(0xFF31C08E), Color(0xFF176A43)], true, 'Construis un royaume de dominos en reliant les terrains de même type.'),
    _GameEntry('TRÈS FUTÉ!', 'Dés • Réflexion', Icons.edit_rounded, [Color(0xFF31C531), Color(0xFF176D20)], true, 'Choisis les dés et remplis ta fiche pour déclencher des bonus en chaîne.'),
    _GameEntry('RAILROAD INK', 'Dés • Réseau', Icons.route_rounded, [Color(0xFF31C9D4), Color(0xFF176FFD)], true, 'Dessine des routes et des voies ferrées pour relier ton réseau.'),
    _GameEntry('SET', 'Cartes • Observation', Icons.grid_view_rounded, [Color(0xFF31CE77), Color(0xFF1772DA)], true, 'Repère rapidement les ensembles de trois cartes qui respectent les critères.'),
    _GameEntry('ENCORE PLUS FUTÉ!', 'Dés • Réflexion', Icons.auto_awesome_rounded, [Color(0xFF31D31A), Color(0xFF1775B7)], true, 'Optimise tes choix de dés et combine les zones de score.'),
    _GameEntry('UBONGO', 'Casse-tête • Rapidité', Icons.extension_rounded, [Color(0xFF31D7BD), Color(0xFF177894)], true, 'Place toutes tes pièces dans la forme demandée avant les autres.'),
    _GameEntry('RUSH HOUR', 'Casse-tête • Logique', Icons.route_rounded, [Color(0xFF31DC60), Color(0xFF177B71)], true, 'Déplace les véhicules pour libérer le passage à la voiture rouge.'),
    _GameEntry('QUARTO', 'Plateau • Logique', Icons.grid_view_rounded, [Color(0xFF31E103), Color(0xFF177E4E)], true, 'Aligne quatre pièces qui partagent une caractéristique, sans choisir ta propre pièce.'),
    _GameEntry('MONOPOLY', 'Plateau • Immobilier', Icons.account_balance_rounded, [Color(0xFF31E5A6), Color(0xFF17812B)], true, 'Achète des propriétés, construis des maisons et gère ton argent.'),
    _GameEntry('DESTINS', 'Plateau • Parcours', Icons.route_rounded, [Color(0xFF31EA49), Color(0xFF178408)], true, 'Parcours les étapes de la vie et fais des choix pour accumuler des réussites.'),
    _GameEntry('RISK', 'Plateau • Conquête', Icons.grid_view_rounded, [Color(0xFF31EEEC), Color(0xFF1786E5)], true, 'Déploie tes armées, planifie tes attaques et conquiers les territoires.'),
    _GameEntry('PANDEMIC', 'Plateau • Coopération', Icons.favorite_rounded, [Color(0xFF31F38F), Color(0xFF1789C2)], true, 'Travaillez ensemble pour contenir les épidémies et découvrir les remèdes.'),
    _GameEntry('DIXIT', 'Cartes • Imagination', Icons.lightbulb_rounded, [Color(0xFF31F832), Color(0xFF178C9F)], true, 'Associe une image à un indice créatif sans être trop évident.'),
    _GameEntry('CODENAMES', 'Mots • Équipe', Icons.people_alt_rounded, [Color(0xFF31FCD5), Color(0xFF178F7C)], true, 'Fais deviner les bons mots à ton équipe grâce à des indices.'),
    _GameEntry('JUST ONE', 'Mots • Coopération', Icons.edit_rounded, [Color(0xFF320178), Color(0xFF179259)], true, 'Donne un indice unique pour aider un joueur à deviner le bon mot.'),
    _GameEntry('WAVELENGTH', 'Équipe • Communication', Icons.waves_rounded, [Color(0xFF32061B), Color(0xFF179536)], true, "Place un curseur entre deux extrêmes à partir d'un indice subtil."),
    _GameEntry('HORRIFIED', 'Plateau • Coopération', Icons.nights_stay_rounded, [Color(0xFF320ABE), Color(0xFF179813)], true, 'Affrontez ensemble des monstres et protégez le village.'),
    _GameEntry('CASTLE COMBO', 'Cartes • Combinaisons', Icons.grid_view_rounded, [Color(0xFF320F61), Color(0xFF179AF0)], true, 'Recrute des personnages et compose un tableau qui rapporte des points.'),
    _GameEntry('AGENT AVENUE', 'Cartes • Bluff', Icons.search_rounded, [Color(0xFF321404), Color(0xFF179DCD)], true, "Tente de démasquer l'agent adverse tout en protégeant ton identité."),
    _GameEntry('FINSPAN', 'Stratégie • Nature', Icons.water_drop_rounded, [Color(0xFF3218A7), Color(0xFF17A0AA)], true, 'Développe ton écosystème marin et découvre les capacités des poissons.'),
    _GameEntry('HOT STREAK', 'Course • Prise de risque', Icons.emoji_events_rounded, [Color(0xFF321D4A), Color(0xFF17A387)], true, 'Mise sur les coureurs et tente de prévoir les rebondissements de la course.'),
    _GameEntry('SKY TEAM', 'Dés • Coopération', Icons.airplanemode_active_rounded, [Color(0xFF3221ED), Color(0xFF17A664)], true, 'Pilotez ensemble un avion et coordonnez vos dés pour atterrir en sécurité.'),
    _GameEntry('HEAT', 'Course • Automobile', Icons.directions_car_rounded, [Color(0xFF322690), Color(0xFF17A941)], true, 'Gère ta vitesse et ta chaleur pour négocier les virages et gagner la course.'),
    _GameEntry('7 WONDERS DUEL', 'Stratégie • Duel', Icons.diamond_rounded, [Color(0xFF322B33), Color(0xFF17AC1E)], true, 'Bâtis ta civilisation et surveille les trois chemins possibles vers la victoire.'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = _games.where((game) {
      final matchesQuery = game.name.toLowerCase().contains(query) || game.description.toLowerCase().contains(query);
      final matchesCategory = _category == 'Tous' ||
          (_category == 'Cartes' && game.category.contains('Cartes')) ||
          (_category == 'Société' && !game.category.contains('Cartes'));
      return matchesQuery && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF080E19),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF14243B), Color(0xFF080E19), Color(0xFF101629)]),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(width: 48, height: 48, decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(colors: [Color(0xFFFFD783), Color(0xFFB77B31)]),
                      boxShadow: [BoxShadow(color: _gold.withOpacity(.22), blurRadius: 22, spreadRadius: 1)],
                    ), child: const Icon(Icons.sports_esports_rounded, color: Color(0xFF172033), size: 28)),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('GAME CENTER', style: GoogleFonts.cinzel(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: 2.2, color: _gold)),
                      Text('TA COLLECTION DE JEUX', style: GoogleFonts.lato(fontSize: 10, letterSpacing: 2.4, color: _muted, fontWeight: FontWeight.w700)),
                    ])),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.07), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(.1))),
                      child: Text('${_games.length} JEUX', style: GoogleFonts.lato(color: _gold, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
                  ]),
                  const SizedBox(height: 22),
                  Container(width: double.infinity, padding: const EdgeInsets.all(19), decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF344D70), Color(0xFF192A45), Color(0xFF182033)]),
                    border: Border.all(color: _gold.withOpacity(.22)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 25, offset: const Offset(0, 12))],
                  ), child: Stack(children: [
                    Positioned(right: -4, top: -8, child: Icon(Icons.style_rounded, size: 112, color: Colors.white.withOpacity(.07))),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('TON ESPACE DE JEU', style: GoogleFonts.lato(color: _gold, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Text('Choisis ta prochaine\npartie.', style: GoogleFonts.cinzel(color: Colors.white, fontSize: 25, height: 1.15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 9),
                      Text('Une collection qui grandira avec tes envies.', style: GoogleFonts.lato(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 15),
                      Row(children: [const Icon(Icons.auto_awesome, size: 15, color: _gold), const SizedBox(width: 7), Text('NOUVEAUX JEUX À VENIR', style: GoogleFonts.lato(color: _gold, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.bold))]),
                    ]),
                  ])),
                  const SizedBox(height: 18),
                  TextField(controller: _search, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(hintText: 'Rechercher un jeu...', hintStyle: const TextStyle(color: Color(0xFF7F8CA3)),
                      prefixIcon: const Icon(Icons.search_rounded, color: _gold), filled: true, fillColor: Colors.white.withOpacity(.055),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(.08))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(.08))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _gold))),
                  ),
                  const SizedBox(height: 13),
                  Row(children: ['Tous', 'Cartes', 'Société'].map((label) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                    label: Text(label), selected: _category == label, onSelected: (_) => setState(() => _category = label),
                    selectedColor: _gold, backgroundColor: Colors.white.withOpacity(.06), labelStyle: TextStyle(color: _category == label ? const Color(0xFF182033) : _muted, fontWeight: FontWeight.bold),
                    side: BorderSide(color: _category == label ? _gold : Colors.white.withOpacity(.1)),
                  ))).toList()),
                  const SizedBox(height: 14),
                  Row(children: [Text('TOUS LES JEUX', style: GoogleFonts.cinzel(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)), const Spacer(), Text('${filtered.length} affichés', style: GoogleFonts.lato(color: _muted, fontSize: 11))]),
                  const SizedBox(height: 12),
                ]),
              )),
              SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 28), sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .91),
                delegate: SliverChildBuilderDelegate((context, index) => _GameTile(game: filtered[index], onTap: () => _openGame(filtered[index])), childCount: filtered.length),
              )),
              if (filtered.isEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(30), child: Text('Aucun jeu trouvé.', textAlign: TextAlign.center, style: GoogleFonts.lato(color: _muted)))),
              SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(bottom: 24), child: Center(child: Text('GAME CENTER  •  ÉDITION COLLECTION', style: GoogleFonts.lato(color: Colors.white30, fontSize: 9, letterSpacing: 2))))),
            ],
          ),
        ),
      ),
    );
  }

  void _openGame(_GameEntry game) {
    if (game.name == 'THE GAME') {
      Navigator.of(context).pushNamed('/the-game');
      return;
    }
    if (game.name == 'BATTLESHIP') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BattleshipScreen()));
      return;
    }
    if (game.name == 'SCATTEGORIES') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScattegoriesScreen()));
      return;
    }
    if (game.name == 'UNO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const UnoScreen()));
      return;
    }
    if (game.name == 'QWIXX') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QwixxScreen()));
      return;
    }
    if (game.name == 'CONNECT 4' || game.name == 'MASTERMIND' || game.name == 'YAHTZEE') {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MiniGameScreen(game: game.name),
      ));
      return;
    }
    if (game.name == 'SET') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SetScreen()));
      return;
    }
    if (game.name == 'QUARTO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuartoScreen()));
      return;
    }
    if (game.name == 'LOVE LETTER') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoveLetterScreen()));
      return;
    }
    if (game.name == 'JUST ONE') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const JustOneScreen()));
      return;
    }
    if (game.name == 'SKIP-BO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SkipBoScreen()));
      return;
    }
    if (game.name == 'DOS') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DosScreen()));
      return;
    }
    if (game.name == 'MEMORY' || game.name == 'MEMORY MATCH') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MemoryScreen()));
      return;
    }
    if (game.name == 'SIMON' || game.name == 'SIMON SAYS') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SimonSaysScreen()));
      return;
    }
    if (game.name == 'MORPION' || game.name == 'TIC TAC TOE' || game.name == 'TIC-TAC-TOE') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TicTacToeScreen()));
      return;
    }
    if (game.name == 'PIERRE FEUILLE CISEAUX' || game.name == 'ROCK PAPER SCISSORS') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RockPaperScissorsScreen()));
      return;
    }
    if (game.name == 'DEVINE LE NOMBRE' || game.name == 'NUMBER GUESS') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NumberGuessScreen()));
      return;
    }
    if (game.name == 'RÉACTION' || game.name == 'REACTION') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReactionScreen()));
      return;
    }
    if (game.name == 'SKYJO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SkyjoScreen()));
      return;
    }
    if (game.name == '6 QUI PREND !') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SixQuiPrendScreen()));
      return;
    }
    if (game.name == 'RAMI') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RamiScreen()));
      return;
    }
    if (game.name == 'COUP') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CoupScreen()));
      return;
    }
    if (game.name == 'FLIP 7') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Flip7Screen()));
      return;
    }
    if (game.name == 'WIZARD') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WizardScreen()));
      return;
    }
    if (game.name == 'PHASE 10') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Phase10Screen()));
      return;
    }
    if (game.name == 'RUSH HOUR') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RushHourScreen()));
      return;
    }
    if (game.name == 'KINGDOMINO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const KingdominoScreen()));
      return;
    }
    if (game.name == 'CODENAMES') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CodenamesScreen()));
      return;
    }
    if (game.name == 'AZUL') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AzulScreen()));
      return;
    }
    if (game.name == 'SPLENDOR') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SplendorScreen()));
      return;
    }
    if (game.name == 'SUSHI GO' || game.name == 'SUSHI GO!') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SushiGoScreen()));
      return;
    }
    if (game.name == 'POINT SALAD') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PointSaladScreen()));
      return;
    }
    if (game.name == 'ENCORE' || game.name == 'ENCORE !') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const EncoreScreen()));
      return;
    }
    if (game.name == 'UBONGO') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const UbongoScreen()));
      return;
    }
    if (game.name == 'BLOKUS') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BlokusScreen()));
      return;
    }
    if (game.name == 'SEQUENCE') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SequenceScreen()));
      return;
    }
    if (game.name.contains('FUTÉ') || game.name.contains('FUTE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TresFuteScreen()));
      return;
    }
        if (game.name == 'EXPLODING KITTENS' || game.name.contains('EXPLODING')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ExplodingKittensScreen()));
      return;
    }
    if (game.name == 'CLUE' || game.name.contains('CLUE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ClueScreen()));
      return;
    }
    if (game.name == 'BANDIDOS' || game.name.contains('BANDIDOS')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BandidosScreen()));
      return;
    }
    if (game.name == 'HOTEL' || game.name.contains('HOTEL')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HotelScreen()));
      return;
    }
    if (game.name == 'LABYRINTHE' || game.name.contains('LABYRINTHE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LabyrintheScreen()));
      return;
    }
    if (game.name == 'BOMB BUSTERS' || game.name.contains('BOMB')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BombBustersScreen()));
      return;
    }
    if (game.name == 'SCOUT' || game.name.contains('SCOUT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScoutScreen()));
      return;
    }
    if (game.name == 'SEA SALT & PAPER' || game.name.contains('SEA')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SeaSaltScreen()));
      return;
    }
    if (game.name == 'THE CREW' || game.name.contains('THE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TheCrewScreen()));
      return;
    }
    if (game.name == 'MINDBUG' || game.name.contains('MINDBUG')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MindbugScreen()));
      return;
    }
    if (game.name == 'CATAN' || game.name.contains('CATAN')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CatanScreen()));
      return;
    }
    if (game.name == 'AVENTURIERS DU RAIL' || game.name.contains('AVENTURIERS')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AventuriersScreen()));
      return;
    }
    if (game.name == 'CARCASSONNE' || game.name.contains('CARCASSONNE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CarcassonneScreen()));
      return;
    }
    if (game.name == 'WINGSPAN' || game.name.contains('WINGSPAN')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WingspanScreen()));
      return;
    }
    if (game.name == '7 WONDERS' || game.name.contains('7')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SevenWondersScreen()));
      return;
    }
    if (game.name == 'KING OF TOKYO' || game.name.contains('KING')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const KingOfTokyoScreen()));
      return;
    }
    if (game.name == 'CASCADIA' || game.name.contains('CASCADIA')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CascadiaScreen()));
      return;
    }
    if (game.name == 'HARMONIES' || game.name.contains('HARMONIES')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HarmoniesScreen()));
      return;
    }
    if (game.name == 'ROOT' || game.name.contains('ROOT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RootScreen()));
      return;
    }
    if (game.name == 'SMALL WORLD' || game.name.contains('SMALL')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SmallWorldScreen()));
      return;
    }
    if (game.name == 'RAILROAD INK' || game.name.contains('RAILROAD')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RailroadInkScreen()));
      return;
    }
    if (game.name == 'MONOPOLY' || game.name.contains('MONOPOLY')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MonopolyScreen()));
      return;
    }
    if (game.name == 'DESTINS' || game.name.contains('DESTINS')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DestinsScreen()));
      return;
    }
    if (game.name == 'RISK' || game.name.contains('RISK')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RiskScreen()));
      return;
    }
    if (game.name == 'PANDEMIC' || game.name.contains('PANDEMIC')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PandemicScreen()));
      return;
    }
    if (game.name == 'DIXIT' || game.name.contains('DIXIT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DixitScreen()));
      return;
    }
    if (game.name == 'WAVELENGTH' || game.name.contains('WAVELENGTH')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WavelengthScreen()));
      return;
    }
    if (game.name == 'HORRIFIED' || game.name.contains('HORRIFIED')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HorrifiedScreen()));
      return;
    }
    if (game.name == 'CASTLE COMBO' || game.name.contains('CASTLE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CastleComboScreen()));
      return;
    }
    if (game.name == 'AGENT AVENUE' || game.name.contains('AGENT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AgentAvenueScreen()));
      return;
    }
    if (game.name == 'FINSPAN' || game.name.contains('FINSPAN')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FinspanScreen()));
      return;
    }
    if (game.name == 'HOT STREAK' || game.name.contains('HOT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HotStreakScreen()));
      return;
    }
    if (game.name == 'SKY TEAM' || game.name.contains('SKY')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SkyTeamScreen()));
      return;
    }
    if (game.name == 'HEAT' || game.name.contains('HEAT')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HeatScreen()));
      return;
    }
    if (game.name == '7 WONDERS DUEL' || game.name.contains('7')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SevenWondersDuelScreen()));
      return;
    }
    if (game.name == 'JOKRUMMY' || game.name.contains('JOKRUMMY')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const JokrummyScreen()));
      return;
    }
    if (game.name == 'PHASE 10 FLIP' || game.name.contains('PHASE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Phase10FlipScreen()));
      return;
    }
    if (game.name == 'RUMMIKUB' || game.name.contains('RUMMIKUB')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RummikubScreen()));
      return;
    }
    
    if (game.name == 'TAPPLE' || game.name.contains('TAPPLE')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TappleScreen()));
      return;
    }
    if (game.name == 'TACTA' || game.name.contains('TACTA')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TactaScreen()));
      return;
    }
    if (game.name == 'DEKAL' || game.name.contains('DEKAL')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DekalScreen()));
      return;
    }
    if (game.name == 'AZUL') {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AzulScreen()));
      return;
    }

    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF15233A), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (context) => Padding(padding: const EdgeInsets.fromLTRB(24, 25, 24, 32), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(game.icon, color: _gold, size: 28), const SizedBox(width: 12), Expanded(child: Text(game.name, style: GoogleFonts.cinzel(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF9A7133).withOpacity(.2), borderRadius: BorderRadius.circular(20)), child: Text('À VENIR', style: GoogleFonts.lato(color: _gold, fontSize: 10, fontWeight: FontWeight.bold))) ]),
        const SizedBox(height: 16), Text(game.description, style: GoogleFonts.lato(color: Colors.white70, fontSize: 14, height: 1.5)),
        const SizedBox(height: 18), Text('Ce jeu est prévu dans la collection. Son interface, ses règles complètes et son mode de jeu seront ajoutés lors de son développement.', style: GoogleFonts.lato(color: _muted, fontSize: 12, height: 1.5)),
        const SizedBox(height: 20), SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.pop(context), style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold.withOpacity(.5)), padding: const EdgeInsets.symmetric(vertical: 14)), child: const Text('FERMER'))),
      ])));
  }
}

class _GameTile extends StatelessWidget {
  final _GameEntry game;
  final VoidCallback onTap;
  const _GameTile({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFD783);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                game.colors.first,
                Color.lerp(game.colors.last, const Color(0xFF0A0D14), 0.25)!,
              ],
            ),
            border: Border.all(
              color: game.available ? gold.withOpacity(0.7) : Colors.white.withOpacity(0.12),
              width: game.available ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: game.colors.first.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Shine overlay
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 70,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.18),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -18,
                top: -18,
                child: Icon(game.icon, size: 120, color: Colors.white.withOpacity(0.08)),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.2),
                                Colors.white.withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Icon(game.icon, color: Colors.white, size: 22),
                        ),
                        const Spacer(),
                        Icon(
                          game.available ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded,
                          color: game.available ? gold : Colors.white54,
                          size: 24,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      game.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cinzel(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                        letterSpacing: 0.4,
                        shadows: const [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 1))],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      game.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lato(color: Colors.white70, fontSize: 10),
                    ),
                    const SizedBox(height: 11),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: game.available
                            ? const LinearGradient(colors: [Color(0xFFFFD783), Color(0xFFE0B04C)])
                            : null,
                        color: game.available ? null : Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: game.available
                            ? [BoxShadow(color: gold.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 2))]
                            : null,
                      ),
                      child: Text(
                        game.available ? 'JOUER' : 'À VENIR',
                        style: GoogleFonts.lato(
                          color: game.available ? const Color(0xFF1A1205) : Colors.white60,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _GameEntry {
  final String name;
  final String category;
  final IconData icon;
  final List<Color> colors;
  final bool available;
  final String description;
  const _GameEntry(this.name, this.category, this.icon, this.colors, this.available, this.description);
}
