extends Node
# The vehicle script of firmware 2025.45 has no rear lamps of their own, it only
# switches the lamps they were part of. Newer ones switch them: nothing to do then.
const SAME = {
	"Trunk_Bracket_Main_Spatial/Trunk_Spatial/Headlights_Trunk": "Headlights_Rear",
	"Trunk_Bracket_Main_Spatial/Trunk_Spatial/Headlights_Trunk_GLOBAL": "Headlights_Rear_GLOBAL",
	"Left_Turn_Signal_GLOBAL": "Left_Turn_Signal_Rear_GLOBAL",
	"Right_Turn_Signal_GLOBAL": "Right_Turn_Signal_Rear_GLOBAL",
	"Trunk_Bracket_Main_Spatial/Trunk_Spatial/Reverse_Lights_Left": "Trunk_Bracket_Main_Spatial/Trunk_Spatial/Reverse_Lights_Right",
}

func _ready():
	var car = get_parent()
	if "rearlight_type" in car:
		return
	for path in SAME:
		var from = car.get_node_or_null(path)
		var to = car.get_node_or_null(SAME[path])
		if from == null or to == null:
			continue
		from.connect("visibility_changed", self, "_copy", [from, to])
		_copy(from, to)

func _copy(from, to):
	to.visible = from.visible
