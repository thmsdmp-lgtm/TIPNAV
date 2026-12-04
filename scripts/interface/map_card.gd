# script for managing map card functionalities
extends Panel

@export var button:Button
@export var camera_pivot:Node3D

# initialize
func _ready() -> void:
	if not button: return
	button.pressed.connect(Callable(%tab_bar,"switch_tab").bind("map"))

# rotate model
func _process(delta: float) -> void:
	if not camera_pivot: return
	camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y,camera_pivot.rotation.y + deg_to_rad(90) * delta,0.2)
