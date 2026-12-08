extends GiPhaseTwoState

func physics_update(_delta: float) -> void:
	transition("Wander")
