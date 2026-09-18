extends Node

var stump_scene = preload("res://scenes/stump.tscn")
var rock_scene = preload("res://scenes/rock.tscn")
var barrel_scene = preload("res://scenes/barrel.tscn")
var bird_scene = preload("res://scenes/bird.tscn")
var obstacle_types := [stump_scene, rock_scene, barrel_scene]
var obstacles : Array
var bird_heights := [200, 440]

# --- متغيرات وثوابت اللعبة ---
const DINO_START_POS := Vector2i(150, 485)
const CAM_START_POS := Vector2i(576, 324)
var difficulty
const MAX_DIFFICULTY : int = 2
var score : int 
const SCORE_MODIFIER : int = 10
var high_score : int = 0
var speed : float 
const START_SPEED : float = 10.0 
const MAX_SPEED : int = 25 
const SPEED_MODIFIER : int = 5000
var screen_size : Vector2i 
var ground_height : int
var game_running : bool
var next_spawn_x : float = 0.0

func _ready():
	screen_size = get_viewport().get_visible_rect().size 
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(new_game)
	new_game()

func new_game():
	score = 0
	show_score()
	$HUD.get_node("HighScoreLabel").text = "HIGH SCORE: " + str(high_score / SCORE_MODIFIER)
	game_running = false
	get_tree().paused = false
	difficulty = 0
	
	for obs in obstacles:
		obs.queue_free()
	obstacles.clear()
	
	$Dino.position = DINO_START_POS
	$Dino.velocity = Vector2(0, 0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0, 0)
	
	next_spawn_x = screen_size.x + 400.0
	
	$HUD.get_node("StartLabel").show()
	$GameOver.hide()

func _process(delta):
	if game_running:
		speed = START_SPEED + score / SPEED_MODIFIER
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()
		
		generate_obs()
		
		$Dino.position.x += speed
		$Camera2D.position.x += speed
		
		score += int(speed)
		show_score()
		
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
		
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)
	else:
		if Input.is_action_pressed("ui_accept"):
			game_running = true
			$HUD.get_node("StartLabel").hide()

func generate_obs():
	var screen_right = $Camera2D.position.x + screen_size.x
	
	# لا يرسبن أي شيء حتى تصل الكاميرا إلى نقطة الرسبنة المحددة
	if screen_right >= next_spawn_x:
		# مسافة فاصلة واسعة بين كل موجة والأخرى (بين 900 و 1300 بكسل)
		var gap = randi_range(900, 1300)
		
		# اختيار إما طائر أو عائق أرضي حصرياً
		if difficulty == MAX_DIFFICULTY and (randi() % 2) == 0:
			var bird = bird_scene.instantiate()
			var bird_y = bird_heights[randi() % bird_heights.size()]
			add_obs(bird, next_spawn_x, bird_y)
			next_spawn_x += gap
		else:
			var obs_type = obstacle_types[randi() % obstacle_types.size()]
			var max_obs = difficulty + 1
			var count = randi() % max_obs + 1
			for i in range(count):
				var obs = obs_type.instantiate()
				var obs_height = obs.get_node("Sprite2D").texture.get_height()
				var obs_scale = obs.get_node("Sprite2D").scale
				var obs_x = next_spawn_x + (i * 85)
				var obs_y = screen_size.y - ground_height - (obs_height * obs_scale.y / 2) + 5
				add_obs(obs, obs_x, obs_y)
			next_spawn_x += (count * 85) + gap

func add_obs(obs, x, y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)

func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)

func hit_obs(body):
	if body.name == "Dino":
		$Dino/HitSound.play()
		game_over()

func show_score():
	$HUD.get_node("ScoreLabel").text = "SCORE: " + str(score / SCORE_MODIFIER)

func check_high_score():
	if score > high_score:
		high_score = score
		$HUD.get_node("HighScoreLabel").text = "HIGH SCORE: " + str(high_score / SCORE_MODIFIER)

func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$GameOver.show()
