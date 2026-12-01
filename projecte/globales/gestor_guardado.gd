extends Node

## Persistencia: los récords de partida y las opciones del jugador. Se guardan
## en un ConfigFile, el formato de Godot para pares clave-valor por secciones:
## se lee y se escribe con una llamada y el fichero es texto legible.
##
## Vive en user://, la carpeta de datos del usuario que Godot reserva para cada
## juego (en Windows, %APPDATA%/Godot/app_userdata/Sector Cero). Dentro del
## ejecutable exportado res:// es de solo lectura.

signal opcion_cambiada(clave: String, valor: Variant)

const RUTA := "user://sector_cero.cfg"
## En "limite_fps": tantos como el refresco del monitor. No vale el vsync: con
## el driver de NVIDIA el juego pasa de 1000 fps aunque esté activado
## (bitácora, sesión 19).
const LIMITE_PANTALLA := -1
## Con «Reducir destellos», los destellos blancos y el glitch de la horda se
## multiplican por esto: se siguen notando los golpes, sin el fogonazo.
const DESTELLO_REDUCIDO := 0.3

const OPCIONES_POR_DEFECTO := {
	"volumen_general": 1.0,
	"volumen_musica": 0.6,
	"volumen_efectos": 0.8,
	# Callarse al cambiar de ventana (gestor_audio.gd, _notification).
	"silenciar_sin_foco": true,
	"pantalla_completa": false,
	"crt": true,
	# Fotogramas por segundo como mucho: LIMITE_PANTALLA (los del monitor, con
	# vsync), uno de la lista de panel_opciones.gd (30 a 240) o 0 (ilimitado).
	"limite_fps": LIMITE_PANTALLA,
	# El contador de fps en la partida (escenas/interfaz/contador_fps.gd).
	"contador_fps": false,
	# Accesibilidad: el blanco de los golpes más suave, sin tiempo de golpe y
	# el glitch de la horda más flojo (DESTELLO_REDUCIDO).
	"reducir_destellos": false,
	# Los números de daño: "todos", "rojos" (solo los golpes a una herramienta
	# a la que el malware resiste) o "ninguno".
	"numeros_dano": "todos",
	# Accesibilidad: la sacudida de la cámara y la vibración del mando
	# (controlador_jugador.gd, sacudir) se pueden quitar.
	"sacudir_camara": true,
	"vibracion": true,
	# Los consejos de las primeras partidas (escenas/interfaz/consejos.gd).
	"consejos": true,
	# Accesibilidad: los textos un 25 % más grandes (EstiloInterfaz.tamano_texto).
	"texto_grande": false,
	# Si sale el aviso de versión nueva (aviso_actualizacion.gd). Con él apagado
	# se puede seguir jugando una versión anterior sin que insista.
	"avisar_versiones": true,
	# Se elige en el menú principal (globales/dificultad.gd).
	"dificultad": "media",
	# La skin que lleva cada personaje, por su nombre: {"Mago": 12}. Sin él, la
	# original (1). La elige el armario (escenas/skins/, de Alan) y la lee
	# recursos/skins/datos_skin.gd, elegida(). Como las demás, se sube a la
	# cuenta.
	"skins": {},
	# Lo que lleva puesto del pase y los logros (de Alan, 19/11): título, marco,
	# estela, icono y tema del CRT, por su id (premios.gd). Lo lee
	# globales/premios.gd, perfil(), que solo deja lo que se tiene.
	"perfil": {},
	# La última versión cuyas novedades se han visto en el menú
	# (tarjeta_novedades.gd): mientras no sea la de ahora, sale NUEVO.
	"novedades_vistas": "",
}

## Los récords que se comparan al terminar cada partida. Son las mismas claves
## que trae el diccionario de partida_terminada.
const RECORDS := ["tiempo", "nivel", "eliminados"]
## Partidas que caben en el ranking.
const MAXIMO_RANKING := 10
## Las secciones del fichero con los récords y el ranking. Con la fase 2 una
## victoria pasa de unos 11 minutos a más de 15 y las de antes quedarían
## siempre delante, así que se empiezan de cero (decisión de Adam,
## 16/10/2026): esta versión usa secciones nuevas y no lee las viejas
## ("records" y "ranking"). No se borran porque las versiones anteriores, que
## comparten el fichero, siguen escribiendo en ellas.
const SECCION_RECORDS := "records_fase2"
const SECCION_RANKING := "ranking_fase2"

## Los récords que ha batido la última partida, para que la pantalla final los
## anuncie. Vacío en la primera partida: cualquier resultado sería un récord.
var records_batidos: Array[String] = []

var _fichero := ConfigFile.new()


func _ready() -> void:
	# La primera vez el fichero no existe y load devuelve un error: no pasa
	# nada, se usan los valores por defecto hasta que se guarde algo.
	_fichero.load(RUTA)
	# En la web la página siempre empieza en su ventana: el navegador solo deja
	# poner la pantalla completa justo después de un toque o un clic. Si se
	# quedara marcada, la casilla diría que sí sin estarlo (24/11).
	if OS.has_feature("web"):
		_fichero.set_value("opciones", "pantalla_completa", false)
	for clave in OPCIONES_POR_DEFECTO:
		_aplicar(clave, opcion(clave))
	BusEventos.partida_terminada.connect(_al_terminar_partida)


func opcion(clave: String) -> Variant:
	return _fichero.get_value("opciones", clave, OPCIONES_POR_DEFECTO[clave])


func cambiar_opcion(clave: String, valor: Variant) -> void:
	_fichero.set_value("opciones", clave, valor)
	_fichero.save(RUTA)
	_aplicar(clave, valor)
	opcion_cambiada.emit(clave, valor)


## Récords: tiempo, nivel y eliminados de la mejor partida en cada cosa, y los
## contadores partidas y victorias. Cero si todavía no hay ninguno.
func record(clave: String) -> float:
	return _fichero.get_value(SECCION_RECORDS, clave, 0)


## Las mejores partidas de este ordenador, ya ordenadas. Cada una es un
## diccionario con nombre, victoria, tiempo, nivel, eliminados, personaje,
## dificultad y fecha (las guardadas antes de que hubiera dificultades no la
## traen: eran de la media). No hay servidor: el ranking es local.
func ranking() -> Array:
	return _fichero.get_value(SECCION_RANKING, "partidas", [])


## Si la partida entraría en el ranking: para pedir el nombre solo entonces.
func entra_en_ranking(estadisticas: Dictionary) -> bool:
	# Las partidas en red tampoco (decisión de Adam, 13/11).
	if estadisticas.get("trucos", false) or estadisticas.get("en_red", false):
		return false
	var lista := ranking()
	return lista.size() < MAXIMO_RANKING or _va_antes(estadisticas, lista.back())


## Guarda la partida con el nombre y devuelve el puesto en que ha quedado.
func anadir_al_ranking(estadisticas: Dictionary, nombre: String) -> int:
	var entrada := {
		"nombre": nombre,
		"victoria": estadisticas.victoria,
		"tiempo": estadisticas.tiempo,
		"nivel": estadisticas.nivel,
		"eliminados": estadisticas.eliminados,
		"personaje": estadisticas.personaje,
		"dificultad": estadisticas.dificultad,
		"fecha": Time.get_date_string_from_system(),
		# En qué versión se jugó (Adam, 13/11): el equilibrio cambia de una a
		# otra. Las guardadas antes no la traen.
		"version": Version.ACTUAL,
	}
	var lista := ranking()
	lista.append(entrada)
	lista.sort_custom(_va_antes)
	_fichero.set_value(SECCION_RANKING, "partidas", lista.slice(0, MAXIMO_RANKING))
	_fichero.save(RUTA)
	return lista.find(entrada) + 1


## El orden del ranking: primero las victorias, de la dificultad más alta a la
## más baja y, en cada una, de la más rápida a la más lenta; después las
## derrotas, de la que más aguantó a la que menos. Hasta el 22/10 las
## victorias no miraban la dificultad: una en fácil iba delante de una en
## difícil un poco más lenta. Las partidas viejas sin dificultad cuentan como
## media.
static func _va_antes(a: Dictionary, b: Dictionary) -> bool:
	if a.victoria != b.victoria:
		return a.victoria
	if a.victoria:
		var orden := {"facil": 0, "media": 1, "dificil": 2}
		var dificultad_a: int = orden.get(a.get("dificultad", "media"), 1)
		var dificultad_b: int = orden.get(b.get("dificultad", "media"), 1)
		if dificultad_a != dificultad_b:
			return dificultad_a > dificultad_b
		return a.tiempo < b.tiempo
	return a.tiempo > b.tiempo


func _al_terminar_partida(estadisticas: Dictionary) -> void:
	# Con el menú de desarrollador se puede hacer cualquier cosa: no cuenta. En
	# red tampoco: la partida es de todos (decisión de Adam, 13/11).
	if estadisticas.get("trucos", false) or estadisticas.get("en_red", false):
		records_batidos.clear()
		return
	var habia_partidas := record("partidas") > 0
	records_batidos.clear()

	for clave in RECORDS:
		if estadisticas[clave] > record(clave):
			_fichero.set_value(SECCION_RECORDS, clave, estadisticas[clave])
			if habia_partidas:
				records_batidos.append(clave)

	_fichero.set_value(SECCION_RECORDS, "partidas", record("partidas") + 1)
	if estadisticas.victoria:
		_fichero.set_value(SECCION_RECORDS, "victorias", record("victorias") + 1)
	_fichero.save(RUTA)


func _aplicar(clave: String, valor: Variant) -> void:
	match clave:
		"volumen_general":
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), valor)
		"limite_fps":
			_limitar_fps(valor)
		"volumen_musica":
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Musica"), valor)
		"volumen_efectos":
			AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Efectos"), valor)
		"pantalla_completa":
			get_window().mode = Window.MODE_FULLSCREEN if valor else Window.MODE_WINDOWED
		# El filtro CRT lo aplica su propia capa al recibir opcion_cambiada.


## Sin pantalla (el simulador) no se limita: va lo más rápido que puede. En la
## web tampoco, porque el navegador ya dibuja al ritmo del monitor.
##
## Con «la pantalla», el vsync y, por si el driver no lo respeta, el tope a su
## refresco. Con un número o ilimitado, sin vsync: si no, en un monitor de
## 60 Hz el juego se quedaba en 60 aunque se eligiera 144 (05/11).
func _limitar_fps(limite: int) -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("web"):
		return
	var vsync := limite == LIMITE_PANTALLA
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if vsync:
		# Si el sistema no sabe el refresco, devuelve -1: entonces, 60.
		limite = roundi(DisplayServer.screen_get_refresh_rate())
		if limite <= 0:
			limite = 60
	Engine.max_fps = limite


## Lo que valen los destellos con la opción de reducirlos: 1 sin ella.
func destellos() -> float:
	return DESTELLO_REDUCIDO if opcion("reducir_destellos") else 1.0
