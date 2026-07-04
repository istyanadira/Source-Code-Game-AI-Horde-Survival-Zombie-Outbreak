extends CharacterBody2D

# ==== Konfigurasi Pemain ====
@export var SPEED: float = 200.0
@export var ROTATION_SPEED: float = 15.0
@export var bullet_scene: PackedScene 
@export var blast_bullet_scene: PackedScene # KUNCI BARU: Slot untuk file blast_bullet.tscn kamu!
@export var HP: int = 1000000 
@export var AMMO: int = 15 # Jumlah peluru awal player

var is_dead: bool = false
var ammo_label: Label # Menyimpan referensi teks UI peluru

@onready var health_bar: ProgressBar = $ProgressBar

func _ready() -> void:
	if is_instance_valid(health_bar):
		health_bar.max_value = HP
		health_bar.value = HP
		
	_buat_ui_ammo() # Buat tampilan teks peluru di kanan atas layar

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Logika pergerakan pemain
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		var target_angle = direction.angle()
		var angle_diff = angle_difference(rotation, target_angle)
		rotation += angle_diff * ROTATION_SPEED * delta
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()
	
	if is_instance_valid(health_bar):
		health_bar.rotation = -rotation

# ==== Deteksi Klik Mouse (Kiri & Kanan) ====
func _input(event: InputEvent) -> void:
	if is_dead:
		return
		
	if event is InputEventMouseButton and event.pressed:
		# KLIK KIRI: Tembakan Biasa (1 Peluru Lurus)
		if event.button_index == MOUSE_BUTTON_LEFT:
			shoot()
		# KLIK KANAN: Shotgun Blast (Banyak Peluru Menyebar ke Arah Mouse)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			blast_attack()

# ==== Fungsi Menembak Biasa ====
func shoot() -> void:
	if AMMO <= 0:
		print("Klik! Peluru habis, buruan kill zombie!")
		return
		
	if bullet_scene == null:
		push_error("PLAYER ERROR: Kamu belum memasukkan file bullet.tscn ke kolom Bullet Scene di Inspector!")
		return
		
	AMMO -= 1
	_update_ui_ammo()
		
	var bullet = bullet_scene.instantiate()
	var arah_ke_mouse = global_position.direction_to(get_global_mouse_position())
	bullet.global_position = global_position + (arah_ke_mouse * 25.0)
	bullet.rotation = arah_ke_mouse.angle()
	get_tree().current_scene.add_child(bullet)

# ==== FUNGSI SHOTGUN BLAST (MENYEBAR SEARAH MOUSE) ====
func blast_attack() -> void:
	# Cek syarat minimal ammo
	if AMMO < 20:
		print("Butuh minimal 20 AMMO untuk mengaktifkan BLAST!")
		return
		
	# Memastikan file blast_bullet.tscn sudah dimasukkan ke Inspector
	if blast_bullet_scene == null:
		push_error("PLAYER ERROR: Kamu belum memasukkan file blast_bullet.tscn ke kolom Blast Bullet Scene di Inspector!")
		return
		
	# Konsumsi 20 ammo sekaligus
	AMMO -= 20
	_update_ui_ammo()
	
	# Menentukan arah dasar ke mouse
	var arah_ke_mouse = global_position.direction_to(get_global_mouse_position())
	var sudut_dasar = arah_ke_mouse.angle()
	
	# Kita akan menembakkan 7 peluru sekaligus dengan formasi menyebar (kipas)
	var jumlah_peluru = 7
	# Rentang sudut penyebaran (dalam radian). deg_to_rad(7.0) artinya jarak antar peluru adalah 7 derajat
	var jarak_sudut = deg_to_rad(7.0) 
	
	for i in range(jumlah_peluru):
		# Logika matematika untuk membagi sudut (ada yang ke kiri, tengah, dan kanan)
		var faktor_indeks = i - (jumlah_peluru - 1) / 2.0
		var sudut_peluru = sudut_dasar + (faktor_indeks * jarak_sudut)
		
		# Hitung vektor arah baru berdasarkan sudut yang telah dimodifikasi
		var arah_baru = Vector2.RIGHT.rotated(sudut_peluru)
		
		# Memakai scene peluru khusus blast yang barusan kamu bikin kolisinya
		var bullet = blast_bullet_scene.instantiate()
		
		# Munculkan di depan player sesuai arah sebarannya masing-masing
		bullet.global_position = global_position + (arah_baru * 25.0)
		bullet.rotation = sudut_peluru
		get_tree().current_scene.add_child(bullet)
		
	print("BOOM! SHOTGUN BLAST FIRED TOWARDS MOUSE!")

# ==== Fungsi Menambah Peluru ====
func tambah_ammo(jumlah: int) -> void:
	if is_dead:
		return
	AMMO += jumlah
	_update_ui_ammo()
	print("Dapat tambahan peluru! Total Ammo: ", AMMO)

# ==== Fungsi Menerima Serangan Zombie ====
func take_damage(amount: int) -> void:
	if is_dead:
		return
		
	HP -= amount
	print("Darah Player tersisa: ", HP)
	
	if is_instance_valid(health_bar):
		health_bar.value = HP
	
	if HP <= 0:
		die()

# ==== Fungsi Mati ====
func die() -> void:
	if is_dead:
		return 
	is_dead = true
	velocity = Vector2.ZERO 
	
	if is_instance_valid(health_bar):
		health_bar.visible = false
		
	if is_instance_valid(ammo_label):
		ammo_label.visible = false
		
	_show_cinematic_death_screen()

# ==== Membuat Tampilan Angka Peluru di KANAN ATAS Layar ====
func _buat_ui_ammo() -> void:
	var canvas = CanvasLayer.new()
	canvas.layer = 50
	add_child(canvas)
	
	ammo_label = Label.new()
	canvas.add_child(ammo_label)
	
	ammo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ammo_label.custom_minimum_size = Vector2(300, 40) 
	ammo_label.offset_left = -320 
	ammo_label.offset_top = 20
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label.add_theme_font_size_override("font_size", 28)
	
	_update_ui_ammo()

# ==== Fungsi Update UI Ammo ====
func _update_ui_ammo() -> void:
	if is_instance_valid(ammo_label):
		if AMMO >= 20:
			ammo_label.text = "AMMO: " + str(AMMO) + " [BLAST READY!]"
			ammo_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
		else:
			ammo_label.text = "AMMO: " + str(AMMO)
			ammo_label.add_theme_color_override("font_color", Color(0.9, 0.8, 0.1))

# ==== Sistem UI Kematian Sinematik ====
func _show_cinematic_death_screen() -> void:
	var canvas = CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	
	var bg_overlay = ColorRect.new()
	bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_overlay.color = Color(0, 0, 0, 0)
	canvas.add_child(bg_overlay)
	
	var center_container = CenterContainer.new()
	center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center_container)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	center_container.add_child(vbox)
	
	var death_text = Label.new()
	death_text.text = "YOU DIED"
	death_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_text.add_theme_font_size_override("font_size", 90)
	death_text.add_theme_color_override("font_color", Color(0.85, 0.1, 0.1))
	death_text.add_theme_color_override("font_shadow_color", Color(0, 0, 0))
	death_text.add_theme_constant_override("shadow_offset_x", 5)
	death_text.add_theme_constant_override("shadow_offset_y", 5)
	vbox.add_child(death_text)
	
	var sub_text = Label.new()
	sub_text.text = "SLAIN BY ZOMBIES"
	sub_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_text.add_theme_font_size_override("font_size", 30)
	sub_text.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	sub_text.add_theme_constant_override("shadow_offset_x", 2)
	sub_text.add_theme_constant_override("shadow_offset_y", 2)
	vbox.add_child(sub_text)
	
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(spacer)
	
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.12, 0.12, 0.12, 0.95)
	normal_style.corner_radius_top_left = 8
	normal_style.corner_radius_top_right = 8
	normal_style.corner_radius_bottom_left = 8
	normal_style.corner_radius_bottom_right = 8
	normal_style.content_margin_left = 40
	normal_style.content_margin_right = 40
	normal_style.content_margin_top = 15
	normal_style.content_margin_bottom = 15
	normal_style.border_width_bottom = 4 
	normal_style.border_color = Color(0.05, 0.05, 0.05) 
	
	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color(0.7, 0.1, 0.1, 1.0)
	hover_style.border_color = Color(0.4, 0.05, 0.05)
	
	var restart_btn = Button.new()
	restart_btn.text = "RESTART GAME"
	restart_btn.add_theme_font_size_override("font_size", 24)
	restart_btn.add_theme_stylebox_override("normal", normal_style)
	restart_btn.add_theme_stylebox_override("hover", hover_style)
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)
	
	var quit_btn = Button.new()
	quit_btn.text = "QUIT TO DESKTOP"
	quit_btn.add_theme_font_size_override("font_size", 24)
	quit_btn.add_theme_stylebox_override("normal", normal_style)
	quit_btn.add_theme_stylebox_override("hover", hover_style)
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)
	
	vbox.modulate = Color(1, 1, 1, 0)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(bg_overlay, "color", Color(0, 0, 0, 0.9), 2.0)
	tween.tween_property(vbox, "modulate", Color(1, 1, 1, 1), 2.5).set_delay(1.0).set_trans(Tween.TRANS_CUBIC)

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
