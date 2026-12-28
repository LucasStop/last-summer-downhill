extends Node3D
## Cena de entrada do projeto vazio. A descida de verdade entra na US-05.

const TITULO: String = "Últimas Férias"


func _ready() -> void:
	print("%s %s" % [TITULO, ProjectSettings.get_setting("application/config/version")])
