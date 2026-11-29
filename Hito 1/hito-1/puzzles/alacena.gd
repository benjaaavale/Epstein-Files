extends Node3D

## Alacena empotrada: se abre sola cuando se resuelve un puzzle.
## Lo que guarda no se puede tomar ni leer hasta que la puerta se abre.

const SONIDO := preload("res://sonidos/crujido_1.wav")

@export var contenido: NodePath
@export var contenido_2: NodePath

@onready var puerta: Node3D = $Bisagra

var _capas: Dictionary = {}


func _ready() -> void:
	await get_tree().process_frame
	for ruta in [contenido, contenido_2]:
		_bloquear_objeto(get_node_or_null(ruta))


func abrir() -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = SONIDO
	p.pitch_scale = 0.8
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	
	var t := create_tween()
	t.tween_property(puerta, "rotation_degrees:y", -110.0, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	for ruta in [contenido, contenido_2]:
		_habilitar_objeto(get_node_or_null(ruta))


func _bloquear_objeto(n: Node) -> void:
	if n == null:
		return
	if n is Item:
		(n as Item).interact_zone.collision_layer = 0
	elif n is CollisionObject3D:
		_capas[n] = (n as CollisionObject3D).collision_layer
		(n as CollisionObject3D).collision_layer = 0


func _habilitar_objeto(n: Node) -> void:
	if n == null:
		return
	if n is Item:
		(n as Item).interact_zone.collision_layer = 4
	elif n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = _capas.get(n, 4)
