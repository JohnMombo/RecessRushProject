extends StaticBody2D

@export var meal_part: String = "Rice"  # Set per store
var purchased: bool = false
var player_inside: bool = false

var player: Node = null
var area: Area2D = null

func _ready():
	# --- Reference to the store's interaction area ---
	area = $InteractArea
	if not area:
		push_error("InteractArea not found")
		return

	area.monitoring = true
	area.monitorable = true

	# Connect signals for player entering/leaving store area
	area.body_entered.connect(Callable(self, "_on_interact_area_body_entered"))
	area.body_exited.connect(Callable(self, "_on_interact_area_body_exited"))

# --- Player enters the store interaction area ---
func _on_interact_area_body_entered(body: Node2D):
	if body.name == "Player" and not purchased:
		player_inside = true
		player = body
		# NOTE: Update root path when integrated into main game
		var game_node = get_node("/root/RecessRush")
		game_node.open_store_popup(self)

# --- Player leaves the store area ---
func _on_interact_area_body_exited(body: Node2D):
	if body.name == "Player":
		player_inside = false
		player = null
		# NOTE: Update root path when integrated into main game
		var game_node = get_node("/root/RecessRush")
		game_node.on_store_area_left()

# --- Purchase logic ---
func buy() -> String:
	# NOTE: Update root path if RecessRush node name differs
	var game_node = get_node("/root/RecessRush")
	
	if purchased:
		return "%s already purchased" % meal_part

	if game_node.kill_count >= 20:
		game_node.kill_count -= 20
		purchased = true
		game_node.check_all_meals()
		return "You bought %s!" % meal_part
	else:
		var lacking = 20 - game_node.kill_count
		return "You lack %d coins to buy %s" % [lacking, meal_part]

# --- Check if purchased ---
func is_purchased() -> bool:
	return purchased

# NOTES:
# 1. `InteractArea` must be a child Area2D node. Adjust if the main game changes hierarchy.
# 2. All references to `/root/RecessRush` assume this minigame node will be renamed. Update accordingly in the main game.
# 3. Purchase price and kill count logic can be changed in main game.
# 4. Popup and store UI integration may require changes when used in a larger game.
