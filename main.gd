extends Node2D

# ==== Konfigurasi Node ====
@export var zombie_scene: PackedScene
@export var score_label: Label
@export var time_label: Label
@export var kill_label: Label

# ==== Variabel Game ====
var score: float = 0.0
var time_survived: float = 0.0
var kills: int = 0

# ==== Sistem Wave (Gelombang Musuh) ====
var spawn_interval: float = 10.0 # 60 detik (1 menit)
var spawn_timer: float = 0.0
var zombies_per_wave: int = 1 # <--- Variabel baru: Mulai dari 1 zombie

func _process(delta: float) -> void:
	var player = find_child("Player", true, false)
	
	if is_instance_valid(player) and not player.get("is_dead"):
		time_survived += delta
		spawn_timer += delta
		score += 10.0 * delta 
		
		_update_ui()
		
		# Jika timer mencapai batas waktu (1 menit)
		if spawn_timer >= spawn_interval:
			spawn_timer = 0.0
			
			# LOOPING: Munculkan zombie sebanyak nilai 'zombies_per_wave' saat ini
			for i in range(zombies_per_wave):
				spawn_zombie(player)
			
			# Tingkatkan jumlah zombie untuk gelombang menit berikutnya!
			zombies_per_wave += 1 

func _update_ui() -> void:
	if score_label and time_label:
		var minutes = int(time_survived) / 60
		var seconds = int(time_survived) % 60
		time_label.text = "Time: %02d:%02d" % [minutes, seconds]
		score_label.text = "Score: %d" % int(score)
		
	if kill_label:
		kill_label.text = "Kills: %d" % kills

func spawn_zombie(player: Node2D) -> void:
	if not zombie_scene:
		push_error("MAIN ERROR: Kamu belum memasukkan enemy.tscn ke kolom Zombie Scene di Inspector Main!")
		return
		
	var zombie = zombie_scene.instantiate()
	
	# Spawn zombie sejauh 600 pixel dari posisi player secara acak
	var random_dir = Vector2.RIGHT.rotated(randf() * TAU)
	zombie.global_position = player.global_position + (random_dir * 600.0)
	
	add_child(zombie)

func add_kill() -> void:
	kills += 1
	score += 50.0
