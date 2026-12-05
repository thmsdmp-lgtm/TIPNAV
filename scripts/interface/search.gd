# script for handling search related ui
extends Panel

@export var card:PackedScene
@export var card_container:Control
@export var back:Button

var line
var card_callable

# initialize
func _ready() -> void:
	# bind back button
	if back: back.pressed.connect(Callable(self, "toggle").bind(false))
	
	# bind line edit
	if has_node("bar") and get_node("bar").has_node("line"):
		line = get_node("bar").get_node("line")
		line.text_changed.connect(Callable(self,"update_search").bind())
	
	# get all search box and setup events
	for search in get_tree().get_nodes_in_group("Search Bar"):
		if search is Control and search.has_node("Button"):
			search.get_node("Button").pressed.connect(Callable(self, "toggle").bind(true))

# called when the line edit is updated
# update search parameters
func update_search(text: String) -> void:
	if not card or not card_container: return
	
	# clear old results
	for child in card_container.get_children():
		child.queue_free()
	
	var results := PlaceManager.search(text)
	for place in results:
		var c = card.instantiate()
		var card_node
		if c.has_node("card"): card_node = c.get_node("card")
		card_node.name = place.get("name","")
		card_container.add_child(c)
		
		# fill in contents (skip any node the card doesn't have)
		var title = card_node.get_node_or_null("title")
		if title: title.text = place.get("name", "")
		
		var subtitle = card_node.get_node_or_null("subtitle")
		if subtitle: subtitle.text = place.get("subtitle", "")
		
		if card_callable:
			var info = card_node.get_node_or_null("info")
			if info and info is Button: info.pressed.connect(card_callable.bind(card_node))

# toogle the search page
var tween: Tween

func open(callable:Callable):
	if tween:
		tween.kill()
	
	# clear previous searches
	update_search("")
	
	card_callable = callable
	
	visible = true
	
	tween = create_tween()
	tween.tween_property(self, "position", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_EXPO)
	
	await tween.finished

func close():
	if tween:
		tween.kill()
	
	card_callable = null
	
	tween = create_tween()
	tween.tween_property(self, "position", Vector2(0, get_viewport().get_visible_rect().size.y), 0.2).set_trans(Tween.TRANS_EXPO)
	
	await tween.finished
	
	visible = false

func toggle(mode: Variant = null, card_callback: Callable = Callable()):
	if mode == null:
		if position.y == 0:
			await close()
		else:
			await open(card_callback)
	elif mode:
		await open(card_callback)
	else:
		await close()
