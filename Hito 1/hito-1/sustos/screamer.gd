extends CanvasLayer
class_name Screamer

## Screamer a pantalla completa: una cara palida con cuencas vacias se lanza
## contra la camara con un grito. Se dibuja sola (sin texturas) y se borra al terminar.

const GRITO := preload("res://assets varios/Assets importados/dragon-studio-scary-scream-401725.mp3")
const DURACION := 1.15

var _t := 0.0
var _cara: Control
var _fondo: ColorRect


## Lanza el screamer sobre la escena actual.
static func lanzar(arbol: SceneTree) -> Screamer:
	var s := Screamer.new()
	arbol.root.add_child.call_deferred(s)
	return s


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fondo = ColorRect.new()
	_fondo.color = Color(0.0, 0.0, 0.0)
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo)
	_cara = Control.new()
	_cara.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cara.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cara.draw.connect(_dibujar)
	add_child(_cara)
	var a := AudioStreamPlayer.new()
	a.stream = GRITO
	a.volume_db = 6.0
	add_child(a)
	a.play()


func _process(delta: float) -> void:
	_t += delta
	# parpadeo rojo/negro del fondo
	_fondo.color = Color(0.35, 0.0, 0.0) if int(_t * 22.0) % 3 == 0 else Color(0.0, 0.0, 0.0)
	_cara.queue_redraw()
	if _t > DURACION:
		# corte seco a blanco y fuera
		_cara.visible = false
		_fondo.color = Color(1, 1, 1, clampf(1.0 - (_t - DURACION) / 0.25, 0.0, 1.0))
		if _t > DURACION + 0.25:
			queue_free()


func _dibujar() -> void:
	var tam := _cara.size
	var k := clampf(_t / DURACION, 0.0, 1.0)
	# se abalanza: crece rapido y tiembla
	var escala := lerpf(0.9, 2.3, pow(k, 0.5)) * tam.y / 900.0
	var temblor := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 18.0 * escala
	var c := tam * 0.5 + temblor
	var palido := Color(0.82, 0.8, 0.74)
	var sombra := Color(0.45, 0.42, 0.4)
	# pelo negro detras
	_ovalo(c + Vector2(0, -40) * escala, Vector2(300, 420) * escala, Color(0.02, 0.02, 0.02))
	# cara
	_ovalo(c, Vector2(220, 320) * escala, palido)
	_ovalo(c + Vector2(0, 60) * escala, Vector2(170, 230) * escala, Color(palido.darkened(0.12), 0.6))
	# mejillas hundidas
	for lado: float in [-1.0, 1.0]:
		_ovalo(c + Vector2(115 * lado, 70) * escala, Vector2(45, 90) * escala, Color(sombra, 0.55))
	# cuencas de los ojos: negras, profundas, con un punto blanco minimo
	for lado: float in [-1.0, 1.0]:
		var ojo := c + Vector2(80 * lado, -50) * escala
		_ovalo(ojo, Vector2(70, 58) * escala, Color(sombra, 0.8))
		_ovalo(ojo + Vector2(0, 6) * escala, Vector2(52, 46) * escala, Color(0, 0, 0))
		_cara.draw_circle(ojo + Vector2(4 * lado, 8) * escala, 5.0 * escala, Color(1, 0.95, 0.9))
		# lagrimas negras
		_cara.draw_line(ojo + Vector2(0, 45) * escala, ojo + Vector2(6 * lado, 210) * escala, Color(0, 0, 0, 0.85), 7.0 * escala)
	# nariz: dos rendijas
	for lado: float in [-1.0, 1.0]:
		_ovalo(c + Vector2(14 * lado, 50) * escala, Vector2(7, 16) * escala, Color(0.05, 0.03, 0.03))
	# boca abierta en un grito, desencajada
	var apertura := lerpf(40.0, 150.0, minf(k * 2.5, 1.0))
	var boca := c + Vector2(0, 150 + apertura * 0.35) * escala
	_ovalo(boca, Vector2(70, apertura) * escala, Color(0.1, 0.0, 0.0))
	_ovalo(boca + Vector2(0, apertura * 0.15) * escala, Vector2(52, apertura * 0.8) * escala, Color(0, 0, 0))
	# dientes
	for i in 7:
		var x := (i - 3) * 17.0
		var arriba := boca + Vector2(x, -apertura * 0.92) * escala
		_cara.draw_colored_polygon(PackedVector2Array([
			arriba + Vector2(-7, 0) * escala, arriba + Vector2(7, 0) * escala, arriba + Vector2(0, 22) * escala]),
			Color(0.75, 0.7, 0.55))
	# grietas
	var grieta := Color(0.15, 0.05, 0.05, 0.8)
	_cara.draw_polyline(PackedVector2Array([c + Vector2(-30, -310) * escala, c + Vector2(-10, -230) * escala,
		c + Vector2(-40, -170) * escala, c + Vector2(-15, -110) * escala]), grieta, 4.0 * escala)
	_cara.draw_polyline(PackedVector2Array([c + Vector2(170, -120) * escala, c + Vector2(130, -90) * escala,
		c + Vector2(150, -20) * escala]), grieta, 3.0 * escala)
	# lineas de interferencia
	for i in 6:
		var y := randf() * tam.y
		_cara.draw_rect(Rect2(0, y, tam.x, randf_range(2, 10)), Color(1, 1, 1, randf_range(0.05, 0.2)))


func _ovalo(centro: Vector2, radios: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(centro + Vector2(cos(a) * radios.x, sin(a) * radios.y))
	_cara.draw_colored_polygon(pts, color)
