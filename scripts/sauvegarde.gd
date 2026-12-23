class_name Sauvegarde
extends Node
## Garde sur l'ordinateur ce qui reste d'une partie à l'autre : la cagnotte, les outils achetés et le record.

## Les outils retirés du magasin, avec leur prix : on rend l'argent à ceux qui les avaient achetés.
const REPRIS: Dictionary[StringName, int] = {&"acier": 200, &"givre": 800}

## Le jeu a changé de nom, et Godot range les sauvegardes par nom de jeu : on reprend celle d'avant.
const ANCIEN_NOM: String = "Brise la glace"

@export var fichier: String = "user://sauvegarde.cfg"

var cagnotte: int = 0
var record: int = 0  ## Meilleure récolte en une expédition.
var outils: Array[StringName] = []
var outil_en_main: StringName = &""


func _enter_tree() -> void:
	_reprendre_ancienne()
	var f := ConfigFile.new()
	if f.load(fichier) != OK:
		return
	cagnotte = f.get_value("partie", "cagnotte", 0)
	record = f.get_value("partie", "record", 0)
	outils.assign(f.get_value("partie", "outils", []))
	outil_en_main = f.get_value("partie", "outil_en_main", &"")
	_rembourser()


## Copie la sauvegarde de l'ancien nom, si celui-ci n'en a pas encore. L'originale reste en place.
func _reprendre_ancienne() -> void:
	var ancienne: String = OS.get_user_data_dir().get_base_dir().path_join(ANCIEN_NOM).path_join(fichier.get_file())
	if not FileAccess.file_exists(fichier) and FileAccess.file_exists(ancienne):
		DirAccess.copy_absolute(ancienne, ProjectSettings.globalize_path(fichier))


func _rembourser() -> void:
	var rendu: int = 0
	for id: StringName in REPRIS:
		if outils.has(id):
			outils.erase(id)
			rendu += REPRIS[id]
	if rendu > 0:
		verser(rendu)


func enregistrer() -> void:
	var f := ConfigFile.new()
	f.set_value("partie", "cagnotte", cagnotte)
	f.set_value("partie", "record", record)
	f.set_value("partie", "outils", outils)
	f.set_value("partie", "outil_en_main", outil_en_main)
	f.save(fichier)


func possede(outil: ReglagesOutil) -> bool:
	return outil.prix == 0 or outils.has(outil.id)


## Achète l'outil s'il y a assez dans la cagnotte, et le prend en main.
func acheter(outil: ReglagesOutil) -> bool:
	if possede(outil) or cagnotte < outil.prix:
		return false
	cagnotte -= outil.prix
	outils.append(outil.id)
	prendre(outil)
	return true


func prendre(outil: ReglagesOutil) -> void:
	outil_en_main = outil.id
	enregistrer()


func verser(combien: int) -> void:
	cagnotte += combien
	enregistrer()


## Repart de rien : plus de cagnotte, plus d'outils achetés, plus de record.
func tout_effacer() -> void:
	cagnotte = 0
	record = 0
	outils.clear()
	outil_en_main = &""
	enregistrer()


## Faux quand on n'a encore rien gagné.
func entamee() -> bool:
	return cagnotte > 0 or record > 0 or not outils.is_empty()


## Renvoie vrai si le record précédent est battu.
func noter_record(recolte: int) -> bool:
	var battu: bool = record > 0 and recolte > record
	record = maxi(record, recolte)
	enregistrer()
	return battu
