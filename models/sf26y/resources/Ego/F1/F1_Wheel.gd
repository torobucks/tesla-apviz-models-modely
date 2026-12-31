extends Spatial
# The vehicle script instances this one scene in all four wheel sockets.
# Front and rear hubs differ, as on the real car.
func _ready():
	var socket = get_parent()
	if socket == null:
		return
	var rear = "LR" in socket.name or "RR" in socket.name
	$HubFront.visible = not rear
	$HubRear.visible = rear
