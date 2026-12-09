extends Node

## La cartera en la cuenta (09/12): los bits, las skins conseguidas, el pase y
## las misiones, iguales en cualquier ordenador y en la web. Hasta entonces la
## cartera (cartera.gd, de Alan) solo se guardaba en cada sitio, y en la web,
## sin nada conseguido, la skin elegida salía como la original (Adam: «he
## cambiado la skin desde mi ordenador ... he ido a la web pues no tenia la
## skin cambiada»).
##
## Como las opciones (cuenta_opciones.gd): al entrar en la cuenta se baja la de
## la cuenta y sustituye a la de aquí; si la cuenta aún no tiene, se sube la
## de aquí. Después, cada vez que la cartera se guarda (al acabar una partida,
## al comprar...) se sube entera, como texto (tabla cartera, plan_cuentas.md).
##
## Hasta haberla bajado no se sube nada: si no, una cartera vacía (la de la web
## la primera vez) pisaría la de la cuenta. Si una subida falla (sin conexión),
## se apunta, y al volver a entrar gana la de aquí, que es la más nueva.
##
## Hijo de cuenta.gd, que es quien habla con Supabase. Sin class_name: se
## carga con preload.

const Cartera := preload("res://globales/cartera.gd")
## Lo que no se ha podido subir y de quién es la cartera de aquí, aparte de la
## cuenta y de la propia cartera.
const RUTA := "user://cartera_cuenta.cfg"
## Lo que se espera tras guardarse antes de subir: varias seguidas, juntas.
const ESPERA_SUBIR := 2.0

var _cuenta: Node
var _fichero := ConfigFile.new()
## Si ya se ha mirado la de la cuenta en esta sesión.
var _bajada := false
var _bajando := false
var _subida_pedida := false


func _ready() -> void:
	_cuenta = get_parent()
	_fichero.load(RUTA)
	BusEventos.sesion_cambiada.connect(_al_entrar)
	# La cartera la crea Transicion después de la cuenta.
	_conectar.call_deferred()


func _conectar() -> void:
	if _activa():
		Cartera.actual.guardada.connect(_al_guardar)


## Sin cartera o con la de prueba (cartera=demo, la de la defensa), nada.
func _activa() -> bool:
	return Cartera.actual != null and not "cartera=demo" in OS.get_cmdline_user_args()


func _al_entrar(nombre: String) -> void:
	if nombre == "":
		_bajada = false
		return
	# sesion_cambiada llega también al renovar la sesión cada hora: solo una
	# vez por sesión. Si falla (sin conexión), en la siguiente renovación.
	if _bajada or _bajando or _cuenta.nombre != nombre or not _activa():
		return
	_bajando = true
	var respuesta: Dictionary = await _cuenta.pedir(HTTPClient.METHOD_GET,
		"/rest/v1/cartera?usuario=eq.%s&select=texto" % _cuenta.usuario(), null)
	_bajando = false
	if respuesta.codigo != 200 or not respuesta.datos is Array:
		return
	_bajada = true
	var usuario: String = _cuenta.usuario()
	var duena: String = _fichero.get_value("cartera", "de", "")
	if _fichero.get_value("cartera", "pendiente", "") == usuario:
		# Lo de aquí no llegó a subirse: es lo más nuevo.
		_subir()
	elif not respuesta.datos.is_empty():
		Cartera.actual.poner_texto(respuesta.datos[0].texto)
		_apuntar(usuario, "")
	else:
		# La cuenta aún no tiene: se queda con la de aquí (lo jugado sin
		# cuenta), salvo que sea de otra cuenta, que no se le da a esta.
		if duena != "" and duena != usuario:
			Cartera.actual.poner_texto("")
		_subir()


func _al_guardar() -> void:
	if not _bajada or _subida_pedida or _cuenta.nombre == "":
		return
	_subida_pedida = true
	# El cuarto argumento: cuenta también en pausa.
	await get_tree().create_timer(ESPERA_SUBIR, true, false, true).timeout
	_subida_pedida = false
	_subir()


## La de aquí, a la cuenta: crea la fila o la cambia.
func _subir() -> void:
	var usuario: String = _cuenta.usuario()
	if usuario == "":
		return
	var respuesta: Dictionary = await _cuenta.pedir(HTTPClient.METHOD_POST, "/rest/v1/cartera?on_conflict=usuario",
		{"usuario": usuario, "texto": Cartera.actual.texto()}, "resolution=merge-duplicates,return=minimal")
	var bien: bool = respuesta.codigo >= 200 and respuesta.codigo < 300
	_apuntar(usuario, "" if bien else usuario)


## De quién es la cartera de aquí y si le falta subir algo.
func _apuntar(de: String, pendiente: String) -> void:
	_fichero.set_value("cartera", "de", de)
	_fichero.set_value("cartera", "pendiente", pendiente)
	_fichero.save(RUTA)
