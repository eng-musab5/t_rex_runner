extends CharacterBody2D

const GRAVITY : int = 4200
const JUMP_SPEED : int = -1800
# نسبة السرعة التي تنقطع عند ترك الزر (0.4 لتقصير القفزة فوراً)
const JUMP_CUT : float = 0.4 

var jump_pressed : bool = false
var jump_released : bool = false

func _input(event):
	# 1. لمس الشاشة في الجوال
	if event is InputEventScreenTouch:
		if event.pressed:
			jump_pressed = true
		else:
			jump_released = true
			
	# 2. نقرة الماوس الأيسر (لتجربة اللمس في اللابتوب)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			jump_pressed = true
		else:
			jump_released = true

func _physics_process(delta):
	velocity.y += GRAVITY * delta
	
	if is_on_floor():
		if not get_parent().game_running:
			$AnimatedSprite2D.play("idle")
		else:
			$RunCol.disabled = false
			
			# بداية القفز: مسطرة الكيبورد أو لمس الشاشة/الماوس
			if Input.is_action_just_pressed("ui_accept") or jump_pressed:
				velocity.y = JUMP_SPEED
				$JumpSound.play()
			elif Input.is_action_pressed("ui_down"):
				$AnimatedSprite2D.play("duck")
				$RunCol.disabled = true
			else:
				$AnimatedSprite2D.play("run")
	else:
		$AnimatedSprite2D.play("jump")
		
		# قطع القفزة فور رفع الإصبع أو زر المسطرة أثناء الصعود
		if (Input.is_action_just_released("ui_accept") or jump_released) and velocity.y < 0:
			velocity.y *= JUMP_CUT
	
	# تصفير المتغيرات بعد معالجة الفريم
	jump_pressed = false
	jump_released = false
	
	move_and_slide()
