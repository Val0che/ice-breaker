extends Node3D
## Le chef d'orchestre : il enchaîne accueil, magasin, manches et cartes, et relie la souris, l'outil, les blocs, les effets et les sons.

const ATTENTE_RESULTAT_MAX: float = 4.0  ## Au cas où une pièce traînerait en route.
const DUREE_GLISSE: float = 1.1  ## De l'accueil au jeu, en secondes.
const CAP_ACCUEIL: float = 0.55  ## Le chevalier de l'accueil regarde vers la caméra.

@export var frappe: ReglagesFrappe

var _bouton_tenu: bool = false
var _coup_en_attente: bool = false
var _clic_au_sol: bool = false
var _frappe_un_bloc: bool = false
var _souris := Vector2.ZERO
var _fin_ralenti: int = 0
var _fin_arret: int = 0
var _attente_resultat: float = -1.0
var _dernier_bloc: Bloc
var _affilee: int = 0  ## Coups de suite sur le même bloc.
var _a_verser: bool = false  ## L'argent de la manche n'est pas encore dans la cagnotte.
var _chaine: int = 0  ## Blocs cassés par la réaction en cours.
var _fin_chaine: int = 0

@onready var _banquise: Banquise = $Banquise
@onready var _champ: Champ = $Banquise/Champ
@onready var _manche: Manche = $Manche
@onready var _affichage: Affichage = $Affichage
@onready var _decor: Decor = $Banquise/Decor
@onready var _outil: OutilTenu = $OutilTenu
@onready var _camera: CameraJeu = $Camera
@onready var _eclats: Eclats = $Banquise/Effets
@onready var _aventurier: Aventurier = $Banquise/Aventurier
@onready var _expedition: Expedition = $Expedition
@onready var _sauvegarde: Sauvegarde = $Sauvegarde
@onready var _accueil: Accueil = $Accueil
@onready var _vue_accueil: Camera3D = $VueAccueil
@onready var _magasin: Magasin = $Magasin
@onready var _eau: Node3D = $Eau
@onready var _voile: Voile = $Voile
@onready var _pause: Pause = $Pause
@onready var _choix: ChoixCartes = $ChoixCartes
@onready var _bilan: Bilan = $Bilan
@onready var _bourse: Bourse = $Bourse
@onready var _pieces: Pieces = $Banquise/PiecesLibres
@onready var _sons: Sons = $Sons


func _ready() -> void:
	_souris = get_viewport().get_visible_rect().size * Vector2(0.52, 0.5)
	_outil.impact.connect(_sur_impact)
	for bloc: Bloc in _champ.tous():
		bloc.morceau_detache.connect(_sur_morceau.bind(bloc))
		bloc.pieces_liberees.connect(_sur_pieces.bind(bloc))
		bloc.pose_au_sol.connect(_sur_bloc_pose.bind(bloc))
		bloc.casse.connect(_sur_casse.bind(bloc))
	_pieces.piece_tinte.connect(func(_p: Vector3) -> void: _sons.piece_tinte())
	_pieces.piece_rangee.connect(_sur_piece_rangee)
	_manche.plus_d_energie.connect(_sur_plus_d_energie)
	_aventurier.frappe.connect(_sur_coup_allie)
	_accueil.jouer.connect(_partir)
	_accueil.magasin.connect(_voile.passer.bind(_aller_au_magasin))
	_accueil.tout_efface.connect(_sur_achat)
	_magasin.partir.connect(_voile.passer.bind(_partir))
	_magasin.retour.connect(_voile.passer.bind(_aller_a_l_accueil))
	_magasin.achat.connect(_sur_achat)
	_choix.carte_prise.connect(_sur_carte_prise)
	_choix.continuer.connect(_etage_suivant)
	_bilan.continuer.connect(_voile.passer.bind(_aller_au_magasin))
	_pause.ouverte.connect(func() -> void:
		_bouton_tenu = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE)
	_pause.accueil.connect(_voile.passer.bind(_abandonner.bind(_aller_a_l_accueil)))
	_pause.quitter.connect(_abandonner.bind(get_tree().quit))
	_aller_a_l_accueil()


## On s'en va en pleine expédition : on garde l'argent déjà gagné, comme quand on perd.
func _abandonner(ensuite: Callable) -> void:
	if _a_verser:
		var en_route: int = _pieces.en_vol()  # celles qui n'ont pas encore atteint la caisse
		_expedition.gagner(en_route)
		_sauvegarde.verser(_manche.pieces + en_route)
		_a_verser = false
	_sauvegarde.noter_record(_expedition.recolte)
	ensuite.call()


## Range tout ce qui reste d'une manche.
func _ranger() -> void:
	_pause.permise = false
	_attente_resultat = -1.0
	_accueil.fermer()
	_magasin.fermer()
	_bilan.fermer()
	_affichage.cacher()
	_champ.vider()
	_aventurier.partir()
	_pieces.vider_caisse()
	_outil.hide()
	_decor.chaleur = 1.0


## Le chevalier attend dans la glace, près du feu, derrière le menu.
func _aller_a_l_accueil() -> void:
	_ranger()
	_montrer_banquise(true)
	var captif: ReglagesAventurier = _expedition.reglages.etages[-1].captif
	_champ.exposer(captif, CAP_ACCUEIL)
	_aventurier.geler(captif)
	_camera.aller(_vue_accueil.global_transform, _vue_accueil.fov)
	_accueil.ouvrir(0.0)  # personne ne tape encore : le menu répond tout de suite
	_bourse.au_magasin(_sauvegarde.cagnotte)


func _aller_au_magasin() -> void:
	_ranger()
	_montrer_banquise(false)
	_magasin.ouvrir()
	_bourse.au_magasin(_sauvegarde.cagnotte)


## Au magasin, on est à l'intérieur : inutile de dessiner la banquise.
func _montrer_banquise(oui: bool) -> void:
	_banquise.visible = oui
	_eau.visible = oui
	if oui:
		_camera.make_current()


func _sur_achat() -> void:
	_sons.achat()
	_bourse.montrer_cagnotte(_sauvegarde.cagnotte)


func _sur_carte_prise() -> void:
	_sons.carte_prise()
	_bourse.montrer_poche(_expedition, _expedition.manches_avant_facture() - 1)


## Depuis l'accueil, la caméra glisse jusqu'à sa place. Depuis le magasin, elle y est déjà.
func _partir() -> void:
	var depuis_accueil: bool = _accueil.visible
	_ranger()
	_montrer_banquise(true)
	_camera.aller_au_jeu(DUREE_GLISSE if depuis_accueil else 0.0)
	if depuis_accueil:
		# Le grand bloc disparaît dans un nuage de neige.
		var centre: Vector3 = _champ.captif.global_position + Vector3.UP * 1.1
		for cote: Vector3 in [Vector3.UP, Vector3(-0.8, 0.2, 0.6), Vector3(0.8, 0.2, 0.6)]:
			_eclats.poudre(centre + cote * 0.5, cote, 3.0)
		_sons.arrivee_bloc(0.8)
		await get_tree().create_timer(DUREE_GLISSE * 0.85).timeout
	_expedition.commencer(_magasin.outil_en_main())
	_outil.prendre(_expedition.outil)
	_commencer_manche()


func _etage_suivant() -> void:
	_choix.fermer()
	_expedition.numero += 1
	_commencer_manche()


func _commencer_manche() -> void:
	_attente_resultat = -1.0
	_coup_en_attente = false
	_bouton_tenu = false
	_dernier_bloc = null
	_affilee = 0
	_outil.show()
	_decor.chaleur = 1.0
	_a_verser = true
	_pause.permise = true
	_manche.preparer(_expedition.energie_max())
	_affichage.debut(_expedition)
	_bourse.montrer_poche(_expedition, _expedition.manches_avant_facture())
	_champ.remplir()
	if _expedition.etage().captif != null:
		_aventurier.geler(_expedition.etage().captif)
	else:
		_aventurier.partir()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_souris = (event as InputEventMouse).position
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_appuyer(event.is_pressed())
	elif event.is_action("ui_accept") and not event.is_echo():
		_appuyer(event.is_pressed())


func _appuyer(enfonce: bool) -> void:
	_bouton_tenu = enfonce
	if enfonce:
		_coup_en_attente = true
		_clic_au_sol = not _viser().has("bloc")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_bouton_tenu = false


## Pendant qu'on tape, l'outil suffit pour viser. Le pointeur revient dès qu'il y a quelque chose à cliquer.
func _regler_pointeur() -> void:
	var on_tape: bool = _pause.permise and not _choix.visible and not _bilan.visible and not _pause.bouton_survole()
	var mode: Input.MouseMode = Input.MOUSE_MODE_HIDDEN if on_tape else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


func _process(delta: float) -> void:
	_regler_temps()
	_regler_pointeur()
	var visee: Dictionary = _viser() if _manche.peut_frapper() else {}
	if visee.is_empty():
		_coup_en_attente = false
		_affichage.cacher_bloc_vise()
	else:
		var sur_bloc: bool = visee.has("bloc")
		_outil.viser(visee["point"])
		if sur_bloc:
			_montrer_bloc_vise(visee["bloc"])
		else:
			_affichage.cacher_bloc_vise()
			# Par terre, un clic donne un seul coup. Sinon, garder le bouton enfoncé
			# viderait l'énergie dans le vide dès qu'un bloc casse.
			_coup_en_attente = _coup_en_attente and _clic_au_sol
		if (_coup_en_attente or (_bouton_tenu and sur_bloc)) and _outil.frapper():
			_coup_en_attente = false
			_frappe_un_bloc = sur_bloc
			_sons.souffle_outil(_expedition.outil.cadence)
	if _manche.peut_frapper():
		_affichage.montrer_energie(_manche.energie, _manche.part_energie())
		_decor.chaleur = _manche.part_energie()
		if _aventurier.est_gele():
			_affichage.montrer_captif(_champ.captif)
	if _manche.peut_frapper():
		for bloc: Bloc in _champ.tous():
			bloc.bruler(delta)
	_attendre_resultat(delta)


## Le bloc sous la souris, sinon le sol.
func _viser() -> Dictionary:
	var origine: Vector3 = _camera.project_ray_origin(_souris)
	var direction: Vector3 = _camera.project_ray_normal(_souris)
	var bloc: Dictionary = _champ.viser(origine, direction)
	return bloc if not bloc.is_empty() else _decor.viser_sol(origine, direction)


func _montrer_bloc_vise(bloc: Bloc) -> void:
	_affichage.montrer_bloc_vise(_souris, ceili(bloc.vie / _expedition.puissance()), bloc.pieces_restantes())


func _sur_impact() -> void:
	var visee: Dictionary = _viser()
	if visee.is_empty() or not _manche.peut_frapper():
		return
	if not visee.has("bloc"):
		_taper_le_sol(visee["point"], visee["neige"])
		return
	var bloc: Bloc = visee["bloc"]
	var point: Vector3 = visee["point"]
	var normale: Vector3 = visee["normale"]
	_affilee = _affilee + 1 if bloc == _dernier_bloc else 0
	_dernier_bloc = bloc
	var critique: bool = randf() < _expedition.critique()
	var degats: float = _expedition.puissance_coup(_affilee) * (frappe.multiplicateur_critique if critique else 1)
	var force: float = 1.6 if critique else 1.0
	var sens := Vector3(-0.55, 0.0, -0.8)
	var outil: ReglagesOutil = _expedition.outil
	_sons.coup(bloc.usure(), critique, bloc.reglages.ampleur(), outil.sons)
	_eclats.gerbe(point, normale, roundi(frappe.eclats_par_coup * force * outil.eclats), force)
	# Un outil très rapide fait un petit effet à chaque coup, sinon l'image clignote.
	var doux: float = clampf(outil.cadence / 0.38, 0.0, 1.0)
	_eclats.poudre(point, normale, force * doux)
	_eclats.flash(point + normale * 0.35, 1.6 * force * doux * doux, outil.couleur)
	_eclats.etincelles(point, normale, outil.etincelles, outil.couleur, force)
	_camera.secouer(0.42 * force * frappe.secousse * outil.secousse, sens)
	_outil.secouer(force * doux)
	_arreter_temps(outil.arret_impact * force)
	if critique:
		_sur_critique(point)
	bloc.encaisser(point, degats, sens, frappe.multiplicateur_critique if critique else 1, outil.tremblement, outil.fissures)
	if outil.brulure > 0.0:
		bloc.enflammer(outil.brulure, outil.brulure_fois)
	if outil.souffle > 0.0:
		_souffler_autour(bloc, point, degats * outil.souffle)
	_manche.coup_porte(false, outil.effort)


## Le vent du ventilateur use aussi les blocs d'à côté, sans bruit ni secousse.
func _souffler_autour(bloc: Bloc, point: Vector3, degats: float) -> void:
	for b: Bloc in _champ.voisins(bloc, _expedition.reglages.rayon_reaction):
		var milieu: Vector3 = b.global_position + Vector3.UP * b.reglages.taille.y * 0.5
		var sens: Vector3 = ((milieu - point) * Vector3(1, 0, 1)).normalized()
		b.encaisser(milieu - sens * b.reglages.taille.x * 0.4, degats, sens, 1, 0.2, 0.3)


func _sur_critique(point: Vector3) -> void:
	var rendu: float = _expedition.total(ReglagesCarte.Effet.TISON) * _expedition.outil.effort
	_manche.rendre_energie(rendu)
	_flotter("Critique !" if rendu < 1.0 else "Critique ! +%d énergie" % roundi(rendu), point, Affichage.CHAUD, 32)


func _flotter(texte: String, point: Vector3, couleur: Color, taille: int) -> void:
	_affichage.flotter(texte, _camera.unproject_position(point), couleur, taille)


## L'aventurier frappe avec nous. Ses coups ne coûtent pas d'énergie.
func _sur_coup_allie(bloc: Bloc) -> void:
	if _manche.peut_frapper():
		_frapper_de_loin(bloc, _aventurier.global_position + Vector3.UP * 0.8, _expedition.etage().captif.puissance)


## Un coup qui ne vient pas de l'outil : allié ou réaction en chaîne.
func _frapper_de_loin(bloc: Bloc, depuis: Vector3, degats: float) -> void:
	if not bloc.actif:
		return
	var milieu: Vector3 = bloc.global_position + Vector3.UP * bloc.reglages.taille.y * 0.55
	var sens: Vector3 = ((milieu - depuis) * Vector3(1, 0, 1)).normalized()
	var point: Vector3 = milieu - sens * bloc.reglages.taille.x * 0.4
	_sons.coup(bloc.usure(), false, bloc.reglages.ampleur())
	_eclats.gerbe(point, -sens, frappe.eclats_par_coup, 1.0)
	_camera.secouer(0.2 * frappe.secousse, sens)
	bloc.encaisser(point, degats, sens)


func _taper_le_sol(point: Vector3, neige: bool) -> void:
	_sons.coup_sol(neige, _expedition.outil.sons)
	_eclats.poudre(point, Vector3.UP, 1.3 if neige else 0.7)
	if not neige:
		_eclats.gerbe(point, Vector3.UP, roundi(frappe.eclats_par_coup * 0.6), 0.8)
		_decor.marquer(point)
	_camera.secouer(0.25 * frappe.secousse * _expedition.outil.secousse, Vector3(0.0, -0.8, 0.0))
	_outil.secouer(0.6)
	# Si la souris a glissé d'un bloc pendant le geste, ce coup raté est offert.
	if not _frappe_un_bloc:
		_manche.coup_porte(true, _expedition.outil.effort)


func _sur_morceau(maillage: ArrayMesh, points: PackedVector3Array, ou: Transform3D, final: bool, bloc: Bloc) -> void:
	var pied: Vector3 = bloc.global_position
	var ampleur: float = bloc.reglages.ampleur()
	var origine: Vector3 = pied + Vector3(0.0, 0.6 * ampleur, 0.0) if final else Vector3(pied.x, ou.origin.y - 0.1, pied.z - 0.2)
	_eclats.morceau(maillage, points, ou, origine, (3.4 if final else 1.9) * lerpf(0.75, 1.0, ampleur))
	if not final:
		_sons.morceau()
		_eclats.gerbe(ou.origin, ((ou.origin - pied) * Vector3(1, 0, 1)).normalized(), 10, 0.8, 1.2)


func _sur_pieces(positions: PackedVector3Array, bloc: Bloc) -> void:
	_pieces.jaillir(positions, bloc.global_position, 1.0 if bloc.actif else 1.5)


## Plus le bloc est gros, plus sa casse est spectaculaire.
func _sur_casse(centre: Vector3, bloc: Bloc) -> void:
	var a: float = bloc.reglages.ampleur()
	_sons.casse(a)
	_eclats.gerbe(centre, Vector3.UP, roundi(110 * a * a), 1.45 * lerpf(0.7, 1.0, a), 1.5 * a)
	_eclats.poudre(centre, Vector3.UP, 2.4 * a)
	_eclats.poudre(centre + Vector3(0.2, -0.4, 0.3) * a, Vector3.BACK, 2.0 * a)
	_eclats.poudre(centre + Vector3(-0.3, 0.3, 0.2) * a, Vector3(-0.5, 0.5, 0.5), 2.6 * a)
	_eclats.flash(centre + Vector3(0, 0.3, 0.9), 6.0 * a)
	_camera.secouer(a * frappe.secousse, Vector3(0, -0.5, 0.6))
	_camera.coup_de_zoom(3.0 * a * a)
	_banquise.pousser(centre, a)
	var ralenti: float = frappe.ralenti_casse * clampf((a - 0.45) / 0.55, 0.0, 1.3)
	_fin_ralenti = maxi(_fin_ralenti, Time.get_ticks_msec() + roundi(ralenti * 1000.0))
	if bloc == _champ.captif:
		_liberer_aventurier(centre)
	_declencher_cartes(bloc, centre)


func _liberer_aventurier(centre: Vector3) -> void:
	var qui: ReglagesAventurier = _expedition.etage().captif
	_expedition.aventurier_libre = true
	_aventurier.liberer()
	_manche.rendre_energie(qui.energie_rendue)
	_affichage.aventurier_libre(qui.nom)
	_flotter("+%d énergie" % roundi(qui.energie_rendue), centre, Affichage.CHAUD, 40)
	_sons.aventurier_libre()


## Soupe chaude et Réaction : ce que les cartes ajoutent quand un bloc casse.
func _declencher_cartes(bloc: Bloc, centre: Vector3) -> void:
	var soupe: float = _expedition.total(ReglagesCarte.Effet.SOUPE)
	if soupe > 0.0 and _manche.peut_frapper():
		_manche.rendre_energie(soupe)
		_flotter("+%d énergie" % roundi(soupe), centre, Affichage.CHAUD, 26)
	var maintenant: int = Time.get_ticks_msec()
	_chaine = _chaine + 1 if maintenant < _fin_chaine else 0
	var degats: float = _expedition.total(ReglagesCarte.Effet.REACTION)
	if degats <= 0.0:
		return
	_fin_chaine = maintenant + 450
	if _chaine > 0:
		_sons.reaction(_chaine)
		_flotter("Réaction ×%d" % (_chaine + 1), centre + Vector3.UP * 0.5, Affichage.OR, mini(28 + _chaine * 5, 64))
	var cibles: Array[Bloc] = _champ.voisins(bloc, _expedition.reglages.rayon_reaction)
	# Un petit délai, pour qu'on voie la casse courir de bloc en bloc.
	get_tree().create_timer(0.09, false).timeout.connect(func() -> void:
		for b: Bloc in cibles:
			_frapper_de_loin(b, centre, degats))


func _sur_bloc_pose(bloc: Bloc) -> void:
	var a: float = bloc.reglages.ampleur()
	_sons.arrivee_bloc(a)
	_banquise.pousser(bloc.global_position, a * sqrt(_banquise.reglages.arrivee))
	_eclats.anneau(bloc.global_position, a)
	_camera.secouer(0.4 * a * a * frappe.secousse, Vector3(0, -1.0, 0))


func _sur_piece_rangee(rang: int) -> void:
	_sons.piece_rangee(rang)
	_manche.pieces += 1
	_expedition.gagner(1)
	_bourse.montrer_poche(_expedition, _expedition.manches_avant_facture())
	if _expedition.argent == _expedition.facture():
		_sons.facture_couverte()


func _sur_plus_d_energie() -> void:
	_champ.fermer()
	_affichage.dernieres_pieces()
	_aventurier.se_reposer()
	_decor.chaleur = 0.0
	_sons.plus_d_energie()
	_attente_resultat = 0.0


## L'énergie est à zéro : on laisse les dernières pièces tomber avant d'annoncer le résultat.
func _attendre_resultat(delta: float) -> void:
	if _attente_resultat < 0.0:
		return
	_attente_resultat += delta
	if _attente_resultat < 0.6 or (_pieces.en_vol() > 0 and _attente_resultat < ATTENTE_RESULTAT_MAX):
		return
	_attente_resultat = -1.0
	_bouton_tenu = false
	_outil.hide()
	_affichage.cacher()
	_decor.chaleur = 1.0  # le feu se ravive, prêt pour la suite
	# La cagnotte est remplie tout de suite : fermer le jeu ne fait rien perdre.
	_sauvegarde.verser(_manche.pieces)
	_a_verser = false
	_bourse.montrer_cagnotte(_sauvegarde.cagnotte)
	_bourse.montrer_poche(_expedition, _expedition.manches_avant_facture() - 1)
	if _expedition.manches_avant_facture() == 1:
		_payer()
	else:
		_choix.proposer(_expedition, _manche.pieces)


func _payer() -> void:
	var avant: int = _expedition.argent
	var paye: bool = _expedition.payer_facture()
	_bourse.facture_reglee(_expedition, paye)
	if paye and not _expedition.dernier_etage():
		_choix.proposer(_expedition, _manche.pieces)
		return
	var nouveau_record: bool = _sauvegarde.noter_record(_expedition.recolte)
	_decor.chaleur = 1.0 if paye else 0.0
	_sons.bilan(paye)
	_bilan.annoncer(_expedition, avant, paye, nouveau_record)


func _arreter_temps(duree: float) -> void:
	# Sur un ordinateur lent, une seule image dure déjà plus longtemps que l'arrêt.
	if Engine.get_frames_per_second() < 25.0:
		return
	_fin_arret = maxi(_fin_arret, Time.get_ticks_msec() + roundi(duree * 1000.0))


## Arrêt bref à l'impact, ralenti à la casse, vitesse normale sinon.
func _regler_temps() -> void:
	var maintenant: int = Time.get_ticks_msec()
	if maintenant < _fin_arret:
		Engine.time_scale = 0.04
	elif maintenant < _fin_ralenti:
		Engine.time_scale = 0.22
	else:
		Engine.time_scale = 1.0
