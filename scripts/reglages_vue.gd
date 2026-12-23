class_name ReglagesVue
extends Resource
## D'où l'on regarde le lac. À modifier dans l'éditeur, dans reglages/vue.tres.

## 25 = presque au ras de la glace, 60 = vu de haut, comme une table.
@export_range(25.0, 80.0, 0.5) var angle: float = 42.0
## Mètres entre la caméra et le lac. Plus petit = les blocs paraissent plus gros.
@export_range(6.0, 20.0, 0.1) var distance: float = 12.5
## Tourne autour du lac, en degrés. 0 = bien en face.
@export_range(-30.0, 30.0, 0.5) var rotation: float = 0.0
## Le point du lac au centre de l'image.
@export var centre := Vector3(0.0, 0.0, 0.1)


## La place de la caméra qui correspond à ces chiffres.
func placement() -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(-angle), deg_to_rad(rotation), 0.0))
	return Transform3D(b, centre + b.z * distance)
