extends GiPhaseTwoState

@onready var boss = $"../.."

func enter() -> void:
	boss.hide_attack_markers()
