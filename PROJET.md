# Brise la glace

**Étape en cours : 2. Une manche complète.** (Étape 1 validée par Valentin le 23 décembre 2026.)

**Prochaine action : Valentin joue une dizaine de manches et répond : est-ce que je relance de moi-même ?**
On ne passe pas à l'étape 3 (cartes, expédition, aventurier) avant son accord.

## Lancer le jeu

Ouvrir le projet dans Godot 4.8, puis F5 (sur Mac : Cmd + B). Clic pour frapper, partout. Clic maintenu pour enchaîner sur un bloc. Espace marche aussi.

## Régler sans toucher au code

Double-clic sur le fichier dans Godot, les chiffres apparaissent à droite.

- `reglages/vue.tres` : angle, distance et rotation de la caméra.
- `reglages/manche.tres` : énergie, coût d'un coup, coût d'un coup par terre, froid.
- `reglages/blocs/` : un fichier par taille (petit, moyen, gros, géant). Solidité, pièces, chance d'apparaître, forme, couleur.
- `reglages/frappe.tres` : cadence, critique, arrêt à l'impact, ralenti, secousses, éclats.
- `scenes/champ.tscn` : les 10 places où tombent les blocs. On peut les déplacer à la souris.

## Décisions prises

### Étape 2

- Valeurs du prototype : 31 d'énergie, 1 par coup, 0,4 par seconde de froid. Blocs : 2 coups / 2 $, 5 / 6 $, 12 / 17 $, 30 / 50 $.
- Le gros bloc est exactement celui de l'étape 1.
- Le géant existe mais n'apparaît pas encore : il demanderait 30 coups, soit plus de 45 % de l'énergie.
- Le froid ne commence qu'au premier coup.
- Une pièce compte quand elle tombe dans la caisse. À 0 d'énergie, on attend les dernières pièces avant le résultat.
- Il y a toujours au moins un gros bloc au départ.
- La lanterne faiblit et le givre gagne l'écran quand l'énergie baisse.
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
| `principal.gd` | Relie la souris, le piolet, les blocs, la manche, les effets et les sons. |
| `manche.gd` | Tient les règles : énergie, pièces, record, fin. |
| `champ.gd` | Choisit la taille des blocs, les fait tomber et trouve celui qu'on vise. |
| `emplacement.gd` | Marque une place où un bloc peut tomber. |
| `affichage.gd` | Écrit les pièces, l'énergie, le bloc visé et le résultat. |
| `bloc.gd` | Encaisse les coups, se fissure, perd des morceaux, éclate. |
| `forme_bloc.gd` | Découpe un glaçon en morceaux qui s'emboîtent. |
| `piolet.gd` | Anime le geste : descendre, rester planté, remonter. |
| `modele_piolet.gd` | Sculpte le piolet. |
| `eclats.gd` | Fait voler les éclats, les morceaux et la poudre. |
| `pieces.gd` | Fait jaillir les pièces puis les range dans la caisse. |
| `modele_piece.gd`, `rendu_pieces.gd` | Dessinent une pièce, puis en affichent beaucoup d'un coup. |
| `camera_jeu.gd` | Place la caméra selon les réglages, la secoue et suit un peu la souris. |
| `sons.gd` | Joue les sons avec de petites variations. |
| `decor.gd` | Forme la neige, trouve où l'on tape par terre, y laisse une marque, et fait faiblir la lanterne avec l'énergie. |
| `qualite_auto.gd` | Baisse la finesse de l'image si l'ordinateur peine, et la remonte ensuite. |
| `reglages_manche.gd`, `reglages_bloc.gd`, `reglages_frappe.gd`, `reglages_vue.gd` | Listent les réglages visibles dans l'éditeur. |

`outils/fabrique_sons.py` fabrique les sons. Le jeu n'en a pas besoin pour tourner.

## Exporter pour le Web

Projet > Exporter > Web > Exporter le projet. La première fois, Godot propose de télécharger les modèles d'export.
