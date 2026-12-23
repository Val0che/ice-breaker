class_name Voile
extends CanvasLayer
## Le fondu au noir entre deux lieux : l'image s'éteint, on change le décor, elle se rallume.

var _occupe: bool = false

@onready var _noir: ColorRect = $Noir


func _ready() -> void:
	hide()


## Pendant le fondu, les nouvelles demandes sont ignorées.
func passer(changer: Callable) -> void:
	if _occupe:
		return
	_occupe = true
	_noir.modulate.a = 0.0
	show()
	var t: Tween = create_tween()
	t.tween_property(_noir, "modulate:a", 1.0, 0.18)
	t.tween_callback(changer)
	t.tween_interval(0.05)
	t.tween_property(_noir, "modulate:a", 0.0, 0.3)
	t.tween_callback(func() -> void:
		hide()
		_occupe = false)
