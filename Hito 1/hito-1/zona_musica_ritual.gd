extends Area3D

@export var volumen_maximo_db := -4.0
@export var tiempo_entrada := 1.2
@export var tiempo_salida := 2.5

@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

var _tween: Tween = null


func _ready() -> void:
	audio.volume_db = -80.0
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _es_jugador(body: Node3D) -> bool:
	return body.name == "Player" or body.is_in_group("player")


func _on_body_entered(body: Node3D) -> void:
	if not _es_jugador(body):
		return
	if _tween != null:
		_tween.kill()
	if not audio.playing:
		audio.play()
	_tween = create_tween()
	_tween.tween_property(audio, "volume_db", volumen_maximo_db, tiempo_entrada).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_body_exited(body: Node3D) -> void:
	if not _es_jugador(body):
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(audio, "volume_db", -80.0, tiempo_salida).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.finished.connect(func():
		if audio.volume_db <= -79.0:
			audio.stop()
	)
