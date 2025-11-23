extends Node2D

@onready var anim_player: AnimationPlayer = $Sprite2D/AnimationPlayer

func play_idle_animation(animation_name: String = "RecessPlayer_Idle_Down"):
	if anim_player.current_animation != animation_name:
		anim_player.play(animation_name)

func play_walk_animation(animation_name: String):
	if anim_player.current_animation != animation_name:
		anim_player.play(animation_name)
