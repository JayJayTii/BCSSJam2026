extends CharacterBody2D


var forces:Vector2

const AIR_RESISTANCE = 0.01
const FRICTION = 0.2

const GRAVITY_STRENGTH:Vector2 = Vector2(0,100)
var zeroG:bool = false
var dashing:bool
var independentTheo:bool = true

@onready var selfSprite:Sprite2D = $Sprite2D
@onready var selfCollider:CollisionShape2D = $CollisionShape2D
@onready var pickupDetector:Area2D = $pickUp

@onready var playerBody:CharacterBody2D = $"../../PlayerCharacterBody2D"
var pickReady:bool = false

var throwDist:float = 100
var throwSpeed:float = 1000
var throwVelocityMod:float = 0.7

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
	selfCollider.disabled = true
	
	playerBody.holdingTheo = true
	
func throw():
	independentTheo = true
	selfSprite.visible = true
	selfCollider.disabled = false
	pickReady = false
	
	dash(- position.direction_to(playerBody.position), throwDist, throwSpeed, throwVelocityMod)


func _physics_process(delta: float) -> void:
	
	if independentTheo:
		
		#Resets because active forces should be applied each tick
		forces = Vector2(0,0)
		
		if playerBody in pickupDetector.get_overlapping_bodies() and pickReady:
			pickUp()
		else:
			pickReady = true
		
		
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
		move_and_slide()
