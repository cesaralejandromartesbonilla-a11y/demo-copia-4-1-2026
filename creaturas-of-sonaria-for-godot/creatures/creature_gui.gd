extends Control

@onready var hunger_bar: ProgressBar = $VBoxContainer/HungerBar
@onready var growth_bar: ProgressBar = $VBoxContainer/GrowthBar
@onready var thirst_bar: ProgressBar = $VBoxContainer/ThirstBar # Nueva barra

func update_ui(hunger: float, max_hunger: float, growth: float, thirst: float):
	hunger_bar.max_value = max_hunger
	hunger_bar.value = hunger
	
	thirst_bar.max_value = 100.0
	thirst_bar.value = thirst
	
	growth_bar.value = growth * 100
