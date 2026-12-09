extends Node

## En el anfitrión: lo que se junta para el estado y cómo se manda a cada
## cliente, 20 veces por segundo, con lo que tiene cerca (estado_red.gd). El
## reloj y la experiencia son lo último que avisó el bus; las muertes y los
## golpes, los que ha habido desde el estado anterior (van con el siguiente,
## para los efectos y los números de daño de los clientes).
##
## Hasta el 24/11 estaba dentro de partida_red.gd, que pasaba de las ~200
## líneas. Sin class_name: lo crea partida_red.gd con preload.

const Red := preload("res://globales/red.gd")
const EstadoRed := preload("res://escenas/red/estado_red.gd")
## El estado, cada 3 pasos de física: 20 veces por segundo.
const CADA := 3
## Lo más que va en cada estado de muertes y de golpes. Con un arma de área
## golpeando a decenas a la vez no hace falta mandarlos todos.
const MAXIMO_MUERTES := 150
const MAXIMO_GOLPES := 40

## Los jugadores por su id de la red: el mismo diccionario que el de
## partida_red.gd (lo pone él al preparar la partida).
var por_id := {}
var _pasos := 0
var _reloj := []
var _experiencia := []
var _muertes := []
var _golpes := []


func _ready() -> void:
	BusEventos.tiempo_partida.connect(_al_cambiar_reloj)
	BusEventos.experiencia_cambiada.connect(_al_cambiar_experiencia)
	BusEventos.enemigo_muerto.connect(_al_morir_enemigo)


## Al preparar la partida (partida_red.gd): los golpes, de cada objetivo.
func conectar() -> void:
	for objetivo in get_tree().get_nodes_in_group("objetivos"):
		objetivo.enemigo_danado.connect(_al_danar_enemigo)


func _physics_process(_delta: float) -> void:
	var red: Node = Red.actual
	if not red.en_red() or not red.es_anfitrion():
		return
	_pasos += 1
	if _pasos % CADA != 0 or por_id.is_empty():
		return
	# A cada cliente el suyo, centrado en su jugador.
	for id in por_id:
		if id != 1:
			var centro: Vector2 = por_id[id].global_position
			red.enviar_estado(EstadoRed.del_anfitrion(get_tree(), por_id, _reloj, _experiencia, _muertes, _golpes, centro), id)
	_muertes = []
	_golpes = []


func _al_cambiar_reloj(segundos: float, duracion: float) -> void:
	_reloj = [segundos, duracion]


func _al_cambiar_experiencia(actual: int, necesaria: int, nivel: int) -> void:
	_experiencia = [actual, necesaria, nivel]


## En los clientes, las muertes las avisa estado_red.gd: aquí solo las del
## anfitrión.
func _al_morir_enemigo(posicion: Vector2, tipo: String) -> void:
	if Red.actual.es_anfitrion() and _muertes.size() < MAXIMO_MUERTES:
		_muertes.append([posicion, tipo])


func _al_danar_enemigo(posicion: Vector2, cantidad: float, resistencia: float) -> void:
	if _golpes.size() < MAXIMO_GOLPES:
		_golpes.append([posicion, cantidad, resistencia])
