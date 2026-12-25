# Ou mettre les fichiers sur GitHub

Repo: https://github.com/sebastiengagnon666-lang/game-center-gagnon
(ou game-center selon ton repo actuel)

## Methode simple (recommandee)

1. Sur GitHub, ouvre ton repo.
2. Clique **Add file** → **Upload files**.
3. Glisse **tout le contenu** de ce ZIP (pas le dossier zip lui-meme).
4. Ecrase les fichiers existants si GitHub le propose.
5. Commit message: `Game Center max visuel photo table`
6. Commit.

Structure attendue a la racine du repo:
```
pubspec.yaml
README_FINAL_FR.md
lib/
  main.dart
  screens/
  widgets/
  data/
  models/
  services/
assets/
  images/
    table_wood.jpg
    card_back.jpg
  audio/
.github/
  workflows/
    android-apk.yml
```

## Fichiers critiques a ne pas oublier

| Fichier | Emplacement exact |
|---------|-------------------|
| `table_wood.jpg` | `assets/images/table_wood.jpg` |
| `card_back.jpg` | `assets/images/card_back.jpg` |
| `game_table.dart` | `lib/widgets/game_table.dart` |
| `premium_card_face.dart` | `lib/widgets/premium_card_face.dart` |
| `player_setup.dart` | `lib/widgets/player_setup.dart` |
| `rules_fr.dart` | `lib/data/rules_fr.dart` |
| `main.dart` | `lib/main.dart` |
| `hub_screen.dart` | `lib/screens/hub_screen.dart` |
| `android-apk.yml` | `.github/workflows/android-apk.yml` |

## Build APK

1. Onglet **Actions**
2. Workflow **Build Android APK**
3. **Run workflow** → Run
4. Attendre 3-8 min
5. Artifacts → **the-game-android-apk**

Si echec: telecharger **build-logs** et me l envoyer.
