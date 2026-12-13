extends Node

## Global hitstop service. Briefly slows the whole game on impactful hits.
## Registered as an autoload named "Hitstop".

var _timer: Timer
var _active: bool = false
var _previous_time_scale: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.ignore_time_scale = true
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_timer.timeout.connect(_end)
	add_child(_timer)


func request(frames: int) -> void:
	if frames <= 0:
		return

	var duration := float(frames) / 60.0
	var remaining := _timer.time_left if _active else 0.0

	if not _active:
		_previous_time_scale = Engine.time_scale
	_active = true
	Engine.time_scale = 0.05
	_timer.start(maxf(duration, remaining))


func _end() -> void:
	_active = false
	Engine.time_scale = _previous_time_scale
