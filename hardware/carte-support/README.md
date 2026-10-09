# Carte support : schéma KiCad

Schéma électrique de la carte support décrite dans `FABRICATION.md` (§4, §5, §9), au format
KiCad 8 (`carte-support.kicad_sch`, projet `carte-support.kicad_pro`). Ouvert et vérifié avec
KiCad 9 (ERC : 0 erreur, 0 avertissement, le 2026-10-09) ; EasyEDA Pro l'importe (Fichier,
Importer, KiCad).

- **Schéma à labels** : une seule feuille, chaque broche porte un court fil et une étiquette ;
  deux étiquettes de même nom sont reliées. Pas de fils traversant la feuille : le réalisateur
  réorganise à sa guise dans KiCad.
- **Symboles** : bibliothèque du projet `carte_support.kicad_sym`, déclarée dans `sym-lib-table`
  (aussi embarquée dans le schéma, qui s'ouvre donc seul).
- **Empreintes** : bibliothèques standard de KiCad (`kicad-footprints`) pour les composants
  courants ; `Rust_Board.pretty` (déclarée dans `fp-lib-table`) pour la carte
  ESP32-C3-DevKit-RUST-1, copiée du dépôt https://github.com/esp-rs/esp-rust-board sous licence
  CERN-OHL-P v2 (`Rust_Board.pretty/LICENSE-CERN-OHL-P`) : `Rust_Board_Shield` est l'empreinte
  d'une carte qui reçoit le devkit (28 trous, numérotés 1 à 16 rangée gauche et 17 à 28 rangée
  droite, comme le symbole U3) ; `Rust_Board` est celle du devkit lui-même. Le module Pololu
  S13V30F5 n'a pas d'empreinte attribuée, à relever sur le module.
- **Vérification** : `make schema` lance le contrôle électrique (ERC, échec sur erreur, rapport
  complet dans `dist/carte-support-erc.txt`) et exporte le schéma en PDF dans `dist/`
  (KiCad requis : `make setup-kicad`).

Généré le 2026-10-09 à partir de `FABRICATION.md` ; après édition dans KiCad, le fichier KiCad
fait foi et `FABRICATION.md` doit être tenu en cohérence.
