extends CharacterBody2D

# ==== Konfigurasi Zombie ====
@export var SPEED: float = 140.0
@export var HP: int = 3
@export var DAMAGE: int = 1 
@export var AMMO_DROP_CHANCE: float = 0.4 # Peluang 40% drop ammo saat kill
@export var player: Node2D 

@onready var health_bar = $ProgressBar 

# ==== FSM State ====
enum State { CHASE, EVADE }
var current_state: State = State.CHASE

# ==== Variabel Pendeteksi Nyangkut ====
var evade_timer: float = 0.0
var evade_direction: Vector2 = Vector2.ZERO
var last_position: Vector2 = Vector2.ZERO
var stuck_check_timer: float = 0.0

# ==== Variabel Cooldown Serangan ====
var attack_timer: float = 0.0
const ATTACK_COOLDOWN: float = 1.0 

func _ready() -> void:
	health_bar.max_value = HP
	health_bar.value = HP
	
	if not is_instance_valid(player):
		player = get_tree().get_root().find_child("Player", true, false)
		
	if not is_instance_valid(player):
		push_error("ZOMBIE ERROR: Tidak menemukan node bernama 'Player'.")
		
	last_position = global_position

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
		
	if player.get("is_dead") == true:
		velocity = Vector2.ZERO
		return

	if attack_timer > 0:
		attack_timer -= delta

	switch_state_logic(delta)
	
	if velocity.length() > 0.1:
		rotation = velocity.angle()
	else:
		rotation = global_position.direction_to(player.global_position).angle()

	health_bar.rotation = -rotation
	
	move_and_slide()
	_check_attack_collision()

func switch_state_logic(delta: float) -> void:
	var dir_to_player = global_position.direction_to(player.global_position)
	
	match current_state:
		State.CHASE:
			velocity = dir_to_player * SPEED
			
			if global_position.distance_to(last_position) < 0.3 and velocity.length() > 0:
				stuck_check_timer += delta
				if stuck_check_timer > 0.2:
					stuck_check_timer = 0.0
					current_state = State.EVADE
					evade_timer = 0.6
					
					var tembok_normal = ambil_normal_tembok()
					if tembok_normal != Vector2.ZERO:
						evade_direction = (tembok_normal + tembok_normal.rotated(PI/2)).normalized()
					else:
						evade_direction = (-dir_to_player + dir_to_player.rotated(PI/2)).normalized()
			else:
				stuck_check_timer = 0.0
				
			last_position = global_position

		State.EVADE:
			velocity = evade_direction * SPEED
			
			evade_timer -= delta
			if evade_timer <= 0:
				current_state = State.CHASE
				last_position = global_position

func ambil_normal_tembok() -> Vector2:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		return collision.get_normal()
	return Vector2.ZERO

func _check_attack_collision() -> void:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if is_instance_valid(collider) and collider.has_method("take_damage"):
			if attack_timer <= 0:
				collider.take_damage(DAMAGE)
				attack_timer = ATTACK_COOLDOWN 
				break

func take_damage(amount: int) -> void:
	HP -= amount
	health_bar.value = HP
	
	if HP <= 0:
		# ==== LOGIKA PERSENTASE DROP AMMO ====
		if is_instance_valid(player) and player.has_method("tambah_ammo"):
			var acak = randf() # Menghasilkan angka acak dari 0.0 sampai 1.0
			if acak <= AMMO_DROP_CHANCE:
				var jumlah_drop_ammo = randi_range(3, 7) # Drop 3 sampai 7 peluru acak
				player.tambah_ammo(jumlah_drop_ammo)

		var main_map = get_tree().current_scene
		if main_map.has_method("add_kill"):
			main_map.add_kill()
			
		queue_free()
