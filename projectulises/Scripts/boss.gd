extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var vision_area: Area2D = $Area2D

@export var speed: float = 120.0
@export var attack_distance: float = 80.0
@export var attack_cooldown: float = 1.2
@export var damage: int = 20
@export var health: int = 100

var player: CharacterBody2D = null
var can_attack: bool = true
var is_dead: bool = false

func _ready():
	vision_area.body_entered.connect(_on_vision_body_entered)
	vision_area.body_exited.connect(_on_vision_body_exited)

func _on_vision_body_entered(body):
	if body.is_in_group("Player"):
		player = body

func _on_vision_body_exited(body):
	if body == player:
		player = null

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if health <= 0:
		die()
		return

	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance > attack_distance:
			chase_player()
		elif can_attack:
			attack_player()
	else:
		idle()

func chase_player():
	var direction = (player.global_position - global_position).normalized()
	velocity.x = direction.x * speed
	move_and_slide()
	sprite.play("walk")
	sprite.flip_h = velocity.x < 0

func idle():
	velocity.x = 0
	move_and_slide()
	sprite.play("idle")

func attack_player():
	can_attack = false
	velocity.x = 0
	move_and_slide()
	sprite.play("attack")
	if player and player.has_method("take_damage"):
		player.take_damage(damage)
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func take_damage(amount: int):
	if is_dead:
		return
	health -= amount
	if health > 0:
		sprite.play("hurt")
	else:
		die()

func die():
	is_dead = true
	velocity.x = 0
	move_and_slide()
	sprite.play("die")
	await sprite.animation_finished
	queue_free()
