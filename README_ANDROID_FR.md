# GAME CENTER — obtenir l’APK Android sans installer Flutter

Oui : **tout le nécessaire est dans le ZIP**, y compris le workflow GitHub Actions.

Le dossier `android/` n’est pas inclus volontairement : GitHub le génère automatiquement pendant la compilation.

## Étapes (compte GitHub gratuit)

1. Va sur https://github.com et connecte-toi (ou crée un compte).
2. **New repository** → nom ex. `game-center` → **Create repository** (sans README si tu uploades le ZIP).
3. Sur la page du dépôt vide, **uploading an existing file** (ou utilise GitHub Desktop).
4. Dézippe `GAME_CENTER_FINAL.zip` sur ton ordinateur.
5. Envoie **tout le contenu** du dossier `the_game_flutter` (pas le dossier parent) :
   - `lib/`
   - `assets/`
   - `pubspec.yaml`
   - `README.md`
   - **`.github/workflows/android-apk.yml`** (dossier caché : important)
6. Commit / upload.
7. Onglet **Actions** du dépôt.
8. Workflow **Build Android APK** → **Run workflow** (ou attends le push automatique sur `main`/`master`).
9. Quand le job est vert, ouvre l’exécution → section **Artifacts** → télécharge **the-game-android-apk**.
10. Extrais le ZIP : tu obtiens **`app-release.apk`**.
11. Transfère l’APK sur ton téléphone Android → ouvre-le → autorise l’installation si demandé.

## Contenu du projet

| Élément | Présent |
|--------|---------|
| Code des 71 jeux (`lib/`) | Oui |
| `pubspec.yaml` | Oui |
| Assets | Oui |
| Workflow GitHub Actions APK | Oui (`.github/workflows/android-apk.yml`) |
| Dossier `android/` natif | Non (créé par le workflow) |

## En cas d’échec du workflow

- Vérifie que `.github/workflows/android-apk.yml` est bien à la racine du dépôt.
- La branche doit s’appeler `main` ou `master`, ou lance **Run workflow** manuellement.
- Regarde l’onglet Actions → logs de l’étape en erreur.

## Compilation locale (si un jour tu installes Flutter)

```bash
cd the_game_flutter
flutter create --platforms=android --org com.gamecenter .
flutter pub get
flutter build apk --release
```

APK : `build/app/outputs/flutter-apk/app-release.apk`
