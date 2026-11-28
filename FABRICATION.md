# Dossier de fabrication : électronique de l'applique

Dernière mise à jour : 2026-10-09. Document **à remettre à la personne ou au fablab qui réalise
l'électronique**. Il se suffit à lui-même ; `HARDWARE.md` reste la référence interne du projet.
Les valeurs marquées « à confirmer » sont fixées par le client avant toute commande.

**En résumé.** Une petite carte support (plaque à pastilles ou circuit imprimé) qui reçoit une
carte ESP32-C3-DevKit-RUST-1 sur deux barrettes femelles et porte : une embase jack pour le bloc
secteur, une entrée piles régulée à 5 V avec priorité automatique au secteur, un fusible, un
adaptateur de niveau, quelques composants passifs et trois connecteurs débrochables (ruban,
bouton, piles). Un ruban de LED WS2812B livré entier et préparé pour s'y brancher. Le client
fournit la carte programmée, le ruban et les composants ; il n'a ensuite qu'à enficher et
brancher. La forme de l'applique et la longueur définitive du ruban seront décidées après essais :
elles n'influent pas sur la carte support.

## 1. Objet et formule retenue

Une applique à LED pilotée par Wi-Fi, sur secteur ou sur piles. Le client développe le logiciel,
fournit la carte électronique programmée (ESP32-C3-DevKit-RUST-1), le ruban et les composants. Le
réalisateur conçoit, soude et teste ce qui relie la carte au ruban et aux sources d'énergie. Deux
formules sont possibles ; **la formule B est retenue**.

| | Formule A : montage complet | **Formule B : carte support enfichable (retenue)** |
|---|---|---|
| Livré | montage câblé dans son boîtier, applique comprise | une carte support, le ruban préparé avec son connecteur, le coupleur de piles câblé |
| Ce que le client fait ensuite | rien | enficher la carte, brancher le ruban, le bouton, les piles et le bloc secteur ; réaliser l'applique de son côté |
| Soudure côté client | aucune | aucune |
| Lot mécanique (applique, boîtier) | inclus, voir §13 | hors dossier, seconde demande éventuelle |

**Aucune intervention sur le 230 V.** L'alimentation secteur est un bloc scellé et certifié ; tout
ce qui est réalisé ici est en 5 V continu ou en piles (très basse tension de sécurité). Le vrai
point de vigilance est le courant : un ruban de ce type peut tirer plusieurs ampères, d'où le
fusible, la section des pistes et des fils, et le plafond imposé par le logiciel.

## 2. Paramètres retenus

| Paramètre | Valeur retenue | Statut |
|---|---|---|
| Forme de l'applique | décidée après fabrication, ruban en main | sans effet sur la carte support |
| Longueur de ruban | les 144 LED livrées entières, préparées aux deux bouts ; coupe éventuelle (par exemple à 108 LED) décidée après essais | sans effet sur la carte support, dimensionnée pour 144 LED |
| Alimentation secteur | bloc 5 V, 4 A (Mean Well GST25E05-P1J), jack 5,5 × 2,1 mm | à confirmer |
| Alimentation par piles | entrée de 3 à 12 V régulée à 5 V sur la carte support : coupleur de 4 piles AA (alcalines ou NiMH), ou tout autre pack de 3 à 12 V (Li-ion 2S protégé, batterie USB) | type de piles à confirmer |
| Priorité des sources | le secteur dès qu'il est branché, les piles sinon, sans manipulation | fixé |
| Plafond de courant imposé par le logiciel | 3 A sur secteur (bloc de 4 A), 1 A sur piles (0,8 A si le régulateur retenu est le modèle 1,5 A) | à confirmer |
| Fusible | 5 A sur le rail +5 V, commun aux deux sources | fixé |
| Injection du 5 V | aux deux extrémités du ruban, par le même connecteur | fixé |
| Bouton de façade | un poussoir à contact momentané, sur connecteur | fixé |

Sur piles, la lumière est forcément modeste, d'où le plafond de 1 A. Ordres de grandeur avec
4 piles AA (NiMH de 2 500 mAh ; alcalines, dont la capacité s'effondre au-delà de 0,5 A) :

| Usage | Courant sur le rail 5 V | 4 × AA NiMH | 4 × AA alcalines |
|---|---|---|---|
| Veilleuse | 0,3 A | ≈ 7 h | ≈ 5 h |
| Lecture (plafond piles) | 1 A | ≈ 2 h | ≈ 1 h |
| Éteinte mais sous tension (carte et veille du ruban) | 0,3 A | ≈ 7 h | ≈ 5 h |

La dernière ligne explique l'interrupteur S1 sur l'entrée piles : éteinte, la lampe consomme
encore. Un pack Li-ion 2S de 3 000 mAh double ces durées. Au-delà de 4 A sur secteur (144 LED en
blanc plein tirent 8,6 A), il faudrait un bloc de 10 A et un autre connecteur que le jack : hors
périmètre.

## 3. Qui fournit quoi

| Le client fournit | Le réalisateur fournit |
|---|---|
| la carte ESP32-C3-DevKit-RUST-1, programmée avec le firmware de réception (§11) | la conception de la carte support, sur plaque à pastilles ou circuit imprimé, à son choix |
| le ruban WS2812B 5 V, 1 m, 144 LED, IP65 | la soudure et le câblage de la carte support |
| les composants de la liste d'achats (§7), remis avec la carte et le ruban | la préparation du ruban : fils, fiche, étanchéité (§6) |
| le poussoir, le coupleur de piles et les piles (dans la liste d'achats) | le câblage du poussoir et du coupleur sur leurs fiches |
| ce dossier et les réponses aux questions qu'il soulève | les tests de réception (§11) et les livrables (§12) |
| | les consommables : étain, fil fin, gaine thermorétractable, embouts à sertir |

## 4. Principe

```
secteur : J1 jack ─────────────────────────────────────┐
piles   : J4 XT30 ─► S1 ─► U2 régulateur 5 V ─► D1 ───┴─► F1 fusible 5 A ─► rail +5 V
          (U2 est coupé par sa broche EN dès que le secteur est présent)

rail +5 V ─┬─► ruban, deux extrémités (J2), condensateur tampon C2
           ├─► adaptateur de niveau 74AHCT125 (U1)
           └─► carte ESP32-C3, broche 5V

mesures : secteur présent ─► diviseur ─► GPIO5 ; tension des piles ─► diviseur ─► GPIO4
données : GPIO3 (3,3 V) ─► 470 Ω ─► U1 ─► 330 Ω ─► ruban, entrée (DIN)
bouton  : GPIO9 ◄── J3 ── poussoir ──► GND
```

- **Adaptateur de niveau.** Le ruban WS2812B attend un signal de données d'au moins 0,7 fois sa
  tension d'alimentation ; la carte sort 3,3 V, d'où U1, alimenté par le rail. Le condensateur C2
  amortit l'appel de courant à l'allumage ; la résistance de 330 Ω protège la première LED ;
  celle de 470 Ω protège la carte si elle est alimentée par l'USB seul alors que le montage est
  hors tension.
- **Régulateur sur l'entrée piles (U2).** Un module abaisseur-élévateur accepte n'importe quel
  pack de 3 à 12 V (alcalines à 6 V neuves, NiMH à 4,8 V, Li-ion 2S à 8,4 V) et fournit toujours
  5 V : l'adaptateur de niveau reste dans sa plage, les LED gardent leur couleur.
- **Priorité automatique (D1).** Le secteur arrive en direct à 5 V ; les piles arrivent à travers
  D1, soit 4,65 V. Quand les deux sont présents, D1 reste bloquée et les piles ne débitent pas.
  4,65 V suffit à tout le monde (U1 à partir de 4,5 V, ruban à partir de 3,5 V, carte).
- **Coupure du régulateur (Q1).** Sans lui, U2 resterait actif pendant que le secteur alimente et
  viderait lentement les piles. Q1 met la broche EN de U2 à la masse dès que le jack est alimenté.
- **Mesures.** Le logiciel doit savoir sur quelle source il est pour plafonner à 1 A et afficher
  la tension des piles. GPIO5 lit « secteur présent » en tout-ou-rien (10 kΩ / 18 kΩ : 5 V
  donnent 3,2 V, et encore 2,8 V quand le logiciel active le rappel interne vers la masse de la
  broche) ; GPIO4 lit la tension des piles en analogique (2,5 V au maximum sur cette entrée,
  d'où 100 kΩ / 20 kΩ : 12 V donnent 2 V).
- **Alimentation de la carte.** La carte possède déjà une diode Schottky en série entre son
  connecteur USB et sa broche 5V (D6, B5819W, schéma KiCad du dépôt esp-rust-board, vérifié le
  2026-10-09) : alimenter cette broche depuis le rail ne renvoie rien vers l'ordinateur, USB
  branché ou non. Le courant du ruban, lui, ne traverse jamais la carte : il va du rail au
  bornier J2.

## 5. Schéma de câblage de la carte support

```
J1 jack (+) ───────────────────────────────────────┬── F1 fusible 5 A ── rail +5 V
J4 XT30 (+) ── S1 ── U2 VIN ; U2 VOUT ── D1 1N5822 ──┘   (D1 : anode côté U2, cathode côté F1)
J4 XT30 (−) ── U2 GND ── rail GND

U2 EN ── Q1 drain ; Q1 source ── GND ; Q1 grille ── R7 10 kΩ ── J1 jack (+) ; R8 100 kΩ grille-GND

J1 jack (+) ── R3 10 kΩ ──┬── GPIO5 (rangée gauche, 10e)     secteur présent
                          └── R4 18 kΩ ── GND, C3 100 nF en parallèle sur R4
J4 XT30 (+) ── R5 100 kΩ ─┬── GPIO4 (rangée gauche, 9e)      tension des piles
                          └── R6 20 kΩ ── GND, C4 100 nF en parallèle sur R6

rail +5 V ──┬── U1 VCC (broche 14), C1 100 nF vers GND au plus près
            ├── carte, broche 5V (rangée droite, 3e depuis le haut)
            ├── C2 1 000 µF (+)
            ├── J2 pôle 1 : 5 V, entrée du ruban
            └── J2 pôle 4 : 5 V, extrémité du ruban

rail GND ───┬── carte, broche GND (rangée gauche, 4e depuis le haut)
            ├── U1 GND (broche 7) ; C1 ; C2 (−) ; R4 ; R6 ; R8 ; Q1 source
            ├── J2 pôle 3 : GND, entrée du ruban
            ├── J2 pôle 5 : GND, extrémité du ruban
            └── J3 pôle 2 : poussoir

carte GPIO3 (rangée gauche, 8e) ── R1 470 Ω ── U1 1A (broche 2)
    U1 1OE (broche 1) ── GND                      (sortie activée en permanence)
    U1 1Y  (broche 3) ── R2 330 Ω ── J2 pôle 2 : données, entrée du ruban
    U1 entrées libres 2A, 3A, 4A (broches 5, 9, 12) ── GND
    U1 validations libres 2OE, 3OE, 4OE (broches 4, 10, 13) ── VCC

carte GPIO9 (rangée gauche, 16e, côté USB) ── J3 pôle 1 : poussoir
```

Le même schéma existe au format KiCad, joint au dossier (projet `carte-support`, KiCad 8,
vérifié par ERC, importable dans EasyEDA Pro) : mêmes repères (J1 à J4, U1 à U3, R1 à R8,
C1 à C4, D1, Q1, F1), avec l'empreinte `Rust_Board_Shield` du dépôt esp-rust-board pour les
deux rangées de la carte.

Ordre des pôles de J2, étiquette lisible, de gauche à droite : **1 = 5 V entrée, 2 = données,
3 = GND entrée, 4 = 5 V extrémité, 5 = GND extrémité.** Les deux 5 V sont réunis sur la carte
support, de même que les deux GND ; le ruban reçoit ainsi son alimentation par ses deux bouts.

S1 est un simple interrupteur sur le + des piles ; il est facultatif si le client débranche la
fiche XT30 quand la lampe ne sert pas.

Pistes de puissance : le fusible est à 5 A, les pistes entre J1, D1, F1, C2 et J2 sont
dimensionnées en conséquence (au moins 2 mm de large en cuivre de 35 µm sur circuit imprimé ;
sur plaque à pastilles, renfort par un fil de cuivre étamé de 0,8 mm²). Le chemin des piles
(J4, S1, U2, D1) voit au plus 1,5 A. Le reste est du signal.

## 6. Préparation du ruban

- **Pas de coupe.** La longueur sera décidée par le client après essais ; le ruban est préparé
  entier, 144 LED.
- Le ruban a une entrée (DIN) et une sortie (DOUT) ; des flèches imprimées sur le circuit souple
  donnent le sens des données.
- Côté entrée : trois fils, 5 V, données, GND. Si le ruban a une queue d'origine (en général
  rouge 5 V, blanc ou noir GND, vert données, à vérifier sur le ruban), couper son connecteur et
  la réutiliser ; sinon souder trois fils. Longueur finale 25 cm.
- Côté sortie : deux fils, 5 V et GND, sur la queue d'origine si elle existe, sinon soudés sur
  les pastilles ; le fil ou la pastille de données de sortie reste libre et isolé. Longueur 25 cm.
- Fil souple 0,5 mm² (20 AWG) pour les quatre fils d'alimentation ; 0,25 mm² suffit pour les
  données.
- Vérifier ou refaire l'étanchéité des deux extrémités (gaine thermorétractable puis colle chaude
  ou silicone) et prévoir une décharge de traction : les pastilles s'arrachent facilement.
- Les cinq fils, munis d'embouts sertis, sont vissés dans la fiche de J2 dans l'ordre du §5.
  Étiquette « RUBAN » sur la fiche.
- Coupe ultérieure : si le client raccourcit le ruban après ses essais, l'extrémité coupée
  recevra deux nouveaux fils (5 V, GND) par le même procédé. Petite intervention, à prévoir.

## 7. Liste d'achats

À acheter par le client et à remettre au réalisateur avec la carte et le ruban, sauf accord pour
que le réalisateur commande lui-même. Chez un distributeur généraliste (Mouser, Farnell, RS,
Conrad) ou un revendeur pour amateurs (Gotronic, Lextronic ; le module Pololu s'y trouve aussi).
Le bloc secteur, l'embase jack et le régulateur méritent les références indiquées ; pour le reste,
n'importe quelle marque convient. Liste chiffrée, références Gotronic et Farnell comprises, dans
`ACHATS.md` : environ 110 € avec les accus NiMH et leur chargeur, hors port.

| Qté | Composant | Caractéristiques | Exemple de référence |
|---|---|---|---|
| 1 | Bloc secteur | 5 V, 4 A ou plus, fiche jack 5,5 × 2,1 mm, marquage CE | Mean Well GST25E05-P1J (4 A, Gotronic réf. 14448) |
| 1 | Embase jack pour circuit imprimé (J1) | 5,5 × 2,1 mm, **donnée pour 4 A au moins** dans sa fiche technique (beaucoup d'embases sans marque sont limitées à 2 A). Sur circuit imprimé : Cliff DC-10A, 5 A, pattes plates à fentes. Sur plaque à pastilles : modèle à picots ronds | Cliff DC-10A (Gotronic « SA21A », réf. 48138) ou CI415 à picots, 4 A (Gotronic réf. 48159) |
| 1 | Porte-fusible pour circuit imprimé (F1) | 5 × 20 mm, avec capot | Schurter OGN 0031.8201 et capot de la série |
| 2 | Fusible | 5 × 20 mm, 5 A temporisé (T) ; un de rechange | |
| 1 | Adaptateur de niveau (U1) | SN74AHCT125N, boîtier DIP-14 | Texas Instruments SN74AHCT125N |
| 1 | Support de circuit intégré | DIP-14 | |
| 1 | Régulateur 5 V abaisseur-élévateur (U2) | module à broches, entrée 2,8 à 22 V, sortie 5 V, broche EN ; 3 A (Pololu S13V30F5, non distribué en France, Botland en Pologne) ou 1,5 A (Pololu S13V15F5, chez Gotronic) avec le plafond piles ramené à 0,8 A | Pololu S13V30F5 ou S13V15F5 |
| 1 | Diode Schottky (D1) | 3 A, traversante | 1N5822 |
| 1 | Transistor MOSFET canal N (Q1) | petit signal, boîtier TO-92 ; **brochage** : 2N7000 = S-G-D, BS170 = D-G-S (face plate vers soi), le schéma nomme les broches par fonction | 2N7000 ou BS170 |
| 1 | Condensateur électrolytique (C2) | 1 000 µF, 10 V ou plus, radial | |
| 3 | Condensateur céramique (C1, C3, C4) | 100 nF, 50 V, pas 2,54 ou 5,08 mm | |
| 1 | Résistance (R1) | 470 Ω, 1/4 W | |
| 1 | Résistance (R2) | 330 Ω, 1/4 W | |
| 2 | Résistance (R3, R7) | 10 kΩ, 1/4 W | |
| 1 | Résistance (R4) | 18 kΩ, 1/4 W | |
| 2 | Résistance (R5, R8) | 100 kΩ, 1/4 W | |
| 1 | Résistance (R6) | 20 kΩ, 1/4 W (1/2 W accepté, même encombrement) | |
| 2 | Barrette femelle sécable | 1 × 40 contacts, pas 2,54 mm, droite, hauteur standard 8,5 mm ; le réalisateur coupe une 1 × 16 et une 1 × 12 (§9) | |
| 1 | Bornier débrochable 5,08 mm, 5 pôles, embase à souder (J2) | droite ou coudée, famille Phoenix MSTB 2,5 ou compatible | Phoenix MSTBA 2,5/5-G-5,08 ou KF2EDGV-5.08-5P |
| 2 | Bornier débrochable 5,08 mm, 5 pôles, fiche à vis | une de rechange | Phoenix MSTB 2,5/5-ST-5,08 ou KF2EDGK-5.08-5P |
| 1 | Bornier débrochable 3,81 mm, 2 pôles, embase à souder (J3) | pas **différent** de J2, volontairement (§8) ; pas chez Gotronic, prendre chez Farnell | Phoenix MC 1,5/2-G-3,81 (Farnell 3704725) ou KF2EDGV-3.81-2P |
| 1 | Bornier débrochable 3,81 mm, 2 pôles, fiche à vis | | Phoenix MC 1,5/2-ST-3,81 (Farnell 3704907) ou KF2EDGK-3.81-2P |
| 1 | Connecteur piles côté carte (J4) | XT30 mâle pour circuit imprimé, coudé (broches plates au pas de 2,5 mm : sur plaque à pastilles, percer à 1,5 mm) ; peu distribué en France (Amazon, TME) ; à défaut un XT30U-M soudé sur 10 cm de fil | Amass XT30PW-M |
| 1 | Connecteur piles côté coupleur | XT30 femelle à souder sur les fils du coupleur | Amass XT30U-F |
| 1 | Coupleur de piles | 4 × AA, à fils | |
| 4 | Piles AA | NiMH 2 500 mAh et leur chargeur, ou alcalines | |
| 1 | Interrupteur (S1), facultatif | 1 circuit, 2 positions, 3 A ou plus. Le coupleur Gotronic BF4XAA (réf. 49173) en intègre un, de calibre non documenté : accepté pour 1 A au plus ; s'il chauffe à l'usage, coupleur sans interrupteur et inter séparé (Gotronic R1933A, réf. 07050, 3 A) | |
| 1 | Poussoir | contact momentané, normalement ouvert, à monter sur panneau (12 à 16 mm) | |
| 1 | Plaque à pastilles | époxy FR4, simple face, 100 × 160 mm (80 × 100 possible mais serré) ; inutile si le réalisateur fait un circuit imprimé | Velleman ECS1 (Gotronic réf. 12046) |
| 4 | Entretoises et vis | M3, pour fixer la carte support | |

## 8. Connecteurs débrochables

C'est la connectique retenue pour le ruban, le bouton et les piles. Précisions :

- **Borniers à vis débrochables : deux pièces.** Une *embase* mâle, soudée sur la carte support
  (droite ou coudée), et une *fiche* femelle à bornes à vis, qui reçoit les fils. Les fils sont
  vissés une fois pour toutes dans la fiche par le réalisateur ; ensuite on branche et débranche
  à la main, sans outil.
- **Pas de 5,08 mm pour le ruban (J2).** Famille Phoenix Contact MSTB 2,5 et ses compatibles
  (KF2EDG, Degson 2EDG) : 12 A par contact chez Phoenix, fils de 0,2 à 2,5 mm². Très au-dessus
  des 1,5 A qui passent par chaque pôle d'alimentation une fois le courant partagé entre les deux
  bouts du ruban.
- **Pas de 3,81 mm pour le bouton (J3).** Famille Phoenix MC 1,5 et compatibles, 8 A. Le pas
  différent est voulu : une fiche de 3,81 mm n'entre pas dans une embase de 5,08 mm et
  inversement, donc le bouton ne peut jamais être branché à la place du ruban ni l'inverse.
- **XT30 pour les piles (J4).** Connecteur de modélisme, polarisé par sa forme, 15 A, à souder.
  Famille à part : rien d'autre ne s'y branche. La femelle (à douilles) va côté piles pour
  qu'aucun contact sous tension ne soit exposé ; le mâle se monte sur la carte support.
- **Une seule embase par famille.** Deux embases de même pas sur la même carte seraient
  interchangeables, et une fiche plus courte peut même s'enficher décalée dans une embase plus
  longue. C'est pour cela que l'entrée et l'extrémité du ruban partagent une seule fiche de
  5 pôles plutôt que deux fiches.
- **Orientation.** La forme de chaque fiche impose le sens ; aucune ne s'enfiche à l'envers.
- **Mise en œuvre.** Fils souples dénudés sur 7 mm, de préférence avec embouts à sertir ; serrer
  puis tirer légèrement sur chaque fil pour vérifier. Étiquettes sur l'embase et la fiche
  (« RUBAN », « BOUTON », « PILES ») avec l'ordre des pôles.
- **Pourquoi pas les connecteurs d'origine du ruban.** Les petits connecteurs blancs à trois
  broches (JST SM) livrés avec les rubans sont donnés pour 3 A et ne se dévissent pas ; le
  bornier débrochable est plus robuste, réparable et sans sertissage spécial.

| Connecteur | Rôle | Type | Pôles | Pourquoi |
|---|---|---|---|---|
| J1 | secteur | embase jack 5,5 × 2,1 mm | | unique, donnée pour 5 A |
| J2 | ruban, deux extrémités | bornier débrochable 5,08 mm | 5 | 12 A par contact, fils jusqu'à 2,5 mm² |
| J3 | bouton | bornier débrochable 3,81 mm | 2 | pas différent de J2 : aucune confusion possible |
| J4 | piles | XT30 | 2 | polarisé, 15 A, famille à part |

## 9. Interface avec la carte

Contrat entre le logiciel et le montage ; ne rien y changer sans en parler au client.

**La carte ESP32-C3-DevKit-RUST-1** mesure 63,5 × 22,86 mm. Ses broches sont sur deux rangées au
pas de 2,54 mm, écartées de 20,32 mm d'axe en axe : **16 broches à gauche, 12 à droite**, les
deux rangées alignées sur le bas de la carte (côté USB-C) ; la rangée de droite commence donc
4 broches plus bas que celle de gauche. « Haut » est le côté antenne, « bas » le côté USB-C,
gauche et droite vus de dessus, composants visibles. Quatre trous de fixation aux angles. Les
deux boutons de la carte (RST, BOOT) restent accessibles par le dessus une fois enfichée. Les
fichiers KiCad de la carte sont publics (dépôt esp-rust-board, dossier
`hardware/esp-rust-board/`) : le réalisateur y trouve l'empreinte exacte s'il dessine un circuit
imprimé ; sur plaque à pastilles, deux barrettes femelles coupées à 16 et 12 contacts, posées sur
le pas de la plaque, suffisent.

| Broche | Position | Fonction | Côté carte support |
|---|---|---|---|
| 5V (nette VBUS) | rangée droite, 3e depuis le haut | alimentation de la carte | rail +5 V, en direct (diode déjà sur la carte) |
| GND | rangée gauche, 4e depuis le haut | masse commune | rail GND |
| GPIO3 | rangée gauche, 8e depuis le haut | données du ruban, niveau 3,3 V | R1 470 Ω puis entrée 1A de U1 |
| GPIO4 | rangée gauche, 9e depuis le haut | tension des piles, entrée analogique (2,5 V au plus) | point milieu de R5 / R6 |
| GPIO5 | rangée gauche, 10e depuis le haut | secteur présent, entrée tout-ou-rien (3,3 V au plus) | point milieu de R3 / R4 |
| GPIO9 | rangée gauche, 16e, la dernière en bas | bouton de façade | J3 pôle 1 |
| GPIO2 | | voyant embarqué sur la carte | rien à câbler |
| USB-C | petit côté bas | programmation et diagnostic par le client | doit rester accessible une fois monté |
| toutes les autres | | réservées (GPIO0 et GPIO1 portent le quartz 32 kHz de la carte) | ne rien y brancher |

- La carte s'enfiche sur les barrettes femelles ; elle n'est jamais soudée.
- GPIO9 est une broche d'amorçage : à la masse à l'instant de la mise sous tension, la carte
  démarre en mode programmation au lieu du logiciel. D'où un poussoir à contact momentané,
  jamais un interrupteur à position.
- GPIO4 et GPIO5 ne supportent pas plus de 3,3 V : les diviseurs R3/R4 et R5/R6 sont
  obligatoires, et jamais de 5 V ni de tension des piles en direct sur une broche de la carte.
- Le fil de données entre la carte support et le ruban fait moins de 30 cm ; au-delà, le torsader
  avec un fil de masse.

## 10. Règles de réalisation

- Le bloc secteur n'est jamais ouvert ni modifié ; c'est la seule pièce en lien avec le 230 V.
- Le courant du ruban passe par le fusible, des pistes dimensionnées et le bornier J2, jamais par
  la carte ESP32-C3 ni par des fils Dupont.
- Un seul fusible, sur le rail, après la réunion des deux sources : il protège les deux chemins.
- Une seule masse commune : secteur, piles, régulateur, ruban, carte, U1, poussoir.
- Polarité de C2 (bande marquée = −), de D1 (bague = cathode, côté fusible) et du XT30
  (détrompé par sa forme ; vérifier tout de même rouge sur +).
- Le régulateur U2 chauffe peu à 1 A ; le monter debout sur ses broches ou à plat, sans le
  coller contre C2.
- Chaleur du ruban : à 3 A il dissipe une quinzaine de watts. Le client le collera sur une
  surface métallique et ménagera une aération ; rien à prévoir sur la carte support.
- Vérifier au multimètre, hors tension et carte retirée, l'absence de court-circuit entre +5 V et
  GND, et entre + et − de l'entrée piles, avant la première mise sous tension.

## 11. Tests de réception

Le client fournit la carte programmée avec un **firmware de réception** autonome (sans Wi-Fi) qui
pilote jusqu'à 144 LED et déroule en boucle :

| Étape | Ce que fait le firmware | Ce que l'on vérifie |
|---|---|---|
| 0 | voyant de la carte **vert** sur secteur, **orange** sur piles ; ruban éteint 2 s | carte alimentée, source détectée |
| A | les 8 premières LED en rouge faible pendant 3 s | la chaîne de données fonctionne, le sens est bon |
| B | une LED blanche parcourt tout le ruban | toutes les LED répondent, aucune LED morte |
| C | arc-en-ciel à 25 % pendant 5 s | couleurs correctes, pas de scintillement |
| D | blanc de 10 % à 100 % par paliers de 10 %, 3 s chacun, plafonné à 3 A sur secteur et 1 A sur piles | tension en bout de ruban, chauffe, stabilité |
| bouton | le voyant de la carte passe au bleu tant que le poussoir est enfoncé | câblage du bouton |

Déroulé, par le réalisateur, de préférence avec le client :

1. Hors tension, carte retirée : pas de court-circuit +5 V/GND ni sur l'entrée piles ; continuité
   des masses jusqu'aux pôles 3 et 5 de J2.
2. Secteur seul, sans la carte, ruban branché : 5 V aux bornes du ruban, à l'entrée et à
   l'extrémité. Le ruban peut afficher des couleurs aléatoires, c'est normal sans données.
3. Hors tension, enficher la carte, secteur rebranché : voyant vert, la séquence démarre seule.
4. Pendant l'étape D, au dernier palier : tension à l'extrémité du ruban ≥ 4,5 V ; ruban et bloc
   secteur tièdes, pas brûlants ; aucune LED ne vire au jaune ou au rouge. Si possible, courant
   total mesuré (attendu : environ 3 A).
5. Bouton : appui maintenu, voyant bleu ; relâché, le voyant reprend sa couleur.
6. Débrancher et rebrancher J2 et J3 une fois chacun : tout repart.
7. **Piles seules**, secteur débranché, coupleur branché (S1 fermé) : la lampe démarre, voyant
   orange, la séquence se déroule, le palier blanc s'arrête à 1 A ; tension du rail mesurée entre
   les pôles 1 et 3 de J2 ≥ 4,5 V.
8. **Secteur et piles** : secteur rebranché pendant la séquence, le voyant passe au vert et le
   plafond remonte à 3 A ; courant tiré sur les piles nul (moins de 1 mA, multimètre en série sur
   le + des piles). Secteur débranché à nouveau : la lampe continue sur piles, voyant orange ; un
   bref redémarrage au basculement est acceptable.

Si une LED fantôme s'allume ou si le ruban scintille à l'étape C : vérifier la masse commune, la
longueur du fil de données et le câblage de U1 (1OE à la masse). Si le voyant reste orange sur
secteur : vérifier R3/R4 vers GPIO5. Si les piles débitent alors que le secteur est présent :
vérifier Q1 et R7/R8.

## 12. Livrables

- La carte support assemblée et testée, avec ses étiquettes (J2 « RUBAN » et l'ordre des pôles,
  J3 « BOUTON », J4 « PILES »).
- Le ruban entier préparé, sa fiche vissée.
- Le poussoir câblé sur sa fiche (fils de 50 cm environ, à ajuster avec le client) ; le coupleur
  de piles câblé sur sa fiche XT30, avec S1 s'il est retenu.
- Un schéma ou une photo annotée du câblage **tel que réalisé**, avec les écarts par rapport à ce
  dossier ; les fichiers de conception s'il y a un circuit imprimé.
- La liste des composants réellement utilisés (références, calibre du fusible et du bloc secteur,
  modèle du régulateur).
- Les mesures du §11 : tension en bout de ruban au dernier palier sur secteur, tension du rail sur
  piles, courant sur les piles avec le secteur présent.

Le client règle ensuite dans le logiciel le nombre de LED et les plafonds de courant retenus, puis
installe le firmware définitif.

## 13. Formule A : montage complet (variante non retenue)

Même électronique que la formule B, plus : le boîtier de la carte support avec l'embase jack, le
poussoir et le logement des piles en façade ou au dos, l'applique elle-même et la pose du ruban.
La forme reste à choisir par le client après essais ; proposition de départ pour un disque de
25 cm : cavité de 25 à 30 mm de profondeur ; ruban collé sur la paroi intérieure du rebord, LED
tournées vers le centre, en un seul morceau d'environ 108 LED ; lèvre de 8 à 10 mm devant le
ruban pour qu'on ne voie jamais les LED en direct ; intérieur blanc mat (peinture acrylique mate,
jamais brillant ni miroir) ; diffuseur opale en PMMA ou polycarbonate de 2 à 3 mm, à 20 mm au
moins des LED ; USB-C de la carte atteignable. Alternative rectangulaire (30 × 12 cm, un ruban
sur chaque grand côté) : même électronique, deux morceaux de ruban reliés par trois fils.

## 14. Références

- Bonnes pratiques Adafruit pour les rubans WS2812 (résistance, condensateur, adaptateur de
  niveau) : https://learn.adafruit.com/adafruit-neopixel-uberguide/best-practices
- Fiche technique WS2812B : https://cdn-shop.adafruit.com/datasheets/WS2812B.pdf
- Carte ESP32-C3-DevKit-RUST-1, brochage, schéma et fichiers KiCad :
  https://github.com/esp-rs/esp-rust-board
- Fiche technique SN74AHCT125 : https://www.ti.com/lit/ds/symlink/sn74ahct125.pdf
- Régulateurs Pololu S13V30F5 (5 V, 3 A) et S13V15F5 (5 V, 1,5 A), abaisseurs-élévateurs à
  broche EN : https://www.pololu.com/ (rechercher la référence)
- Borniers débrochables Phoenix Contact, séries MSTB 2,5 (5,08 mm) et MC 1,5 (3,81 mm) :
  https://www.phoenixcontact.com/
- Connecteurs XT30 (Amass) : fiche technique disponible chez tout revendeur de modélisme.
- Schéma KiCad de la carte support : projet `carte-support` joint au dossier (schéma, bibliothèque
  de symboles, empreinte `Rust_Board_Shield`).
