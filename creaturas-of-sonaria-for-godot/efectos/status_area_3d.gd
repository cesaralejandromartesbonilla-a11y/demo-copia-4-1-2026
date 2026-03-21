extends Area3D

# Aquí es donde pones el array escalable
@export var effects_to_trigger: Array[StatusEffect] = []

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D):
	# Buscamos si el cuerpo que entró tiene el gestor de efectos
	var manager = body.get_node_or_null("EffectManager")
	
	if manager:
		for effect in effects_to_trigger:
			# Aplicamos una copia del recurso para que no compartan timers
			manager.add_status_effect(effect.duplicate())
