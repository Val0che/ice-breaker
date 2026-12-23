class_name RenduPieces
extends MultiMeshInstance3D
## Affiche beaucoup de pièces d'un coup, sans ralentir le jeu.


func _enter_tree() -> void:
	if multimesh == null:
		multimesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = ModelePiece.new()
