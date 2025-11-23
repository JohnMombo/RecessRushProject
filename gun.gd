extends Area2D

# --- This script controls gun aiming and shooting ---

func _process(_delta):
	# Rotate gun toward the first enemy in range (if any)
	var enemies_in_range = get_overlapping_bodies()
	if enemies_in_range.size() > 0:
		var target_enemy = enemies_in_range.front()
		look_at(target_enemy.global_position)

# --- Spawn bullets from the shooting point ---
func shoot():
	const BULLET = preload("res://bullet_2d.tscn")
	var new_bullet = BULLET.instantiate()

	# NOTE: Replace %ShootingPoint with actual node path in your gun scene
	new_bullet.global_transform = %ShootingPoint.global_transform
	%ShootingPoint.add_child(new_bullet)

# --- Timer callback to trigger shooting ---
func _on_timer_timeout() -> void:
	shoot()

# NOTES:
# 1. The `%ShootingPoint` placeholders must be replaced with the actual Node2D or Position2D child node of the gun.
# 2. If the main game uses a different scene tree for bullets, update the `preload` path.
# 3. This assumes the gun is an Area2D with a Timer for firing. Adjust Timer connection if your main game handles shooting differently.
