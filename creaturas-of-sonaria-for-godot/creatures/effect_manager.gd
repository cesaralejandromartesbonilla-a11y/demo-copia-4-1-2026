extends Node
class_name EffectManager

var active_effects: Dictionary = {} # { "Veneno": Timer }

func add_status_effect(effect: StatusEffect):
	# Si ya tiene el efecto, reiniciamos el tiempo (o lo acumulamos)
	if active_effects.has(effect.effect_name):
		active_effects[effect.effect_name].time_left = effect.duration
		return

	# Creamos un Timer para el Tick del efecto
	var timer = Timer.new()
	timer.wait_time = effect.tick_interval
	timer.autostart = true
	add_child(timer)
	
	timer.timeout.connect(func(): effect.apply_effect(get_parent()))
	
	# Guardamos el efecto y programamos su eliminación
	active_effects[effect.effect_name] = timer
	get_tree().create_timer(effect.duration).timeout.connect(func(): remove_effect(effect.effect_name, timer))

func remove_effect(name: String, timer: Timer):
	if active_effects.has(name):
		active_effects.erase(name)
		timer.queue_free()
		print("Efecto terminado: ", name)
