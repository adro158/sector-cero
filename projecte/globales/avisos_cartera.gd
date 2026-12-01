extends RefCounted

## Lo que el menú principal (de Adam) enseña de la cartera (de Alan, 01/12;
## issue #35): la misión de hoy debajo de los personajes, con su barra, y el
## número del aviso sobre COLECCIÓN. Aparte de cartera.gd para que ese no
## crezca más. Se usa así:
##
##   const AvisosCartera := preload("res://globales/avisos_cartera.gd")
##   var mision := AvisosCartera.mision_de_hoy(Cartera.actual)
##   var numero := AvisosCartera.numero(Cartera.actual)
##
## Sin class_name: se carga con preload.

const Misiones := preload("res://globales/misiones.gd")


## La misión de hoy para el menú: la primera diaria sin hacer o, si están
## todas hechas, la última. {texto, progreso, objetivo, hecha}, o {} si no
## hay cartera. Al llamarla se renuevan las misiones si ha cambiado el día.
static func mision_de_hoy(cartera: Node) -> Dictionary:
	if cartera == null:
		return {}
	var diarias: Array = cartera.misiones().filter(func(mision): return mision.tipo == "diaria")
	if diarias.is_empty():
		return {}
	var elegida: Dictionary = diarias.back()
	for mision in diarias:
		if not mision.hecha:
			elegida = mision
			break
	return {"texto": elegida.texto, "progreso": elegida.progreso, "objetivo": elegida.objetivo, "hecha": elegida.hecha}


## El número del aviso sobre COLECCIÓN: lo que hay sin ver. Son los niveles
## del pase subidos desde la última vez que se abrió la pestaña PASE, más las
## misiones hechas desde la última vez que se abrió MISIONES. 0: sin aviso.
static func numero(cartera: Node) -> int:
	if cartera == null:
		return 0
	var pase: Dictionary = cartera.pase()
	var fichero: ConfigFile = cartera._fichero
	var vistas: Array = fichero.get_value("misiones", "vistas", [])
	var hechas: Array = fichero.get_value("misiones", "hechas", [])
	return maxi(pase.nivel - pase.visto, 0) + hechas.filter(func(id): return not id in vistas).size()


## La pestaña MISIONES se ha visto: las hechas de ahora ya no cuentan en el
## aviso (las del pase las marca cartera.ver_pase).
static func ver_misiones(cartera: Node) -> void:
	var fichero: ConfigFile = cartera._fichero
	var hechas: Array = fichero.get_value("misiones", "hechas", [])
	if hechas != fichero.get_value("misiones", "vistas", []):
		fichero.set_value("misiones", "vistas", hechas.duplicate())
		cartera._guardar()
