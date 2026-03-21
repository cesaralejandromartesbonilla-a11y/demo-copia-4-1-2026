extends StatusEffect
class_name BurnEffect

@export var fire_damage: float = 5.0

func apply_effect(target: Node3D):
	if target.has_method("take_damage"):
		target.take_damage(fire_damage)
		# Aquí podrías añadir lógica para que se propague a otros
		#podria
