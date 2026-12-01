extends CharacterBody3D

@export var move_speed: float = 4.0
@export var acceleration: float = 14.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.006

@onready var camera_pivot: Node3D = $CameraPivot

var mobile_controls: Control
var camera_pitch: float = -0.16

func _ready() -> void:
    mobile_controls = get_tree().current_scene.get_node_or_null("MobileControls")
    camera_pivot.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    var move_input := Vector2.ZERO
    var look_delta := Vector2.ZERO

    if mobile_controls and mobile_controls.has_method("get_move_vector"):
        move_input = mobile_controls.get_move_vector()
        look_delta = mobile_controls.consume_look_delta()
    else:
        move_input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

    camera_pivot.rotation.y -= look_delta.x * look_sensitivity
    camera_pitch = clampf(camera_pitch - look_delta.y * look_sensitivity, -0.75, 0.25)
    camera_pivot.rotation.x = camera_pitch

    var camera_yaw := camera_pivot.global_rotation.y
    var forward := Vector3(sin(camera_yaw), 0.0, -cos(camera_yaw))
    var right := Vector3(-forward.z, 0.0, forward.x)
    var direction := (right * move_input.x + forward * move_input.y).normalized()

    var target_velocity := direction * move_speed
    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()
