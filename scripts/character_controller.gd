extends CharacterBody2D

const SPEED = 50.0
const JUMP_FORCE = -500.0

const AIR_RESISTANCE = 0.01
const FRICTION = 0.3

const GRAVITY_STRENGTH:Vector2 = Vector2(0,20)
var zeroG:bool = false

var forces:Vector2

const coyoteMax:float = 0.2
var coyoteTracker:float
var onFloor:bool

var dashing:bool

var throwRecoilDist:float = 50
var throwRecoilSpeed:float = 500
var throwRecoilVelocityMod:float = 0.7

var holdingTheo:bool = true
@onready var Theo:Node2D = $"../Theo/TheoCharacterBody2D"
@onready var selfSprite:Sprite2D = $"Sprite2D"
var throwStartDist:float = 5

var noTheoSprite = load("res://assets/madeline_side_no_theo.png")
var withTheoSprite = load("res://assets/madeline_side_theo.png")

func _ready() -> void:
	floor_max_angle = 45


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






func _physics_process(delta: float) -> void:
	
	#Get joystick direction
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")	
	
	#Be a lil generous with the whole on floor thing
	if is_on_floor():
		coyoteTracker = 0
		onFloor = true
	else:
		coyoteTracker += delta
		onFloor = (coyoteTracker < coyoteMax)
	
	
	
	
	if Input.is_action_just_pressed("throw") and holdingTheo:
		dash(-get_local_mouse_position(), throwRecoilDist, throwRecoilSpeed, throwRecoilVelocityMod)
		holdingTheo = false
		selfSprite.texture = noTheoSprite
		
		Theo.position = (position + get_local_mouse_position().normalized() * throwStartDist)
		Theo.throw()
	
	
	
	#Resets because active forces should be applied each tick
	forces = Vector2(0,0)
	
	if zeroG:
		pass
	
	#gravity
	else:
		#if dashing in normal gravity, 
		if dashing:
			pass
		
		else:
			
			# Add the gravity.
			forces += GRAVITY_STRENGTH
			
			#The stuff that should happen on floor
			if onFloor:
				
				#Ground friction
				forces.x += -FRICTION * velocity.x
				
				# Get the input direction and handle the movement/deceleration.
				
				if direction.x:
					forces.x += SPEED * direction.x
				
				# Handle jump.
				if Input.is_action_just_pressed("jump"):
					forces.y += JUMP_FORCE
				
			
			#Air resistance
			forces += - AIR_RESISTANCE * velocity
		
	#Regardless of gravity, but in zero g adding directly to velocity is also fine
	#Apply f = ma
	velocity += forces * delta * 60
	
	selfSprite.flip_h = velocity.x < 0
	
	move_and_slide()
