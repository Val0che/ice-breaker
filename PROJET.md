# Ice Breaker

**Étape en cours : 4. Les 10 étages, toutes les cartes et la météo.** (Étapes 1 à 3 validées par Valentin, la difficulté des étages 1 à 3 le 25 décembre 2026.)

**Prochaine action : Valentin joue la version à 10 étages.** On ne passe pas à l'étape 5 (musique, réglages) avant son accord.

## Lancer le jeu

Ouvrir le projet dans Godot 4.8, puis F5 (sur Mac : Cmd + B). Clic pour frapper, partout. Clic maintenu pour enchaîner sur un bloc. Espace marche aussi.

## Régler sans toucher au code

Double-clic sur le fichier dans Godot, les chiffres apparaissent à droite.

- `reglages/vue.tres` : angle, distance et rotation de la caméra.
- `reglages/outils/` : un fichier par outil. Prix, puissance, critique, rythme, rebond, secousses, éclats, fissures, sons.
- `reglages/cartes/` : un fichier par carte. Valeur, prix, rareté, maximum. Le texte suit la valeur tout seul.
- `reglages/expedition.tres` : prix du bois du feu, cartes proposées, liste des étages.
- `reglages/etages/` : un fichier par étage. Solidité, froid, richesse des blocs, valeur d'une pièce, prix des cartes, chance de météo, aventurier gelé.
- `reglages/aventuriers/` : un fichier par aventurier, plus le cœur du glacier. Vitesse à laquelle la glace se referme, énergie rendue, force, arme.
- `reglages/meteos/` : un fichier par météo. Froid, solidité, lumière, vent.
- `reglages/blocs_speciaux/` : les blocs dorés et maudits. Chance, solidité, valeur, énergie perdue.
- `reglages/manche.tres` : énergie, coût d'un coup, coût d'un coup par terre, froid.
- `reglages/blocs/` : un fichier par taille (petit, moyen, gros, géant). Solidité, pièces, chance d'apparaître, forme, couleur.
- `reglages/banquise.tres` : comment la glace bouge sur l'eau. « Force » règle tout d'un coup, 0 l'arrête.
- `reglages/frappe.tres` : ce qui est commun à tous les outils (ralenti, secousses, éclats).
- `scenes/champ.tscn` : les 10 places où tombent les blocs. On peut les déplacer à la souris.

## Décisions prises

### Étape 4

- **Une expédition compte 10 étages.** Étages 3, 6 et 9 : libérer le chevalier, la magicienne, le montagnard. Étage 10 : briser le cœur du glacier.
- Bois à payer après les étages 3, 6 et 9 : 200, 450 puis 1 200 $. Rien à payer à l'étage 10.
- *À confirmer par Valentin* : rater le cœur du glacier termine l'expédition sans victoire, mais on garde tout l'argent gagné. Et la cagnotte remplace toujours les braises.
- **Les étages 1 à 3 n'ont pas changé**, puisque Valentin a validé leur difficulté. Les 12 nouvelles cartes, les blocs dorés et maudits et la météo n'arrivent qu'à partir de l'étage 4.
- Les aventuriers libérés restent jusqu'à la fin de l'expédition. Ils attendent notre premier coup pour commencer. S'il y a un grand bloc, ils tapent dessus.
- Chevalier : un bloc à la fois. Magicienne : un éclair qui touche 4 blocs, sans bouger. Montagnard : un choc qui touche aussi les blocs voisins. Leur force monte avec la solidité de l'étage.
- Météo (6 fois sur 10 aux étages 4, 5, 7 et 8), annoncée pendant le choix des cartes : blizzard, glace dure, nuit noire, lune maudite.
- Bloc doré : pièces qui valent 3 fois plus. Bloc maudit (violet) : pareil, mais il coûte 5 d'énergie.
- La hausse du prix des cartes (+8 $ par achat) repart à zéro après chaque facture. En échange, les cartes coûtent de 2 fois (étage 4) à 9 fois (étage 10) leur prix de base.
- Deux cartes du prototype adaptées : « Piolet doré » devient « Outil doré » (+1 par tranche de 100 $ en poche), et « Pluie de glace » double la chance des gros blocs, car les places sont fixes.
- **La difficulté et le prix des outils sont validés** par Valentin (25 décembre 2026) : ne plus toucher aux chiffres sans sa demande.
- **La glace montre sa résistance** (demande de Valentin, 25 décembre 2026) : claire et bleu pâle quand elle est tendre, puis plus sombre, en couches, et enfin prise dans la roche. C'est la vraie solidité du bloc (taille, étage, météo, doré ou maudit) : deux blocs qui se ressemblent sont aussi solides. C'est un aspect seulement. Pour le régler : `VIE_TENDRE` et `VIE_DURE` dans `scripts/bloc.gd`. Les grands blocs (aventurier, cœur) restent clairs, pour voir qui est dedans.
- L'archère du pack KayKit n'est pas utilisée : 3 aventuriers suffisent pour 10 étages.
- **Outils plus chers** (demande de Valentin, 25 décembre 2026 : le marteau après 5 ou 6 expéditions) : marteau 1 500 $, piolet 3 000 $, masse 8 000 $, marteau-piqueur 18 000 $. Calculé avec 22 expéditions du robot au maillet : le marteau s'achète après 5 expéditions en médiane, de 2 à 8 selon la chance. Le piolet demande environ 7 expéditions au marteau. Les deux derniers prix sont estimés.
- Mesuré par le robot qui achète toutes les cartes (peu de parties, donc un ordre de grandeur) : maillet, 4 expéditions sur 22 passent l'étage 3 ; marteau, 5 sur 14 ; piolet, 7 sur 7, et 1 victoire ; masse, 2 sur 5 arrivent au cœur, sans victoire. Marteau-piqueur pas remesuré avec les derniers réglages.

### Étape 3

- **Jeu durci** (demande de Valentin, 24 décembre 2026) : en achetant toutes les cartes, il dépassait toujours les 200 $ avec le maillet. Les cartes remboursaient leur prix à chaque fois, donc il n'y avait aucun choix à faire.
  - Les cartes coûtent 18 à 36 $ (avant : 12 à 24 $), et chaque carte payée ajoute 8 $ au prix des suivantes (`hausse_par_achat` dans `reglages/expedition.tres`). La première reste gratuite.
  - La glace est plus solide : +10 % à l'étage 2, +20 % à l'étage 3 (`solidite` dans `reglages/etages/`).
  - Le bois reste à 200 $ pour tous les outils, et les effets des cartes ne changent pas : les combos s'emballent toujours.
  - Mesuré par un robot qui achète tout ce qu'il peut : au maillet, bois payé 6 fois sur 32 (avant : 52 fois sur 60). Au marteau : 15 fois sur 32. Sans rien acheter au maillet : presque jamais.
- **On ne voit plus combien de coups demande un bloc, ni combien il rapporte** (demande de Valentin, 24 décembre 2026). Il faut juger à la taille, aux fissures et aux pièces dans la glace.
- **Le jeu s'appelle « Ice Breaker »** (décision de Valentin, 23 décembre 2026 ; avant, « Brise la glace »). Godot range la sauvegarde dans un dossier au nom du jeu : au premier lancement, `sauvegarde.gd` reprend celle de l'ancien nom.

- **Un écran d'accueil et une page magasin** (demande de Valentin, 23 décembre 2026). Le jeu s'ouvre sur l'accueil : Jouer, Magasin d'outils, Recommencer à zéro (s'il y a quelque chose à effacer), Quitter (sauf dans un navigateur). « Jouer » part tout de suite avec l'outil en main. Après une expédition, on arrive au magasin.
- Pas de bouton « Options » : les réglages et la musique viennent à l'étape 5, et un bouton ne doit jamais mener à rien.
- Au magasin, les outils sont accrochés au mur en 3D. Cliquer un outil qu'on a déjà le prend en main ; cliquer un autre le montre de près, avec son prix. Ses chiffres sont verts s'ils sont meilleurs que ceux de l'outil en main, rouges sinon. Les pièces sur le comptoir suivent la cagnotte (une pièce pour 20 $).
- **Échap ouvre un menu pendant l'expédition** (demande de Valentin, 23 décembre 2026) : Reprendre, Retour à l'accueil, Quitter le jeu (sauf dans un navigateur). Tout s'arrête, même le froid. Partir arrête l'expédition, et l'argent déjà gagné va dans la cagnotte, comme quand on perd.
- **Le pointeur est caché pendant qu'on tape** (demande de Valentin, 23 décembre 2026), sans repère à la place. Il revient sur le bouton « Menu » et dans tous les menus.
- Pour recadrer l'accueil : déplacer la caméra `VueAccueil` dans `scenes/principal.tscn`.

- **Une seule lignée d'outils, du plus léger au plus impressionnant** (décision de Valentin, 23 décembre 2026). Elle remplace les 3 piolets : maillet en caoutchouc (départ), marteau (200 $), piolet (500 $), masse (1 200 $), marteau-piqueur (3 000 $). Les prix sont un point de départ. Chaque outil a son modèle, son rythme, son impact et son son.
- Les 5 outils sont faits. Puissance et secondes entre deux coups : maillet 8 (0,38), marteau 11 (0,5), piolet 16 (0,45, critiques fréquents), masse 34 (0,85), marteau-piqueur 14 (0,12, chaque coup coûte 4 fois moins d'énergie : réglage « effort »).
- Vérification courte (12 à 26 parties du robot par outil), argent en poche au moment de payer le bois, en médiane : maillet 173 $, marteau 291 $, piolet 649 $, masse 788 $, marteau-piqueur 1 294 $. À partir du piolet, un bois à 200 $ ne menace plus : ce sera le rôle des factures suivantes, à l'étape 4.
- **Les manches ont des proportions réalistes** (demande de Valentin, 23 décembre 2026) : fins, et 2 à 3 fois plus longs que la tête. Les sons du maillet et du marteau sont validés, ne plus y toucher.
- Les anciens piolets achetés sont remboursés dans la cagnotte au premier lancement (`REPRIS` dans `sauvegarde.gd`).
- **La banquise bouge très légèrement, et les blocs voisins ne sautent pas** (décision de Valentin, 23 décembre 2026). Un mouvement plus fort, avec sursaut des blocs, a été essayé : il donne le mal de mer. Ne pas y revenir.
- **Le maillet fait un choc mat et discret** (23 décembre 2026) : le « boing » du premier essai devenait insupportable à la longue. Un son de coup doit rester court, sans note qui dure.

- **Magasin d'outils au début du jeu** (demande de Valentin, 23 décembre 2026) : on commence avec un vieux piolet faible et on en achète de meilleurs.
- *À confirmer par Valentin* : tout l'argent gagné dans une expédition, même ratée ou dépensé en cartes, va aussi dans une cagnotte gardée d'une partie à l'autre. Elle remplace les braises du brief. L'argent en poche repart à 0.
- Les solidités sont en dizaines (petit 20, moyen 50, gros 120, géant 300) pour avoir des piolets de force intermédiaire : 8, 11 et 20. À l'étape 2, le piolet valait 10.
- Le vieux piolet garde les mêmes sons, secousses et cadence. Il demande 3, 7 et 15 coups au lieu de 2, 5 et 12. L'énergie passe de 31 à 34 pour que les gros blocs restent permis.
- Les blocs géants n'apparaissent qu'avec assez de puissance : piolet de givre, ou cartes.
- Facture de bois après la 3e manche. La rater arrête l'expédition.
- **Le bois a un seul prix, le même pour tous les piolets** (décision de Valentin, 23 décembre 2026). Le faire payer plus cher avec un meilleur piolet « ne fait pas de sens ». Un meilleur piolet rend donc l'expédition plus facile : c'est la récompense de l'achat.
- Prix : 200 $, après « un peu trop facile » à 110 $. Confirmé par Valentin le 23 décembre 2026, après l'avoir atteint avec Réaction et Bouillotte. Il finissait avant autour de 150 $ avec le vieux piolet.
- La difficulté viendra des factures suivantes, de plus en plus chères, quand l'expédition sera plus longue (étape 4).
- **Pour durcir ou adoucir** : `factures` dans `reglages/expedition.tres`.
- Le chevalier est un pari. Le viser prend presque toute l'énergie, mais il rend 10 d'énergie, lâche des pièces et frappe avec nous jusqu'à la fin de la manche.
- Après 12 secondes, le froid mord de plus en plus fort. Sans ça, Réaction + Soupe chaude donnait des manches de 2 minutes.
- **Un feu de bois remplace la lanterne** (idée de Valentin, 23 décembre 2026), puisqu'on paie le bois. Ses flammes baissent avec l'énergie jusqu'aux braises, et il s'éteint si la facture n'est pas payée.
- **L'argent est toujours visible, en haut à droite** (demande de Valentin, 23 décembre 2026) : en poche sur le prix du bois (« 64 / 200 $ »), et la cagnotte à part, en bleu avec un coffre.
- La sauvegarde (cagnotte, piolets, record) arrive dès maintenant, car le magasin n'a pas de sens sans elle.
- **Une carte seule aide un peu, c'est la combinaison qui devient forte.** Valentin (23 décembre 2026) trouvait que les premières cartes rendaient le jeu trop facile. Une seule carte prise après l'étage 1 rapportait de 10 à 80 $ de plus sur les étages 2 et 3 (70 $ sans carte) ; c'est maintenant de 13 à 52 $. Baissées : Gros bras (ancien « Piolet lourd ») 4 → 2, Acharnement 2 → 1 (et 5 coups au plus au lieu de 8), Réaction 15 → 12. Montées : Œil d'expert 25 → 50 %, Coup précis 15 → 20 %, Bouillotte 6 → 8, Tison 2 → 3. Soupe chaude 1 → 2 par bloc.
- **Soupe chaude et Réaction : un seul exemplaire de chacune** (accord de Valentin, 23 décembre 2026). Soupe chaude était trop faible à 1. Mais deux Réactions avec Soupe chaude rapportaient environ 500 $ en deux étages.
- Avec une seule carte, le robot ne paie presque jamais le bois au vieux piolet : il faut en combiner plusieurs.
- **La banquise flotte** (idée de Valentin, 23 décembre 2026) : la mer entoure la glace. Quand un bloc casse, elle s'enfonce et penche de ce côté, puis se balance et se calme en 3 secondes environ. Un gros bloc la penche de 2 degrés, un petit à peine. Tout ce qui est posé dessus est rangé sous `Banquise` dans `principal.tscn`.
- **« Recommencer à zéro »**, à l'accueil, efface la cagnotte, les piolets et le record, après une confirmation. Le bouton n'apparaît que s'il y a quelque chose à effacer.
- Mesuré par un robot qui vise le chevalier 7 fois sur 10, à 200 $. Vieux piolet : bois payé 101 fois sur 300, que les cartes soient prises au hasard ou les plus fortes d'abord. Acier : 58 fois sur 60, juste avant le dernier réglage de deux cartes. L'acier est passé de 13 à 11 de puissance, car à 13 il gagnait 22 fois sur 22.

### Étape 2

- Valeurs du prototype : 31 d'énergie, 1 par coup, 0,4 par seconde de froid. Blocs : 2 coups / 2 $, 5 / 6 $, 12 / 17 $, 30 / 50 $.
- Le gros bloc est exactement celui de l'étape 1.
- Le géant existe mais n'apparaît pas encore : il demanderait 30 coups, soit plus de 45 % de l'énergie.
- Le froid ne commence qu'au premier coup.
- Une pièce compte quand elle tombe dans la caisse. À 0 d'énergie, on attend les dernières pièces avant le résultat.
- Il y a toujours au moins un gros bloc au départ.
- Le feu faiblit et le givre gagne l'écran quand l'énergie baisse.
- **Plus d'objectif en $** (décision de Valentin, 23 décembre 2026, qui remplace les objectifs du brief). Seule l'énergie termine la manche ; on ne peut pas la perdre.
- **Pour l'étape 3 : la facture de bois du feu** (décision de Valentin, 23 décembre 2026). Toutes les 3 manches, il faut payer le bois, de plus en plus cher. Si on ne peut pas, l'expédition s'arrête. Il faut donc choisir entre acheter des cartes et garder de quoi payer. Rater un aventurier ne fait plus perdre : on continue sans lui. Cette facture remplace les objectifs par étage.
- **Vue de 3/4** (demande de Valentin, 23 décembre 2026) : caméra à 42°, entre la première vue (22°) et la vue aérienne (60°) essayée le même jour, qu'il a trouvée bizarre. 10 places de blocs.
- **On peut taper par terre** (demande de Valentin, 23 décembre 2026) : le coup coûte 1 d'énergie et ne rapporte rien, pour que viser compte. Par terre, un clic donne un seul coup. Le clic maintenu ne tape que les blocs, sinon il viderait l'énergie dès qu'un bloc casse.
- **Le piolet garde toujours la même orientation** (demande de Valentin, 23 décembre 2026). Il est dessiné devant la glace, donc sa pointe ne disparaît jamais. Pour l'orienter autrement : `DESSUS` et `MANCHE` dans `piolet.gd`.
- La glace a moins de neige dessus pour qu'on voie les pièces, et le lac est lisse pour que les blocs ressortent.
- La finesse de l'image ne descend plus sous 70 %, et remonte quand l'ordinateur suit.
- Le défi d'une manche est de battre son record.
- Le record s'efface quand on ferme le jeu : la sauvegarde est à l'étape 5.
- Mesuré sur 75 manches jouées par un robot : une manche dure 10 s et rapporte 28 à 43 $. En médiane, 38 $ en visant les gros blocs, 33 $ en visant les petits.

### Étape 1

- Godot 4.8, rendu Compatibility, export Web sans « threads » (plus simple à héberger sur itch.io).
- Valeurs reprises du prototype : bloc de 12 de vie et 17 pièces (la 3e taille), cadence 0,38 s, critique 7 % à dégâts ×3.
- Le bloc est découpé d'avance en 26 morceaux. Les fissures suivent les vraies cassures.
- Les morceaux tombent en cours de route, avec leurs pièces : on est payé avant la fin.
- Les pièces remplissent une caisse.

## Les scripts

| Fichier | Ce qu'il fait |
|---|---|
| `principal.gd` | Enchaîne accueil, magasin, manches et cartes, et relie la souris, le piolet, les blocs, les effets et les sons. |
| `expedition.gd` | Tient l'étage, la météo, l'argent, la facture, l'équipe et les cartes, et calcule ce qu'elles changent. |
| `sauvegarde.gd` | Garde la cagnotte, les outils et le record d'une partie à l'autre. |
| `panneau.gd` | Ce que les écrans entre deux manches ont en commun : apparaître, puis accepter les clics. |
| `accueil.gd` | L'écran d'accueil : le titre et le menu. |
| `magasin.gd` | La page du magasin : choisir un outil, l'acheter, partir. |
| `atelier.gd` | La boutique en 3D : les outils au mur et les pièces sur le comptoir. |
| `etiquette_outil.gd`, `fiche_outil.gd` | L'étiquette de prix d'un outil, et la fiche avec ses qualités. |
| `pause.gd` | Le menu en jeu, avec Échap. |
| `voile.gd` | Le fondu au noir quand on change de lieu. |
| `choix_cartes.gd`, `fiche_carte.gd` | Le choix entre deux étages, et une carte à l'écran. |
| `icone_carte.gd` | Dessine le symbole de chaque carte. |
| `bilan.gd` | La fin de l'expédition : victoire ou non, équipe, cagnotte. |
| `aventurier.gd` | Un aventurier : figé dans la glace, puis libre. Il frappe avec son arme. |
| `equipe.gd` | Réunit les aventuriers libérés, et celui qui est encore gelé. |
| `eclair.gd` | Dessine l'éclair de la magicienne. |
| `coeur.gd` | Fait battre le cœur du glacier. |
| `manche.gd` | Tient les règles d'une manche : énergie, froid, fin. |
| `champ.gd` | Choisit la taille des blocs, les fait tomber et trouve celui qu'on vise. |
| `banquise.gd` | Fait pencher et flotter la plaque de glace, avec tout ce qui est posé dessus. |
| `emplacement.gd` | Marque une place où un bloc peut tomber. |
| `bourse.gd` | Le panneau d'argent, visible sur tous les écrans. |
| `affichage.gd` | Écrit le but, l'énergie, les cartes et les mots qui s'envolent. |
| `bloc.gd` | Encaisse les coups, se fissure, perd des morceaux, éclate. Le bloc du chevalier se referme si on arrête. |
| `forme_bloc.gd` | Découpe un glaçon en morceaux qui s'emboîtent. |
| `outil_tenu.gd` | Anime le geste de l'outil en main : descendre, toucher, remonter ou rebondir. |
| `modele_outil.gd` | La base des modèles d'outils : sculpter une forme, et écraser une tête molle. |
| `modele_maillet.gd`, `modele_marteau.gd`, `modele_piolet.gd`, `modele_masse.gd`, `modele_marteau_piqueur.gd` | Sculptent chacun leur outil. |
| `eclats.gd` | Fait voler les éclats, les morceaux et la poudre. |
| `pieces.gd` | Fait jaillir les pièces puis les range dans la caisse. |
| `modele_piece.gd`, `rendu_pieces.gd` | Dessinent une pièce, puis en affichent beaucoup d'un coup. |
| `camera_jeu.gd` | Place la caméra selon les réglages, la fait glisser depuis l'accueil, la secoue et suit un peu la souris. |
| `sons.gd` | Joue les sons avec de petites variations. |
| `decor.gd` | Forme la neige, trouve où l'on tape par terre, y laisse une marque, et fait faiblir le feu avec l'énergie. |
| `feu.gd` | Le feu de bois : flammes, braises, étincelles et crépitement. |
| `qualite_auto.gd` | Baisse la finesse de l'image si l'ordinateur peine, et la remonte ensuite. |
| `reglages_expedition.gd`, `reglages_etage.gd`, `reglages_carte.gd`, `reglages_meteo.gd`, `reglages_special.gd`, `reglages_outil.gd`, `reglages_aventurier.gd`, `reglages_manche.gd`, `reglages_bloc.gd`, `reglages_frappe.gd`, `reglages_vue.gd`, `reglages_banquise.gd` | Listent les réglages visibles dans l'éditeur. |

`outils/fabrique_sons.py` fabrique les sons. `outils/allege_personnage.py` retire d'un personnage KayKit les animations inutiles. Le jeu n'a besoin d'aucun des deux pour tourner.

## Exporter pour le Web

Projet > Exporter > Web > Exporter le projet. La première fois, Godot propose de télécharger les modèles d'export.
