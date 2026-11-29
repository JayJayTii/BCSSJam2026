extends CharacterBody2D


var forces:Vector2

const AIR_RESISTANCE = 0.05
const FRICTION = 0.3

const GRAVITY_STRENGTH:Vector2 = Vector2(0,20)
var zeroG:bool = false
var dashing:bool
var independentTheo:bool = true

@onready var selfSprite:Sprite2D = $Sprite2D
@onready var selfCollider:CollisionShape2D = $CollisionShape2D
@onready var pickupDetector:Area2D = $pickUp

@onready var playerBody:CharacterBody2D = $"../../PlayerCharacterBody2D"

var forwards_texture = load("res://assets/theo_forwards.png")
var thrown_texture = load("res://assets/theo_thrown.png")

var throwDist:float = 60
var throwSpeed:float = 500
var throwVelocityMod:float = 0.1

var reuniteVelocityMod:float = 0.7

##[param direction] gets normalised. [param carryThrough] is the percentage of velocity from the dash that will be maintained
func dash(direction: Vector2, distance: float, speed: float, carryThrough:float):
	
	if zeroG:
		velocity += speed * direction.normalized() 
	else:
		velocity = speed * direction.normalized()
	
	dashing = true
	
	var dashTime = distance/speed
	await get_tree().create_timer(dashTime).timeout
	
	dashing = false
	velocity = velocity * carryThrough


func pickUp():
	independentTheo = false
	selfSprite.visible = false
	selfCollider.set_deferred("disabled", true)
	pickupDetector.get_child(0).set_deferred("disabled", true)

	#if not playerBody.theoEntered:
	#	var x = func doZoomOut(): playerBody.get_node("Camera2D").zoom_to(2)
	#	get_tree().create_timer(1.5).timeout.connect(x)
		
	playerBody.theoEntered = true
	playerBody.holdingTheo = true
	playerBody.reeling = false
	playerBody.selfSprite.texture = playerBody.withTheoSprite
	
	playerBody.velocity = (velocity + playerBody.velocity)*reuniteVelocityMod
	
func throw():
	independentTheo = true
	selfSprite.visible = true
	selfCollider.disabled = false
	selfSprite.texture = thrown_texture
	dash(- position.direction_to(playerBody.position), throwDist, throwSpeed, throwVelocityMod)
	
	pickupDetector.get_child(0).set_deferred("disabled", true)
	await get_tree().create_timer(0.2).timeout
	pickupDetector.get_child(0).set_deferred("disabled", false)
	

func _on_pick_up_body_entered(body: Node2D) -> void:
	if not playerBody.theoEntered and body.name != "TheoCharacterBody2D" and body.name != "PlayerCharacterBody2D":
		playerBody.get_node("Camera2D").shake(2,30)
		
	if body == playerBody:
		pickUp()

func add_impulse(impulse: Vector2) -> void:
	forces += impulse

func _physics_process(delta: float) -> void:
	
	if independentTheo:
		if zeroG:
			pass
		else:
			
			if dashing:
				pass
			
			else:
				# Add the gravity.
				forces += GRAVITY_STRENGTH
				
				#Air resistance
				forces += - AIR_RESISTANCE * velocity
				
				if is_on_floor():
					forces += -FRICTION * velocity
		
		
		#Apply f = ma
		velocity += forces * delta * 60
		
		var result = move_and_slide()
		if result and independentTheo:
			selfSprite.texture = forwards_texture
			
		selfSprite.rotation += velocity.x / 400
	
	#Resets because active forces should be applied each tick
	forces = Vector2(0,0)
