# script for handling direction
# and tracking panel
extends Control

# buttons
@export var back_button:Button
@export var track_button:Button 

@export var target_button:Button
@export var from_button:Button

# variables
var target

# initialize
func _ready() -> void:
	# button events
	back_button.pressed.connect(close)
	track_button.pressed.connect(on_track)
	
	target_button.pressed.connect(Callable(self,"loc_indicator_pressed").bind(target_button))
	from_button.pressed.connect(Callable(self,"loc_indicator_pressed").bind(from_button))

# func called when to or from button is pressed
# changes the target / from location
func loc_indicator_pressed(button):
	if target: return
	%search.toggle(true,func(card_node):
		%search.toggle(false) 
		focus_cam(card_node.name)
		button.button_text = card_node.name)

# fill info
func fill_info(place_name:String):
	target_button.button_text = place_name

func focus_cam(place_name):
	var mesh = PlaceManager.get_mesh(place_name)
	if not mesh: return
	%camera.focus(mesh.position,true,false)

# enable
func enable(place_name):
		# tween
		tween = create_tween()
		tween.tween_property(self, "position", Vector2(0,0), 0.2).set_trans(Tween.TRANS_EXPO)
		visible = true
		fill_info(place_name)
		
		# transition camera
		focus_cam(place_name)

# close
func close():
	target = null
	%camera.stop_focus_orbit()
	PathManager.remove_path()
	tween = create_tween()
	tween.tween_property(self, "position", Vector2(0,get_viewport().get_visible_rect().size.y), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.play()
	await tween.finished
	visible = false

# open
var tween
func toggle(mode:bool,place_name:String):
	if tween:
			tween.kill()
	
	if mode != null:
		if mode == true:
			enable(place_name)
		else:
			close()
	else:
		if position.y == 0:
			close()
		else:
			enable(place_name)

# on track clicked
func on_track():
	if (not track_button
	or not target_button): return
	
	if target == null:
		# UNTRACK PLACE
		target = {}
		PathManager.remove_path()
	else:
		# TRACK PLACE
		
		# get data
		var place = PlaceManager.get_data(target_button.button_text)
		if not place: return
		target = place
		var mesh = PlaceManager.get_mesh(target.name)
		if not mesh: return
		
		# create path
		PathManager.set_path(mesh.position)
		
		# focus cam on user
		%camera.focus(%capsule.position,false,true)
