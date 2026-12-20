# Assets graphiques — GAME CENTER

## Packs gratuits recommandés (CC0 / libre commercial)

À télécharger et placer dans ce dossier pour un rendu nettement supérieur :

1. **Kenney Playing Cards Pack** (CC0)
   - https://kenney.nl/assets/playing-cards-pack
   - ou https://opengameart.org/content/playing-cards-pack
   - Cartes pixel + vector, dés

2. **Chequered Ink – Card Games Graphics Pack** (CC0)
   - https://ci.itch.io/card-games-graphics-pack
   - 185 sprites haute résolution (cartes, jetons, dés)

3. **Screaming Brain Studios – 2D Poker Pack** (CC0)
   - https://screamingbrainstudios.itch.io/poker-pack

## Structure prévue

```
assets/
  images/
    cards/     ← faces et dos de cartes
    ui/        ← boutons, panneaux, frames
    icons/     ← icônes de jeux
```

## Utilisation dans Flutter

Une fois les fichiers PNG ajoutés, déclarer dans `pubspec.yaml` :

```yaml
flutter:
  assets:
    - assets/images/cards/
    - assets/images/ui/
    - assets/images/icons/
```

Le widget `PremiumCard` et les écrans de jeux pourront ensuite charger ces images à la place des dessins procéduraux.
