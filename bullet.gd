extends Area2D

var speed: float = 600.0
var damage: int = 1

# ==== Variabel Animasi Koding ====
var anim_timer: float = 0.0
var anim_speed: float = 0.08      # Kecepatan kedip animasi (makin kecil makin cepat)
var current_frame: int = 0
var max_frames: int = 5           # Jumlah total potongan peluru di gambarmu
var frame_width: float = 32.0     # Lebar satu peluru (w)
var start_x: float = 455.0        # Titik awal X (koordinat peluru pertamamu)

@onready var sprite = $Sprite2D

func _ready() -> void:
	# Hubungkan sinyal tabrakan secara otomatis
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	# 1. Peluru meluncur lurus ke depan
	position += transform.x * speed * delta
	
	# 2. Logika Animasi (Menggeser X secara otomatis)
	anim_timer += delta
	if anim_timer >= anim_speed:
		anim_timer = 0.0
		current_frame += 1
		
		# Jika sudah sampai frame terakhir, balik lagi ke frame 0
		if current_frame >= max_frames:
			current_frame = 0 
		
		# Terapkan pergeseran koordinat ke Region Rect Sprite2D
		var rect = sprite.region_rect
		rect.position.x = start_x + (current_frame * frame_width)
		sprite.region_rect = rect

# ==== Fungsi Tabrakan ====
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
	elif body.name == "Player":
		pass 
	else:
		queue_free()
