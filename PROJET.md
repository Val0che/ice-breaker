# Brise la glace

**Étape en cours : 1. Un bloc, un piolet, aucun menu.**

**Prochaine action : Valentin joue 5 minutes et répond à une question : ai-je envie de continuer à taper ?**
Tant que la réponse est non, on reste à l'étape 1.

## Lancer le jeu

Ouvrir le projet dans Godot 4.8, puis F5 (sur Mac : Cmd + B). Clic, ou clic maintenu, pour frapper.

## Régler sans toucher au code

Double-clic sur le fichier dans Godot, les chiffres apparaissent à droite.

- `reglages/bloc.tres` : solidité, nombre de pièces, taille, nombre de morceaux, couleur de la glace.
- `reglages/frappe.tres` : cadence, critique, arrêt à l'impact, ralenti, secousses, éclats.

## Décisions prises

- Godot 4.8, rendu Compatibility, export Web sans « threads » (plus simple à héberger sur itch.io).
- Valeurs reprises du prototype : bloc de 12 de vie et 17 pièces (la 3e taille), cadence 0,38 s, critique 7 % à dégâts ×3.
- Le bloc est découpé d'avance en 26 morceaux. Les fissures suivent les vraies cassures.
- Les morceaux tombent en cours de route, avec leurs pièces : on est payé avant la fin.
- Les pièces remplissent une caisse. Elle ne sert à rien pour l'instant et ne remplace pas un compteur.
- Ni énergie, ni objectif, ni carte à cette étape.

## Les scripts

| Fichier | Ce qu'il fait |
|---|---|
| `principal.gd` | Relie la souris, le piolet, le bloc, les effets et les sons. |
| `bloc.gd` | Encaisse les coups, se fissure, perd des morceaux, éclate. |
| `forme_bloc.gd` | Découpe un glaçon en morceaux qui s'emboîtent. |
| `piolet.gd` | Anime le geste : descendre, rester planté, remonter. |
| `modele_piolet.gd` | Sculpte le piolet. |
| `eclats.gd` | Fait voler les éclats, les morceaux et la poudre. |
| `pieces.gd` | Fait jaillir les pièces puis les range dans la caisse. |
| `modele_piece.gd`, `rendu_pieces.gd` | Dessinent une pièce, puis en affichent beaucoup d'un coup. |
| `camera_jeu.gd` | Secoue la caméra et suit un peu la souris. |
| `sons.gd` | Joue les sons avec de petites variations. |
| `decor.gd` | Forme la neige et fait vaciller la lanterne. |
| `qualite_auto.gd` | Baisse la finesse de l'image si l'ordinateur peine. |
| `reglages_bloc.gd`, `reglages_frappe.gd` | Listent les réglages visibles dans l'éditeur. |

`outils/fabrique_sons.py` fabrique les sons. Le jeu n'en a pas besoin pour tourner.

## Exporter pour le Web

Projet > Exporter > Web > Exporter le projet. La première fois, Godot propose de télécharger les modèles d'export.
