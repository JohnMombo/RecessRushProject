extends Node2D

# --- Play idle animation ---
func play_idle():
	$Sprite2D/AnimationPlayer.play("Ant_Idle")

# --- Play damaged animation ---
func play_damaged():
	$Sprite2D/AnimationPlayer.play("Ant_Damaged")
	$Sprite2D/AnimationPlayer.queue("Ant_Idle")
	
# NOTE: This script is tied to the Enemy_Ant Node2D visual.
# If you rename nodes or change the hierarchy, adjust `$Sprite2D/AnimationPlayer` paths accordingly.
