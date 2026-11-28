# Liste d'achats chiffrée : carte support, ruban, piles

Prix TTC relevés le **2026-10-09** sur les fiches produit (gotronic.fr sauf mention), hors frais
de port. Les prix bougent : vérifier au moment de commander. Les quantités correspondent à
`FABRICATION.md` §7 (une carte support, un ruban, un coupleur de piles).

Site retenu : **gotronic.fr** (boutique française pour amateurs, panier en ligne, presque tout
en stock). Ce qui n'y est pas est signalé avec le site de repli.

## 1. Alimentation et connectique

| Qté | Article | Site | Référence | Prix unitaire | Total | Remarque |
|---|---|---|---|---|---|---|
| 1 | Bloc secteur Mean Well GST25E05-P1J, 5 V 4 A, jack 5,5 × 2,1 mm (« M25E05 ») | gotronic | 14448 | 20,30 € | 20,30 € | **4 A et non 5 A** : suffisant pour le plafond de 3 A ; aucun 5 V 5 A à jack chez gotronic ni lextronic (Mean Well GST40A05-P1J chez Farnell, code 2815902, si l'on veut 5 A) |
| 1 | Embase jack 5,5 × 2,1 mm à picots, 4 A (CI415) (J1) | gotronic | 48159 | 1,20 € | 1,20 € | pour une plaque à pastilles ; sur circuit imprimé, préférer la Cliff DC-10A 5 A à pattes plates (« SA21A », réf. 48138, 0,85 €) |
| 1 | Porte-fusible 5 × 20 mm pour circuit imprimé PF3 (F1) | gotronic | 09402 | 0,30 € | 0,30 € | |
| 1 | Capot transparent PF4 pour PF3 | gotronic | 09403 | 0,15 € | 0,15 € | |
| 2 | Fusible temporisé 5 A, 5 × 20 mm | gotronic | 09344 | 0,25 € | 0,50 € | un de rechange |
| 1 | Bornier débrochable 5,08 mm, embase droite 5 contacts PA257/5D (J2) | gotronic | 09841 | 0,80 € | 0,80 € | compatible MSTBA 2,5/5-G-5,08 ; coudée : PA257/5C réf. 09845, 0,70 € |
| 2 | Bornier débrochable 5,08 mm, fiche à vis 5 contacts PA256/5 | gotronic | 09831 | 2,30 € | 4,60 € | compatible MSTB 2,5/5-ST-5,08 ; une de rechange |
| 1 | Embase Phoenix MC 1,5/2-G-3,81, 2 pôles (J3) | **fr.farnell.com** | 3704725 | ≈ 2 € | ≈ 2 € | pas de débrochable 3,81 mm chez gotronic ni lextronic ; prix non lu (page bloquée), à confirmer ; verticale : MCV 1,5/2-G-3,81, code 3913077 |
| 1 | Fiche à vis Phoenix MC 1,5/2-ST-3,81, 2 pôles | **fr.farnell.com** | 3704907 | ≈ 2 € | ≈ 2 € | idem ; ne pas prendre la variante STF (1827703, à bride) |
| 1 | Fiche XT30U-F à souder sur les fils du coupleur | gotronic | 48810 | 0,85 € | 0,85 € | |
| 1 | XT30PW-M, mâle coudé pour circuit imprimé (J4) | **amazon.fr ou tme.eu** | — | ≈ 1 à 2 € | ≈ 2 € | introuvable chez les distributeurs français (gotronic n'a que les XT30 à câble, le mâle XT30U-M réf. 48811 étant en rupture) ; paire ou lot sur amazon.fr, ou TME réf. XT30PW-M ; à défaut, le réalisateur soude un XT30U-M sur 10 cm de fil |
| 1 | Poussoir inox Ø 16 mm BP16039, momentané, IP67, bornes à vis | gotronic | 07555 | 4,60 € | 4,60 € | Ø 12 mm étanche : GQ2N réf. 07455, 5,95 € |
| | **Sous-total alimentation et connectique** | | | | **≈ 39,30 €** | dont 33,30 € chez gotronic, ≈ 4 € chez Farnell, ≈ 2 € ailleurs |

Interrupteur S1 : inutile à acheter, le coupleur de piles retenu (§3) en a un intégré (calibre non
documenté, accepté jusqu'à 1 A ; sinon inter à bascule R1933A 3 A, réf. 07050, 0,90 €).

## 2. Composants de la carte support

| Qté | Article | Site | Référence | Prix unitaire | Total | Remarque |
|---|---|---|---|---|---|---|
| 1 | SN74AHCT125N (U1), DIP-14 | **fr.farnell.com** | 3119387 | ≈ 0,94 € | 0,94 € | absent de gotronic et lextronic ; prix lu dans les résultats de recherche, à confirmer sur la fiche ; port Farnell à prévoir. Même pièce chez mouser.fr |
| 1 | Support tulipe DIP-14 SUP14T | gotronic | 08172 | 0,40 € | 0,40 € | |
| 1 | Régulateur Pololu S13V15F5, 5 V 1,5 A (U2) | gotronic | 37753 | 13,80 € | 13,80 € | **le S13V30F5 (3 A) n'est vendu par aucun site français** ; ce modèle 1,5 A suffit si le plafond sur piles est ramené à 0,8 A (voir §4). Sinon S13V30F5 chez Botland (Pologne), 14,50 € + port |
| 1 | Diode Schottky 1N5822 (D1) | gotronic | 44017 | 0,50 € | 0,50 € | |
| 1 | Transistor MOSFET BS170 (Q1) | gotronic | 02440 | 0,30 € | 0,30 € | remplace le 2N7000, introuvable ; **brochage inversé** (D-G-S au lieu de S-G-D) : à monter retourné, le schéma nomme les broches par fonction |
| 1 | Condensateur radial 1 000 µF 16 V (C2) | gotronic | 04952 | 0,35 € | 0,35 € | |
| 3 | Condensateur multicouche 100 nF 50 V (C1, C3, C4) | gotronic | 04764 | 0,25 € | 0,75 € | |
| 1 | 10 résistances 1/4 W 470 Ω (R1) | gotronic | 04032 | 0,20 € | 0,20 € | lot de 10 |
| 1 | 10 résistances 1/4 W 330 Ω (R2) | gotronic | 04030 | 0,20 € | 0,20 € | lot de 10 |
| 1 | 10 résistances 1/4 W 10 kΩ (R3, R7) | gotronic | 04048 | 0,20 € | 0,20 € | lot de 10 |
| 1 | 10 résistances 1/4 W 18 kΩ (R4) | gotronic | 04051 | 0,20 € | 0,20 € | lot de 10 ; 18 kΩ et non 15 kΩ, voir §5 |
| 1 | 10 résistances 1/4 W 100 kΩ (R5, R8) | gotronic | 04060 | 0,20 € | 0,20 € | lot de 10 |
| 1 | 5 résistances 1/2 W 20 kΩ (R6) | gotronic | 15951 | 0,30 € | 0,30 € | pas de lot 20 kΩ en 1/4 W ; même encombrement |
| 2 | Barrette femelle 1 × 40, pas 2,54 mm, corps 8,5 mm (FH1X40) | gotronic | 49019 | 1,90 € | 3,80 € | se coupe à la pince en sacrifiant un contact |
| 1 | Plaque à pastilles époxy 100 × 160 mm (Velleman ECS1) | gotronic | 12046 | 7,20 € | 7,20 € | inutile si le réalisateur fait un circuit imprimé ; 80 × 100 mm réf. 12041 à 5,90 €, serré |
| 4 | Entretoise hexagonale M3 M/F 10 mm (BMF10) | gotronic | 11567 | 0,24 € | 0,96 € | |
| 1 | Jeu de 10 vis nylon M3 × 10 mm | gotronic | 11952 | 1,00 € | 1,00 € | |
| 1 | Jeu de 10 écrous nylon M3 | gotronic | 11956 | 0,75 € | 0,75 € | |
| | **Sous-total composants** | | | | **32,05 €** | dont 0,94 € chez Farnell |

## 3. Piles, coupleur, fil et consommables

| Qté | Article | Site | Référence | Prix unitaire | Total | Remarque |
|---|---|---|---|---|---|---|
| 1 | Coupleur 4 piles AA avec interrupteur et fils (BF4XAA) | gotronic | 49173 | 2,70 € | 2,70 € | interrupteur intégré : joue le rôle de S1 ; couvercle non précisé sur la fiche |
| 1 | 4 accus NiMH AA 2 500 mAh Camélion, avec boîte | gotronic | 09543 | 13,80 € | 13,80 € | faible autodécharge non précisée ; Varta 2 600 mAh « prêts à l'emploi » réf. 09674 à 23,90 € |
| 1 | Chargeur NiMH BC1001A Camélion, canaux indépendants | gotronic | 09614 | 15,70 € | 15,70 € | fiche détaillée inaccessible, caractéristiques non vérifiées ; Panasonic BQ-CC55E ≈ 33 € sur amazon.fr |
| 1 | Fil souple 0,5 mm² rouge FC50R, 1 m | gotronic | 08946 | 0,40 € | 0,40 € | alimentation côté ruban |
| 1 | Fil souple 0,5 mm² noir FC50N, 1 m | gotronic | 08940 | 0,40 € | 0,40 € | |
| 1 | Fil souple 0,2 mm² vert FC25V, 1 m | gotronic | 08775 | 0,30 € | 0,30 € | données ; pas de 0,25 mm² à l'unité chez gotronic |
| 1 | Pochette 100 gaines thermorétractables 2:1 GT100M | gotronic | 08913 | 4,90 € | 4,90 € | |
| 1 | 30 embouts à sertir 0,5 mm² EC050 | gotronic | 48190 | 1,30 € | 1,30 € | pour les fiches à vis |
| | **Sous-total piles et consommables** | | | | **39,50 €** | |

Option alcalines : 4 piles Varta AA, réf. 09668, 3,20 € le blister.

Alternative de marque, hors gotronic : lot Panasonic Eneloop Pro ×4 + chargeur BQ-CC55E sur
amazon.fr, ≈ 45 € d'après les extraits de recherche (prix à confirmer sur la page).

## 4. Total et commande

| Poste | Montant TTC |
|---|---|
| gotronic.fr (un seul panier, tout en stock le 2026-10-09) | ≈ 104 € |
| fr.farnell.com (74AHCT125N + bornier 3,81 mm, prix à confirmer) | ≈ 5 € |
| XT30PW-M (amazon.fr ou tme.eu) | ≈ 2 € |
| **Total matériel** | **≈ 111 €** |

Hors frais de port (gotronic : lettre suivie à partir de 2,90 € ; Farnell et TME : à voir au panier).
Le poste le plus lourd est l'énergie : bloc secteur, accus et chargeur font près de 50 €. Avec des
piles alcalines (3,20 €) au lieu des accus et du chargeur, le total descend vers 85 €.

**Commander chez gotronic** : sur gotronic.fr, taper le code article (colonne Référence) dans la
recherche, « Ajouter au panier », régler la quantité ; le panier s'exporte et se partage. Deux
choix à faire avant : le régulateur (S13V15F5 chez gotronic avec plafond piles 0,8 A, ou S13V30F5
chez Botland avec plafond 1 A) et la plaque à pastilles (inutile si le réalisateur fait un circuit
imprimé).

**Ce qui change par rapport au dossier initial** : bloc secteur 4 A au lieu de 5 A, embase jack à
picots CI415 (plaque à pastilles) ou Cliff DC-10A (circuit imprimé) au lieu de Kycon, régulateur
1,5 A proposé, BS170 à la place du 2N7000 (brochage inversé), R4 à 18 kΩ, résistance 20 kΩ en
1/2 W, plaque 100 × 160 mm, pas d'interrupteur S1 séparé. `FABRICATION.md` et le schéma KiCad
sont alignés.

## 5. Compatibilité vérifiée (2026-10-09)

Contrôle de chaque article contre le schéma (`FABRICATION.md` §5) après les remplacements :

- **Bloc 5 V 4 A et plafond 3 A** : 3 A de ruban + 0,15 A de carte = 3,15 A, soit 79 % du bloc.
  Fusible 5 A temporisé : au-dessus du bloc, il ne protège que contre un court franc ; le bloc
  Mean Well se met lui-même en sécurité avant. Cohérent, conservé.
- **Jack CI415 4 A** : au niveau du bloc, au-dessus du plafond. Le DC-10A (5 A) a des pattes
  plates qui n'entrent pas dans les trous d'une plaque à pastilles : réservé au circuit imprimé.
- **Régulateur S13V15F5** : sur piles, 0,8 A de ruban + 0,15 A de carte ≈ 0,95 A sous 4,65 V,
  soit ≈ 1,3 A tirés sur 4 piles NiMH presque vides (4 V). C'est dans la capacité du module
  (1,5 A au-dessus de 5 V d'entrée, un peu moins en dessous) sans grande marge : d'où le plafond
  0,8 A et non 1 A. Entrée 2,8 à 22 V : 4 × NiMH (4,8 V), 4 × alcalines (6,4 V neuves), Li-ion 2S
  (8,4 V), batterie USB (5 V) acceptés. Pas de protection d'inversion : le XT30 est détrompé.
  Broche EN présente sur cette famille, à vérifier sur le module reçu.
- **D1 1N5822** : 3 A, chute ≈ 0,4 V à 1 A, rail sur piles ≈ 4,55 à 4,65 V. Le 74AHCT125 est
  spécifié à partir de 4,5 V : juste, mais tenu ; le test de réception §11 étape 7 mesure ce rail.
- **BS170** : MOSFET canal N, seuil 0,8 à 3 V, commandé par 5 V à travers 10 kΩ : saturé, tire
  EN du régulateur (rappel interne 100 kΩ) à moins de 0,1 V. Brochage D-G-S face plate vers soi,
  inverse du 2N7000 (S-G-D) : sur l'empreinte du schéma, le monter retourné.
- **Diviseur GPIO5** (secteur présent) : 10 kΩ / 18 kΩ donnent 3,2 V sous 5 V, 3,4 V sous
  5,25 V (limite absolue de la broche 3,6 V), et 2,8 V quand le firmware active le rappel interne
  vers la masse (≈ 45 kΩ), au-dessus du seuil haut de 2,5 V. Avec 15 kΩ la marge n'était que de
  0,2 V : d'où le passage à 18 kΩ.
- **Diviseur GPIO4** (piles) : 100 kΩ / 20 kΩ, 12 V → 2,0 V, dans la plage de l'entrée analogique
  (2,5 V) ; 50 µA tirés sur les piles, négligeable. Le firmware ne doit activer aucun rappel sur
  cette broche. 20 kΩ en 1/2 W : même encombrement, accepté.
- **74AHCT125N** : alimenté 4,5 à 5,5 V, entrée reconnue haute dès 2 V (3,3 V de la carte à
  travers 470 Ω), sortie au niveau du rail vers le ruban à travers 330 Ω. Conforme.
- **Condensateurs** : 1 000 µF 16 V sur un rail de 5 V, 100 nF 50 V. Conformes.
- **Borniers PA257/5D + PA256/5** : même série, 10 A, pas 5,08 mm, s'accouplent entre eux ;
  embouts 0,5 mm² acceptés. **Phoenix MC 1,5/2-G-3,81 + MC 1,5/2-ST-3,81** : paire assortie,
  8 A, fils de 0,14 à 1,5 mm² (bouton en 0,25 mm²). Pas différents : aucune confusion.
- **XT30U-F + XT30PW-M** : paire assortie, 15 A, détrompée. Le PW-M a des broches plates au pas
  de 2,5 mm : sur plaque à pastilles, percer à 1,5 mm ; ou souder un XT30U-M sur 10 cm de fil.
- **Coupleur BF4XAA** : 4 × AA, sortie sur fils, interrupteur intégré de calibre non documenté ;
  accepté pour 1 A au plus, repli indiqué au §1.
- **Poussoir BP16039** : contact momentané, 3 A, bornes à vis ; il ne commute que 3,3 V et
  quelques microampères entre GPIO9 et la masse.
- **Barrettes FH1X40** : 3 A par contact ; la carte tire 0,15 A sur sa broche 5V.
- **Plaque 100 × 160 mm** : la carte (63,5 × 22,9 mm), le module Pololu, le DIP-14, le jack, le
  porte-fusible, le condensateur de 10 mm et trois connecteurs y tiennent avec de l'air ; en
  80 × 100 c'est possible mais serré.
- **Carte ESP32-C3-DevKit-RUST-1** : broche 5V alimentée entre 4,5 et 5,25 V, diode série vers
  l'USB déjà sur la carte ; GPIO3, GPIO4, GPIO5, GPIO9 libres (GPIO0 et GPIO1 pris par le quartz).
