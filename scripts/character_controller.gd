extends CharacterBody2D

const SPEED = 100.0
const JUMP_FORCE = -1500.0

const AIR_RESISTANCE = 0.01
const FRICTION = 0.2

const GRAVITYSTRENGTH:Vector2 = Vector2(0,100)
var zeroG:bool = false

var forces:Vector2

const coyoteMax:float = 0.2
var coyoteTracker:float
var onFloor:bool

var dashing:bool

var throwRecoilDist:float = 100
var throwRecoilSpeed:float = 1000
var throwRecoilVelocityMod:float = 0.7

var holdingTheo:bool = true
@onready var Theo:Node2D = $"../Theo/CharacterBody2D"
var throwStartDist:float = 50


func _ready() -> void:
	floor_max_angle = 45


##[param direction] gets normalised. [param carryThrough] is the percentage of velocity from the dash that will be maintained
func dash(character: CharacterBody2D, direction: Vector2, distance: float, speed: float, carryThrough:float):
	
	if zeroG:
		character.velocity += speed * direction.normalized() 
	else:
		character.velocity = speed * direction.normalized()
	
	character.dashing = true
	
	var dashTime = distance/speed
	await get_tree().create_timer(dashTime).timeout
	
	character.dashing = false
	character.velocity = character.velocity * carryThrough



func throw(direction: Vector2, distance: float, speed: float, carryThrough:float):
	Theo.position = (position + direction.normalized() * throwStartDist)
	dash(Theo,direction,distance,speed,carryThrough)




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
		dash(self, -get_local_mouse_position(), throwRecoilDist, throwRecoilSpeed, throwRecoilVelocityMod)
		throw(get_local_mouse_position(), throwRecoilDist, throwRecoilSpeed, throwRecoilVelocityMod)
	
	
	
	if zeroG:
		pass
	
	#gravity
	else:
		#if dashing in normal gravity, 
		if dashing:
			pass
		
		else:
			#Resets because active forces should be applied each tick
			forces = Vector2(0,0)
			
			# Add the gravity.
			forces += GRAVITYSTRENGTH
			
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
			
			#Apply f = ma
			velocity += forces * delta * 60
	
	move_and_slide()
