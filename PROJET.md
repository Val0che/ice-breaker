# Ice Breaker : Les haches magiques

**La version du neveu de Valentin** (demande du 24 décembre 2026). C'est une copie à part du jeu, sur la branche `claude/project-thread-3ksroe`. **Ne pas la fusionner dans `main`** : le vrai jeu garde ses outils et ses réglages. Elle a sa propre sauvegarde.

Tout ce qui n'est pas dit ici marche comme dans le jeu principal (voir le `PROJET.md` de `main`).

## Lancer le jeu

Ouvrir le projet dans Godot 4.8, puis F5 (sur Mac : Cmd + B). Clic pour frapper, clic maintenu pour enchaîner.

## Ce qui change

| Outil | Prix | Pouvoir |
|---|---|---|
| Hache de glace | départ | Chaque coup coûte 20 % d'énergie en moins. |
| Hache de feu | 200 $ | Le bloc touché prend feu et continue de fondre : 4 morsures de 6. |
| Hache puissante | 500 $ | Double lame, lente, 42 de puissance. |
| Ventilateur bleu brillant | 900 $ | Clic maintenu. Les blocs voisins reçoivent 40 % du souffle. |
| Marteau d'or | 1 500 $ | 48 de puissance, et deux fois plus de pièces dans la glace. |

- Choix de Claude, à régler : les prix, les pouvoirs, le titre « Les haches magiques », et le jeu plus facile que l'original (bois du feu à 120 $ au lieu de 200 $, outils plus forts et moins chers).
- Vérifié avec 8 expéditions d'un robot par outil. Récolte médiane d'une expédition : 410 $ avec la hache de glace, 500 $ avec la hache de feu, 700 $ avec la hache puissante, 830 $ avec le ventilateur, 1 700 $ avec le marteau d'or. Il faut donc environ 5 expéditions pour tout acheter.

## Régler sans toucher au code

- `reglages/outils/` : un fichier par outil. Le groupe « Pouvoirs » contient `brulure`, `souffle` et `butin`.
- `reglages/expedition.tres` : `factures` est le prix du bois.

## Les scripts nouveaux

| Fichier | Ce qu'il fait |
|---|---|
| `modele_hache.gd` | Sculpte les trois haches : une ou deux lames, avec des cristaux ou des flammes. |
| `modele_ventilateur.gd` | Sculpte le ventilateur, fait tourner ses pales et souffler le vent. |
| `modele_marteau_or.gd` | Sculpte le marteau d'or. |
