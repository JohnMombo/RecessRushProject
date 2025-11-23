extends CharacterBody2D

signal died

@export var speed: float = 150.0
var health: int = 3

# --- References ---
# NOTE: Update the player path if your main game has a different root node
@onready var player = get_node("/root/RecessRush/Player")
@onready var enemy_anim = $Enemy_Ant  # Node2D visuals (rotates toward player)

func _ready():
	# Play idle animation at spawn
	enemy_anim.play_idle()

func _physics_process(_delta):
	if player:
		# --- Move toward player ---
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		
		# --- Rotate visuals to face the player ---
		enemy_anim.rotation = direction.angle()

# --- Handle taking damage ---
func take_damage():
	enemy_anim.play_damaged()
	health -= 1

	if health <= 0:
		# --- Spawn smoke on death ---
		var smoke_scene = preload("res://smoke_explosion/smoke_explosion.tscn")
		var smoke = smoke_scene.instantiate()
		get_parent().add_child(smoke)
		smoke.global_position = global_position

		# --- Increment kill count in game ---
		# NOTE: Update root node path if integrated into main game
		var game_node = get_node("/root/RecessRush")
		game_node.add_kill()

		queue_free()
		emit_signal("died")

# NOTES:
# 1. `/root/RecessRush/Player` assumes the minigame node was renamed to RecessRush.
#    Update this path if the player node is under a different parent in the main game.
# 2. If the mob visuals hierarchy changes, adjust `$Enemy_Ant` to point to the correct child node.
# 3. Smoke and kill tracking assumes a simple scene tree structure. Integrate accordingly in the main game.
