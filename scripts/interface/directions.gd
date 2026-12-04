# script for handling direction
# and tracking panel
extends Control

# assets
@export var back_button:Button
@export var track_button:Button 
@export var target_label:Label

# variables
var target:Dictionary

# initialize
func _ready() -> void:
	if (not track_button
	or not target_label): return
	
	back_button.pressed.connect(close)
	track_button.pressed.connect(on_track)

# fill info
func fill_info(place_name:String):
	target_label.text = place_name

func enable(place_name):
		# tween
		tween = create_tween()
		tween.tween_property(self, "position", Vector2(0,0), 0.2).set_trans(Tween.TRANS_EXPO)
		visible = true
		fill_info(place_name)
		
		# transition camera
		var mesh = PlaceManager.get_mesh(place_name)
		if not mesh: return
		%camera.focus(mesh.position,true,false)

func close():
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
	or not target_label): return
	
	if target == null:
		# UNTRACK PLACE
		target = {}
	else:
		# TRACK PLACE
		
		# get data
		var place = PlaceManager.get_data(target_label.text)
		if not place: return
		target = place
		var mesh = PlaceManager.get_mesh(target.name)
		if not mesh: return
		
		# create path
		PathManager.set_path(mesh.position)
		
		# focus cam on user
		%camera.focus(%capsule.position,false,true)
