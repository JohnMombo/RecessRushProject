extends CharacterBody2D

signal health_depleted

@export var SPEED: float = 250.0
var health: float = 100.0

# --- References ---
@onready var recess_player = $Recess_Player
@onready var hurt_box = $HurtBox
@onready var health_bar = $HealthBar

# --- HUD now under Camera2D ---
@onready var hud = $Camera2D/GameHud/HUD     # aaaasssss<— ONLY THING CHANGED

var last_direction: Vector2 = Vector2(0, 1)

func _physics_process(delta):
	# --- Movement ---
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()

	# --- Animations ---
	if direction.length() > 0.0:
		last_direction = direction
		_play_walk_animation(direction)
	else:
		_play_idle_animation()

	# --- Keep inside map ---
	var map_margin = 50
	position.x = clamp(position.x, map_margin, 2570 - map_margin)
	position.y = clamp(position.y, map_margin, 1440 - map_margin)

	# --- Damage from mobs ---
	const DAMAGE_RATE = 6.0
	var overlapping_mobs = hurt_box.get_overlapping_bodies()
	if overlapping_mobs:
		health -= DAMAGE_RATE * overlapping_mobs.size() * delta
		health_bar.value = health
		if health <= 0.0:
			health_depleted.emit()

# ========== HUD UPDATE FUNCTIONS ==========
func update_coins(amount):
	hud.update_coins(amount)

func update_meals(amount):
	hud.update_meals(amount)

func update_timer(seconds):
	hud.update_timer(seconds)

# ========== ANIMATIONS ==========
func _play_walk_animation(direction: Vector2):
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			recess_player.play_walk_animation("RecessPlayer_Walk_Right")
		else:
			recess_player.play_walk_animation("RecessPlayer_Walk_Left")
	else:
		if direction.y > 0:
			recess_player.play_walk_animation("RecessPlayer_Walk_Down")
		else:
			recess_player.play_walk_animation("RecessPlayer_Walk_Up")

func _play_idle_animation():
	if abs(last_direction.x) > abs(last_direction.y):
		if last_direction.x > 0:
			recess_player.play_idle_animation("RecessPlayer_Idle_Right")
		else:
			recess_player.play_idle_animation("RecessPlayer_Idle_Left")
	else:
		if last_direction.y > 0:
			recess_player.play_idle_animation("RecessPlayer_Idle_Down")
		else:
			recess_player.play_idle_animation("RecessPlayer_Idle_Up")
