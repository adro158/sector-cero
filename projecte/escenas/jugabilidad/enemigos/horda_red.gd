extends RefCounted

## Multijugador, en los clientes: lo que hace falta para dibujar la horda que
## manda el anfitrión (estado_red.gd) sin que vaya a saltos. Con los ids se
## sabe dónde estaba cada enemigo en el estado anterior, y de ahí sale la
## velocidad con la que sigue andando hasta el siguiente (sin ella, la horda
## iba a saltos, 20 por segundo; Adam, 18/11). El tiempo entre dos estados es
## el del anfitrión (sus pasos de física), no el de llegada, que varía con la
## red. También guarda el aviso rojo de embestida de cada uno, para poder
## esquivar al troyano también allí.
##
## Hasta el 09/12 estaba dentro de gestor_enemigos.gd, que pasaba de las ~200
## líneas. Como la embestida (embestida_horda.gd), va por índice, el mismo que
## la posición en el gestor.
##
## Sin class_name: el gestor lo carga con preload.

## Segundos desde el último estado que la horda sigue andando sola. Si el
## anfitrión se para (eligiendo una mejora, en la derrota), los estados dejan
## de llegar: pasado este rato, la horda se para también.
const SIGUE_ANDANDO := 0.15

var _avisos := PackedFloat32Array()
var _velocidades := PackedVector2Array()
## Dónde estaba cada id en el estado de ahora y en el anterior.
var _ahora := {}
var _anterior := {}
## El paso de física del anfitrión en el último estado.
var _paso := 0
var _desde_estado := 0.0


func _init(maximo: int) -> void:
	_velocidades.resize(maximo)


## Llega un estado: paso es el paso de física del anfitrión y avisos, el aviso
## de embestida de cada vivo. Devuelve los segundos del anfitrión desde el
## anterior, para anotar() la velocidad de cada uno.
func empezar(paso: int, avisos: PackedFloat32Array) -> float:
	var segundos := (paso - _paso) / float(Engine.physics_ticks_per_second)
	_paso = paso
	_desde_estado = 0.0
	_anterior = _ahora
	_ahora = {}
	_avisos = avisos
	return segundos


## Un enemigo del estado: dónde está y, si ya estaba en el anterior, con qué
## velocidad sigue. Más rápido que maxima es que ha reaparecido en otro sitio:
## ese no se mueve hasta el siguiente.
func anotar(indice: int, id: int, posicion: Vector2, segundos: float, maxima: float) -> void:
	_ahora[id] = posicion
	_velocidades[indice] = Vector2.ZERO
	if _anterior.has(id) and segundos > 0.0:
		var velocidad: Vector2 = (posicion - _anterior[id]) / segundos
		if velocidad.length() < maxima:
			_velocidades[indice] = velocidad


## Cada paso de física: si aún sigue andando sola (no ha pasado SIGUE_ANDANDO
## desde el último estado).
func sigue_andando(delta: float) -> bool:
	_desde_estado += delta
	return _desde_estado < SIGUE_ANDANDO


func velocidad(indice: int) -> Vector2:
	return _velocidades[indice]


func aviso(indice: int) -> float:
	return _avisos[indice] if indice < _avisos.size() else 0.0
