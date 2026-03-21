extends Control

@onready var health_bar: ProgressBar = $VBoxContainer/HealthBar
@onready var hunger_bar: ProgressBar = $VBoxContainer/HungerBar
@onready var thirst_bar: ProgressBar = $VBoxContainer/ThirstBar
@onready var energy_bar: ProgressBar = $VBoxContainer/EnergyBar
@onready var growth_bar: ProgressBar = $VBoxContainer/GrowthBar

func update_ui(health: float, max_health: float, hunger: float, max_hunger: float, thirst: float, max_thirst: float, energy: float, max_energy: float, growth: float):
	health_bar.max_value = max_health
	health_bar.value = health
	
	hunger_bar.max_value = max_hunger
	hunger_bar.value = hunger
	
	thirst_bar.max_value = max_thirst
	thirst_bar.value = thirst
	
	energy_bar.max_value = max_energy
	energy_bar.value = energy
	
	growth_bar.value = growth * 100
