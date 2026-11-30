extends CharacterBody2D

const SPEED = 50.0
const JUMP_FORCE = -500.0

const AIR_RESISTANCE = 0.01
const FRICTION = 0.3

const CAMERA_OFFSET_X = 20

const TETHER_MAX_LENGTH = 125
const TETHER_STRENGTH = 4
const REEL_STRENGTH = 150
var reeling:bool = false

const GRAVITY_STRENGTH:Vector2 = Vector2(0,20)
var zeroG:bool = false

var direction:Vector2
var forces:Vector2

const throwTimeout:float = 0.5
var throwTimeoutTracker:float

const reelFailTimeout:float = 2
var reelFailTimeoutTracker:float

const coyoteMax:float = 0.2
var coyoteTracker:float
var onFloor:bool

var dashing:bool



var throwRecoilDist:float = 50
var throwRecoilSpeed:float = 500
var throwRecoilVelocityMod:float = 0.2
var throwStartDist:float = 5


var reelDist:float = 100
var reelSpeed:float = 500
var reelVelocityMod:float = 0.8


var theoEntered:bool = false
var holdingTheo:bool = true
@onready var Theo:Node2D = $"../Theo/TheoCharacterBody2D"
@onready var selfSprite:AnimatedSprite2D = $"Sprite2D"
@onready var tether:Line2D = $"../Tether"

var noTheoSprite = load("res://assets/madeline_side_no_theo.png")
var withTheoSprite = load("res://assets/madeline_side_theo.png")

func spawnTheo():
	Theo.global_position = Vector2(1700,-500)
	Theo.dash(Vector2(-2,1), 0.01, 1200, 1)
	Theo.selfSprite.visible = true
	Theo.pickupDetector.get_child(0).set_deferred("disabled", false)

##[param direction] gets normalised. [param carryThrough] is the percentage of velocity from the dash that will be maintained
func dash(towards: Vector2, distance: float, speed: float, carryThrough:float):
	
	if zeroG:
		velocity += speed * towards.normalized() 
	else:
		velocity = speed * towards.normalized()
	
	dashing = true
	
	var dashTime = distance/speed
	await get_tree().create_timer(dashTime).timeout
	
	dashing = false
	velocity = velocity * carryThrough


func doTetherImpulse (impulse:Vector2):
	#
	##If same, both pulled
	#if zeroG == Theo.zeroG:
		#forces += impulse
		##Theo.add_impulse(-impulse)
	##If different, the floater gets pulled
	#elif Theo.zeroG:
		##Theo.add_impulse(-impulse)
		#pass
	#else:
	forces += impulse

func doTetherDash (point: Vector2, distance: float, speed: float, carryThrough:float):
	#If same, both pulled
	#if zeroG == Theo.zeroG:
		#dash(point, distance, speed, carryThrough)
		## Theo.dash(-point, distance, speed, carryThrough)
	#
	##If different, the floater gets pulled
	#elif Theo.zeroG:
		##Theo.dash(-point, distance, speed, carryThrough)
		#pass
	#else:
	dash(point, distance, speed, carryThrough)


func _ready() -> void:
	theoEntered = self.get_parent().get_meta("start_with_theo", false)



var facingLeft:bool = false
var walking:bool = false

func _process(delta: float) -> void:
	if absf(velocity.x) > 0.001:
		facingLeft = velocity.x < 0
	
	selfSprite.flip_h = facingLeft
	
	
	
	if holdingTheo and theoEntered:
		#Using direction and not velocity because dependent on player input
		if absf(direction.x) > 0.1:
			selfSprite.play("theo_walk")
		else:
			selfSprite.play("theo_default")
	else:
		if absf(direction.x) > 0.1:
			selfSprite.play("walk")
		else:
			selfSprite.play("default")
	
	
	
	var curOffset = get_node("Camera2D").offset
	get_node("Camera2D").offset = curOffset.lerp(Vector2(CAMERA_OFFSET_X * (-1 if facingLeft else 1), curOffset.y), 5 * delta)
	
	if not holdingTheo and theoEntered:
		tether.points = [Theo.position, position]
	else:
		tether.points = []
	
	


func _physics_process(delta: float) -> void:
	#Resets because active forces should be applied each tick
	forces = Vector2(0,0)
	
	# handle tether
	var tetherLength = (Theo.position - position).length()
	
	if not holdingTheo and tetherLength > TETHER_MAX_LENGTH:
		var dist = tetherLength - TETHER_MAX_LENGTH
		var impulse = TETHER_STRENGTH * dist * (Theo.position - position).normalized()
		doTetherImpulse(impulse)
	
	if reeling:
		var impulse = REEL_STRENGTH * (Theo.position - position).normalized()
		doTetherImpulse(impulse)
		if reelFailTimeoutTracker < 0:
			Theo.pickUp()
	
	
	
	
	#Get joystick direction
	direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	#Be a lil generous with the whole on floor thing
	if is_on_floor():
		coyoteTracker = 0
		onFloor = true
	else:
		coyoteTracker += delta
		onFloor = (coyoteTracker < coyoteMax)
		
	throwTimeoutTracker -= delta
	reelFailTimeoutTracker -= delta
	
	if Input.is_action_just_pressed("throw") and throwTimeoutTracker < 0 and theoEntered and not dashing:
		if holdingTheo:
			# dash(-get_local_mouse_position(), throwRecoilDist, throwRecoilSpeed, throwRecoilVelocityMod)
			Theo.position = (position + get_local_mouse_position().normalized() * throwStartDist)
			Theo.throw()
			holdingTheo = false
			throwTimeoutTracker = throwTimeout
		else:
			var toTheo:Vector2 = position.direction_to(Theo.position)
			doTetherDash(toTheo, reelDist, reelSpeed, reelVelocityMod)
			# Theo.selfCollider.disabled = true
			reelFailTimeoutTracker = reelFailTimeout
			reeling = true
	
	
	
	#4 physics cases
	if zeroG:
		if dashing:
			pass
		else:
			#Regardless of gravity, but in zero g adding directly to velocity is also fine
			#Apply f = ma
			velocity += forces * delta * 60
		
	else:
		if dashing:
			pass
		else:
			forces += GRAVITY_STRENGTH
			
			forces.x -= FRICTION * velocity.x
			forces.x += SPEED * direction.x
				
			if onFloor:
				if Input.is_action_just_pressed("jump"):
					forces.y += JUMP_FORCE
			
			forces -= AIR_RESISTANCE * velocity
			
			
			#Regardless of gravity, but in zero g adding directly to velocity is also fine
			#Apply f = ma
			velocity += forces * delta * 60
	
	move_and_slide()
