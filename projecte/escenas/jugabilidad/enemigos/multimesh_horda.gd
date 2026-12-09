extends RefCounted

## Prepara el MultiMeshInstance2D que dibuja toda la horda de un tipo con una
## sola llamada de dibujado: un cuadrado por enemigo, todos con la misma
## textura (o tira de fotogramas) y el mismo material (horda.gdshader). Lo que
## cambia de uno a otro va en sus datos propios (custom data), que escribe
## gestor_enemigos.gd cada paso.
##
## Hasta el 09/12 estaba dentro de gestor_enemigos.gd, que pasaba de las ~200
## líneas.
##
## Sin class_name: el gestor lo carga con preload.

const MATERIAL_HORDA := preload("res://medios/shaders/horda.tres")


static func preparar(horda: MultiMeshInstance2D, datos: DatosTipoEnemigo, maximo: int) -> void:
	var malla := QuadMesh.new()
	malla.size = Vector2(datos.tamano, datos.tamano)

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	# Los datos propios de cada enemigo son su destello y, en los que embisten,
	# el aviso. Los lee el shader. Hay que activarlo antes de fijar el número de
	# instancias.
	multimesh.use_custom_data = true
	multimesh.mesh = malla
	multimesh.instance_count = maximo
	multimesh.visible_instance_count = 0

	horda.multimesh = multimesh
	# Una copia del material por tipo: cada uno tiene sus fotogramas y su
	# velocidad de animación.
	var material: ShaderMaterial = MATERIAL_HORDA.duplicate()
	horda.material = material
	horda.texture = datos.textura
	if datos.animacion != null:
		horda.texture = datos.animacion
		# Los fotogramas son cuadrados: caben tantos como el ancho entre el alto.
		material.set_shader_parameter("fotogramas", float(datos.animacion.get_width() / datos.animacion.get_height()))
		material.set_shader_parameter("fotogramas_por_segundo", datos.fotogramas_por_segundo)
	horda.modulate = Color.WHITE if datos.textura else datos.color
	horda.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
