extends Control

# Left half: virtual joystick. Right half: camera swipe.
const JOYSTICK_RADIUS := 78.0
const JOYSTICK_DEADZONE := 0.12

var move_touch := -1
var look_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_position := Vector2.ZERO
var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < size.x * 0.48 and move_touch == -1:
                move_touch = event.index
                joystick_origin = _joystick_home()
                joystick_position = event.position
                _update_move(event.position)
            elif event.position.x >= size.x * 0.48 and look_touch == -1:
                look_touch = event.index
        else:
            if event.index == move_touch:
                move_touch = -1
                move_vector = Vector2.ZERO
            if event.index == look_touch:
                look_touch = -1
            queue_redraw()

    elif event is InputEventScreenDrag:
        if event.index == move_touch:
            joystick_position = event.position
            _update_move(event.position)
            queue_redraw()
        elif event.index == look_touch:
            look_delta += event.relative

func _joystick_home() -> Vector2:
    return Vector2(116.0, size.y - 120.0)

func _update_move(point: Vector2) -> void:
    var offset := point - joystick_origin
    if offset.length() > JOYSTICK_RADIUS:
        offset = offset.normalized() * JOYSTICK_RADIUS
    move_vector = offset / JOYSTICK_RADIUS
    if move_vector.length() < JOYSTICK_DEADZONE:
        move_vector = Vector2.ZERO
    move_vector.y = -move_vector.y

func get_move_vector() -> Vector2:
    return move_vector

func consume_look_delta() -> Vector2:
    var result := look_delta
    look_delta = Vector2.ZERO
    return result

func _draw() -> void:
    var home := _joystick_home()
    draw_circle(home, JOYSTICK_RADIUS, Color(0.2, 0.65, 0.9, 0.12))
    draw_arc(home, JOYSTICK_RADIUS, 0, TAU, 48, Color(0.55, 0.8, 1.0, 0.55), 3.0)
    var knob := joystick_position if move_touch != -1 else home
    draw_circle(knob, 30.0, Color(0.65, 0.82, 1.0, 0.55))
