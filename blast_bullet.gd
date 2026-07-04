extends Area2D

@export var SPEED: float = 600.0 # Kecepatan meluncur laser
var damage: int = 1 # Jumlah damage ke zombie

func _physics_process(delta: float) -> void:
	# Bergerak lurus ke depan sesuai arah rotasinya
	var arah = Vector2.RIGHT.rotated(rotation)
	global_position += arah * SPEED * delta


func _on_body_entered(body: Node2D) -> void:
	# Cek apakah yang ditabrak adalah zombie
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free() # Peluru hancur setelah kena zombie
