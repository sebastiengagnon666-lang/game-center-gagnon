# Si tu ne vois pas « Build Android APK » dans Actions

## Cause la plus fréquente
Le dossier **`.github`** est caché et n’a pas été envoyé sur GitHub.

Dans le dépôt, tu dois avoir **exactement** :

```
ton-depot/
  .github/
    workflows/
      android-apk.yml
  lib/
  assets/
  pubspec.yaml
  README.md
  ...
```

Pas :
- `the_game_flutter/.github/...` (un dossier de trop)
- absence de `.github`

## Méthode simple dans le navigateur GitHub

1. Ouvre ton dépôt sur github.com
2. Clique **Add file** → **Create new file**
3. Dans le nom du fichier, tape exactement :

```
.github/workflows/android-apk.yml
```

GitHub créera les dossiers tout seul.

4. Colle le contenu du workflow (voir ci-dessous ou le fichier du ZIP).
5. **Commit changes**
6. Va dans l’onglet **Actions**
7. Accepte éventuellement le message « I understand my workflows, go ahead and enable them »
8. Tu dois voir **Build Android APK**
9. Clique dessus → **Run workflow** → **Run workflow**

## Contenu du fichier android-apk.yml

```yaml
name: Build Android APK

on:
  workflow_dispatch:
  push:
    branches: [ main, master ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Generate Android project files
        run: flutter create --platforms=android --org com.gamecenter .

      - name: Get dependencies
        run: flutter pub get

      - name: Build release APK
        run: flutter build apk --release

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: the-game-android-apk
          path: build/app/outputs/flutter-apk/app-release.apk
          if-no-files-found: error
```

## Après le build
Actions → ouvre le job vert → **Artifacts** → **the-game-android-apk** → télécharge → extrais `app-release.apk`.
