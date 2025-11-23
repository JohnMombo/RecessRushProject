extends Node2D

# --- Kill and coin tracking ---
var kill_count: int = 0
const COINS_PER_MEAL = 20
var meal_parts_bought = 0

# --- Enemy spawn limiting ---
@export var max_mobs: int = 15
var current_mob_count: int = 0

# --- Playable area bounds ---
@export var play_area_min: Vector2 = Vector2(0, 0)
@export var play_area_max: Vector2 = Vector2(2560, 1440)
@export var spawn_inset: int = 50  # prevents mobs spawning right at walls

# --- Store popup system ---
var current_store: Node = null
var feedback_mode: bool = false  # Popup showing feedback message

# --- Timer tracking ---
var time_elapsed: float = 0.0

# --- STORE POPUP ---
@onready var popup_panel   = $Menus/StorePopup/Panel
@onready var popup_label   = popup_panel.get_node("Label")
@onready var buy_button    = popup_panel.get_node("BuyButton")
@onready var leave_button  = popup_panel.get_node("NoButton")

# --- HUD (now under Player/Camera2D/GameHud/HUD) ---
@onready var coins_label   = $Player/Camera2D/GameHud/HUD/CoinsContainer/CoinsLabel
@onready var chicken_icon  = $Player/Camera2D/GameHud/HUD/MealsContainer/ChickenIcon
@onready var rice_icon     = $Player/Camera2D/GameHud/HUD/MealsContainer/RiceIcon
@onready var drink_icon    = $Player/Camera2D/GameHud/HUD/MealsContainer/DrinkIcon
@onready var bread_icon    = $Player/Camera2D/GameHud/HUD/MealsContainer/BreadIcon
@onready var pause_button  = $Player/Camera2D/GameHud/HUD/PauseButton

# --- Timer nodes (also inside HUD now) ---
@onready var hud_timer     = $Player/Camera2D/GameHud/HUD/TimerContainer/HUDTimer
@onready var timer_label   = $Player/Camera2D/GameHud/HUD/TimerContainer/TimerLabel

# --- Pause menu ---
@onready var pause_panel        = $Menus/PauseMenu/Panel
@onready var continue_button    = pause_panel.get_node("ContinueButton")
@onready var restart_button     = pause_panel.get_node("RestartButton")
@onready var leave_pause_button = pause_panel.get_node("LeaveButton")
@onready var pause_label        = pause_panel.get_node("PauseLabel")

# --- Victory and GameOver screens ---
@onready var victory_screen       = $HUDs/VictoryScreen
@onready var victory_restart_btn  = $HUDs/VictoryScreen/Panel/RestartButton
@onready var victory_leave_btn    = $HUDs/VictoryScreen/Panel/LeaveButton

@onready var game_over_screen         = $HUDs/GameOver
@onready var game_over_restart_button = $HUDs/GameOver/ColorRect/RestartButton
@onready var game_over_leave_button   = $HUDs/GameOver/ColorRect/LeaveButton

# --- Enemy spawn path ---
@onready var pathfollow = $Player/Path2D/PathFollow2D



func _ready():
	# --- Force CanvasLayers visible (for initialization) ---
	$Menus/StorePopup.visible = true
	$Menus/PauseMenu.visible   = true
	$HUDs/VictoryScreen.visible = true
	$HUDs/GameOver.visible    = true

	# --- Initial panel visibility ---
	popup_panel.visible = false
	pause_panel.visible = false
	victory_screen.visible = false
	game_over_screen.visible = false

	# --- Connect store popup buttons ---
	buy_button.pressed.connect(Callable(self, "_on_buy_pressed"))
	leave_button.pressed.connect(Callable(self, "_on_leave_pressed"))

	# --- Connect pause button in HUD ---
	pause_button.pressed.connect(Callable(self, "_on_pause_button_pressed"))

	# --- Connect pause menu buttons ---
	continue_button.pressed.connect(Callable(self, "_on_pause_continue_pressed"))
	restart_button.pressed.connect(Callable(self, "_on_pause_restart_pressed"))
	leave_pause_button.pressed.connect(Callable(self, "_on_pause_leave_pressed"))

	# --- Connect Victory screen buttons ---
	victory_restart_btn.pressed.connect(Callable(self, "_on_victory_restart_pressed"))
	victory_leave_btn.pressed.connect(Callable(self, "_on_victory_leave_pressed"))

	# --- Connect GameOver buttons ---
	game_over_restart_button.pressed.connect(Callable(self, "_on_gameover_restart_pressed"))
	game_over_leave_button.pressed.connect(Callable(self, "_on_gameover_leave_pressed"))

	# --- Connect player death signal ---
	$Player.health_depleted.connect(Callable(self, "_on_player_health_depleted"))

	# --- Initialize coins display ---
	update_coins()

	# --- Initialize meal icons to dark silhouettes ---
	var dark_color = Color8(16,16,16,255)
	chicken_icon.modulate = dark_color
	rice_icon.modulate    = dark_color
	drink_icon.modulate   = dark_color
	bread_icon.modulate   = dark_color

	# --- Connect HUDTimer ---
	hud_timer.timeout.connect(Callable(self, "_on_hud_timer_timeout"))
	hud_timer.start()

	# --- Reset timer at start (3 minutes countdown) ---
	time_elapsed = 180.0
	update_timer_label()

	# --- Connect enemy spawn timer ---
	$Timer.timeout.connect(Callable(self, "_on_timer_timeout"))



# --- Keyboard shortcuts for store popup ---
func _input(event):
	if popup_panel.visible:
		if event.is_action_pressed("ui_accept"):  # Space key
			_on_buy_pressed()
		elif event.is_action_pressed("ui_cancel"):  # Esc key
			_on_leave_pressed()



# ==============================  
#       PAUSE MENU  
# ==============================  

func _on_pause_button_pressed():
	pause_panel.visible = true
	get_tree().paused = true

func _on_pause_continue_pressed():
	pause_panel.visible = false
	get_tree().paused = false

func _on_pause_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene() 

func _on_pause_leave_pressed():
	get_tree().paused = false
	get_tree().change_scene("res://MainMenu.tscn")



# ==============================  
#       VICTORY SCREEN  
# ==============================  

func _on_victory_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_victory_leave_pressed():
	get_tree().paused = false
	get_tree().change_scene("res://MainGame.tscn")  



# ==============================  
#       GAME OVER SCREEN  
# ==============================  

func _on_gameover_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_gameover_leave_pressed():
	get_tree().paused = false
	get_tree().change_scene("res://MainMenu.tscn")



# ==============================  
#       ENEMY SPAWNING  
# ==============================  

func spawn_mob():
	if current_mob_count >= max_mobs:
		return

	var new_mob = preload("res://mob.tscn").instantiate()

	pathfollow.progress_ratio = randf()
	var spawn_pos = pathfollow.global_position

	spawn_pos.x = clamp(spawn_pos.x, play_area_min.x + spawn_inset, play_area_max.x - spawn_inset)
	spawn_pos.y = clamp(spawn_pos.y, play_area_min.y + spawn_inset, play_area_max.y - spawn_inset)

	new_mob.global_position = spawn_pos
	add_child(new_mob)

	current_mob_count += 1
	new_mob.tree_exited.connect(_on_mob_tree_exited)

func _on_mob_tree_exited():
	current_mob_count = max(0, current_mob_count - 1)

func _on_timer_timeout():
	spawn_mob()



# ==============================  
#       PLAYER DEATH  
# ==============================  

func _on_player_health_depleted():
	game_over_screen.visible = true
	get_tree().paused = true



# ==============================  
#       KILLS + COINS  
# ==============================  

func add_kill():
	kill_count += 1
	update_coins()

func update_coins() -> void:
	coins_label.text = str(kill_count)



# ==============================  
#       MEAL PURCHASE  
# ==============================  

func highlight_meal(meal_name: String) -> void:
	match meal_name:
		"Chicken":
			chicken_icon.modulate = Color8(255,255,255,255)
		"Rice":
			rice_icon.modulate = Color8(255,255,255,255)
		"Drink":
			drink_icon.modulate = Color8(255,255,255,255)
		"Bread":
			bread_icon.modulate = Color8(255,255,255,255)

func open_store_popup(store: Node):
	current_store = store
	feedback_mode = false
	popup_label.text = "Buy %s for 20 coins?" % store.meal_part
	popup_panel.visible = true

func close_store_popup():
	popup_panel.visible = false
	current_store = null
	feedback_mode = false

func _on_buy_pressed() -> void:
	if current_store:
		var message = current_store.buy()
		popup_label.text = message
		feedback_mode = true
		if current_store.is_purchased():
			highlight_meal(current_store.meal_part)
		update_coins()
		await get_tree().create_timer(1.5).timeout
		close_store_popup()
		check_all_meals()

func _on_leave_pressed() -> void:
	popup_label.text = "Goodbye!"
	feedback_mode = true
	await get_tree().create_timer(1.0).timeout
	close_store_popup()

func on_store_area_left():
	if not feedback_mode:
		close_store_popup()



# ==============================  
#   CHECK ALL MEALS PURCHASED  
# ==============================  

func check_all_meals():
	var all_purchased = true
	for store in [$Store_Left, $Store_Right, $Store_Up, $Store_Down]:
		if not store.is_purchased():
			all_purchased = false
	if all_purchased:
		show_victory()

func show_victory():
	victory_screen.visible = true
	get_tree().paused = true



# ==============================  
#         HUD TIMER  
# ==============================  

func _on_hud_timer_timeout():
	time_elapsed -= hud_timer.wait_time
	if time_elapsed <= 0.0:
		time_elapsed = 0.0
		game_over_screen.visible = true
		get_tree().paused = true

	update_timer_label()

func update_timer_label():
	var total_seconds = int(ceil(time_elapsed))
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]
