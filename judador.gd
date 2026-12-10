
extends CharacterBody3D

@export var velocidad: float = 13.0
@export var desaceleracion_suelo: float = 25.0
@export var desaceleracion_aire: float = 7.0
@export var control_aire: float = 9.0
@export var fuerza_salto: float = 10.0
@export var multiplicador_caida: float = 1.8
@export var sensivilidad_mause: float = 0.0015

@export_group("Bunny Hop")
@export var ventana_bunny_hop: float = 0.20
@export var max_saltos_bunny_hop: int = 7
@export var tiempo_buffer_salto_suelo: float = 0.15

@export_group("Efectos Bunny Hop")
@export var velocidad_cambio_efectos_bunny_hop: float = 6.0

@export_group("Salto Vertical")
@export var multiplicador_gravedad_subida: float = 1.15

@export_group("Salto según duración")
@export var tiempo_maximo_salto_mantenido: float = 0.18
@export var aceleracion_horizontal_salto: float = 3.0
@export var multiplicador_gravedad_salto_corto: float = 2.0

@export_group("Aceleración Progresiva")
@export var tiempo_aceleracion_movimiento: float = 0.20
@export var aceleracion_cambio_direccion_suelo: float = 35.0
@export var aceleracion_cambio_direccion_aire: float = 40.0

@export_group("Dash")
@export var velocidad_dash: float = 30.0
@export var velocidad_dash_aereo: float = 30.0
@export var duracion_dash: float = 0.50
@export var desaceleracion_post_dash: float = 1.2
@export var desaceleracion_post_dash_suelo: float = 70.0
@export var cooldown_dash: float = 0.25
@export var cooldown_dash_tierra: float = 1.5

@export_group("Parkour Pared")
@export var tiempo_adherencia_pared: float = 0.5
@export var velocidad_deslizamiento_lento: float = 2.5
@export var velocidad_deslizamiento_medio: float = 5.0
@export var velocidad_deslizamiento_pared: float = 8.0
@export var tiempo_gracia_pared: float = 0.25
@export var fuerza_salto_pared: float = 9.0

@export var empuje_lateral_pared: float = 15.0
@export var empuje_direccional_salto_pared: float = 8.0
@export var max_saltos_pared: int = 3
@export var umbral_suelo_plano: float = 0.9

@export_group("Respuesta del Salto de Pared")
@export var tiempo_buffer_salto_pared: float = 0.18
@export var espera_reenganche_pared: float = 0.06

@export_group("Impulso de Salida Wall Run")
@export var multiplicador_velocidad_salida_wallrun: float = 1.12
@export var empuje_lateral_wallrun: float = 22.0
@export var empuje_direccional_wallrun: float = 12.0

@export_group("Atracción en el Salto de Pared")
@export var fuerza_atraccion_pared: float = 15.0
@export_range(0.1, 0.95, 0.05) var porcentaje_inicio_atraccion_pared: float = 0.65

@export_group("Suavizado de Atracción")
@export_range(0.0, 1.0, 0.05) var porcentaje_fuerza_atraccion_al_tocar_pared: float = 0.50
@export var distancia_contacto_estimada_pared: float = 0.40
@export var rango_reduccion_atraccion_pared: float = 1.0

@export_group("Adhesión y Momentum")
@export_range(0.0, 1.0, 0.05) var umbral_direccion_enganche: float = 0.15

@export_group("Wall Run")
@export var duracion_wallrun: float = 3.0
@export var velocidad_minima_wallrun: float = 12.0
@export_range(0.0, 1.0, 0.05) var gravedad_wallrun: float = 0.15
@export var velocidad_caida_wallrun: float = 1.5
@export var fuerza_adhesion_wallrun: float = 8.0
@export var inclinacion_camara_wallrun: float = 12.0
@export var suavizado_inclinacion_wallrun: float = 8.0

@export_group("Pivoteo de Cámara")
@export var inclinacion_pivoteo_movimiento: float = 1.5
@export var suavizado_pivoteo_movimiento: float = 14.0

@export_group("Ataque en Picada")
@export var ventana_doble_pulsacion_picada: float = 0.30
@export var velocidad_picada: float = 45.0

@export_group("Shake de Caída")
@export var altura_minima_shake_caida: float = 4.0
@export var altura_maxima_shake_caida: float = 20.0
@export var intensidad_shake_caida: float = 0.28
@export var frecuencia_shake_caida: float = 65.0
@export var duracion_shake_caida: float = 0.30

@export_group("Impacto de Picada")
@export var multiplicador_intensidad_shake_picada: float = 2.2
@export var multiplicador_frecuencia_shake_picada: float = 1.4
@export var multiplicador_duracion_shake_picada: float = 1.4

@export_group("FOV Dinámico")
@export var fov_extra_dash: float = 20.0
@export var velocidad_cambio_fov: float = 10.0

@onready var camara_3d: Camera3D = $cabeza/Camera3D
@onready var efecto_dash: Node = get_node_or_null("../efecto dash")

var pitch: float = 0.0
var gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var fov_base: float = 75.0

var tiempo_presion_movimiento: float = 0.0
var direccion_aceleracion_anterior: Vector3 = Vector3.ZERO

var salto_vertical_activo: bool = false
var tiempo_salto_mantenido_restante: float = 0.0
var direccion_impulso_salto: Vector3 = Vector3.ZERO

var contador_bunny_hop: int = 0
var tiempo_bunny_hop_restante: float = 0.0
var buffer_salto_suelo_restante: float = 0.0

var intensidad_visual_bunny_hop: float = 0.0

var esta_dasheando: bool = false
var vino_de_dash: bool = false
var tiempo_dash_restante: float = 0.0
var tiempo_cooldown_dash: float = 0.0
var tiempo_cooldown_dash_tierra: float = 0.0
var puede_dash_aire: bool = true
var direccion_dash: Vector3 = Vector3.ZERO
var dash_es_aereo: bool = false

var en_pared: bool = false
var pared_agotada: bool = false
var tiempo_en_pared: float = 0.0
var tiempo_gracia_pared_restante: float = 0.0
var saltos_pared_restantes: int = 3
var normal_pared_actual: Vector3 = Vector3.ZERO

var habilitado_enganche_pared: bool = false
var buffer_salto_pared_restante: float = 0.0

var atraccion_pared_pendiente: bool = false
var atraccion_pared_activa: bool = false
var altura_inicio_salto_pared: float = 0.0
var altura_activacion_atraccion: float = 0.0
var direccion_atraccion_pared: Vector3 = Vector3.ZERO

var atraccion_salto_desde_wallrun: bool = false

var haciendo_wallrun: bool = false
var tiempo_wallrun_restante: float = 0.0
var normal_wallrun: Vector3 = Vector3.ZERO
var wallrun_agotado: bool = false
var inclinacion_camara_objetivo: float = 0.0

var inclinacion_pivoteo_actual: float = 0.0

# Variables de la picada.
var picada_activa: bool = false
var tiempo_segunda_pulsacion_picada: float = 0.0

# Variables del shake de caída.
var posicion_base_camara: Vector3 = Vector3.ZERO
var altura_maxima_caida: float = 0.0
var tiempo_shake_caida: float = 0.0
var intensidad_actual_shake: float = 0.0
var frecuencia_actual_shake: float = 0.0
var fase_shake_caida: float = 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	saltos_pared_restantes = max_saltos_pared
	fov_base = camara_3d.fov
	posicion_base_camara = camara_3d.position
	altura_maxima_caida = global_position.y

	if is_instance_valid(efecto_dash):
		efecto_dash.call("establecer_intensidad_bunny_hop", 0.0)


func _obtener_multiplicador_bunny_hop() -> float:
	var rapidez_horizontal := Vector3(velocity.x, 0.0, velocity.z).length()

	if rapidez_horizontal < 1.0:
		return 1.0

	match contador_bunny_hop:
		2:
			return 1.20
		3:
			return 1.30
		4:
			return 1.40
		5:
			return 1.50
		6:
			return 1.60
		7:
			return 1.70
		_:
			return 1.0


func _obtener_intensidad_visual_bunny_hop() -> float:
	var rapidez_horizontal := Vector3(velocity.x, 0.0, velocity.z).length()

	if rapidez_horizontal < 1.0:
		return 0.0

	match contador_bunny_hop:
		2:
			return 0.10
		3, 4:
			return 0.20
		5, 6, 7:
			return 0.35
		_:
			return 0.0


func _actualizar_efecto_bunny_hop(delta: float) -> void:
	var intensidad_objetivo := _obtener_intensidad_visual_bunny_hop()

	var suavizado := 1.0 - exp(
		-velocidad_cambio_efectos_bunny_hop * delta
	)

	intensidad_visual_bunny_hop = lerpf(
		intensidad_visual_bunny_hop,
		intensidad_objetivo,
		suavizado
	)

	if is_instance_valid(efecto_dash):
		efecto_dash.call(
			"establecer_intensidad_bunny_hop",
			intensidad_visual_bunny_hop
		)


func _actualizar_fov(delta: float) -> void:
	var intensidad_fov := intensidad_visual_bunny_hop

	if esta_dasheando:
		intensidad_fov = 1.0

	var objetivo_fov := fov_base + fov_extra_dash * intensidad_fov
	var suavizado := 1.0 - exp(-velocidad_cambio_fov * delta)

	camara_3d.fov = lerpf(
		camara_3d.fov,
		objetivo_fov,
		suavizado
	)


func _actualizar_shake_caida(delta: float) -> void:
	if tiempo_shake_caida > 0.0:
		tiempo_shake_caida = maxf(
			tiempo_shake_caida - delta,
			0.0
		)

		fase_shake_caida += delta * frecuencia_actual_shake

		var progreso := tiempo_shake_caida / maxf(
			duracion_shake_caida,
			0.01
		)

		var envolvente := progreso * progreso

		var desplazamiento := Vector3(
			sin(fase_shake_caida * 1.7),
			cos(fase_shake_caida * 2.3),
			sin(fase_shake_caida * 1.2)
		)

		camara_3d.position = (
			posicion_base_camara
			+ desplazamiento * intensidad_actual_shake * envolvente
		)
	else:
		camara_3d.position = posicion_base_camara
		intensidad_actual_shake = 0.0
		frecuencia_actual_shake = 0.0


func _iniciar_shake_caida(
	altura_caida: float,
	impacto_picada: bool = false
) -> void:
	if altura_caida < altura_minima_shake_caida and not impacto_picada:
		return

	var rango_altura := maxf(
		altura_maxima_shake_caida - altura_minima_shake_caida,
		0.01
	)

	var progreso := clampf(
		(altura_caida - altura_minima_shake_caida) / rango_altura,
		0.0,
		1.0
	)

	intensidad_actual_shake = intensidad_shake_caida * (
		0.65 + progreso * 0.75
	)

	frecuencia_actual_shake = frecuencia_shake_caida
	tiempo_shake_caida = duracion_shake_caida

	if impacto_picada:
		intensidad_actual_shake *= multiplicador_intensidad_shake_picada
		frecuencia_actual_shake *= multiplicador_frecuencia_shake_picada
		tiempo_shake_caida *= multiplicador_duracion_shake_picada

	fase_shake_caida = 0.0


func _actualizar_inclinacion_camara(delta: float) -> void:
	var objetivo_final := (
		inclinacion_camara_objetivo
		+ inclinacion_pivoteo_actual
	)

	var velocidad_suavizado := suavizado_inclinacion_wallrun

	if absf(inclinacion_pivoteo_actual) > deg_to_rad(0.05):
		velocidad_suavizado = suavizado_pivoteo_movimiento

	var suavizado := 1.0 - exp(
		-velocidad_suavizado * delta
	)

	camara_3d.rotation.z = lerp_angle(
		camara_3d.rotation.z,
		objetivo_final,
		suavizado
	)


func _procesar_pivoteo_movimiento() -> void:
	if Input.is_action_pressed("Mover_derecha"):
		inclinacion_pivoteo_actual = -deg_to_rad(
			inclinacion_pivoteo_movimiento
		)
	elif Input.is_action_pressed("Mover_izquierda"):
		inclinacion_pivoteo_actual = deg_to_rad(
			inclinacion_pivoteo_movimiento
		)
	else:
		inclinacion_pivoteo_actual = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * sensivilidad_mause)

		pitch = clamp(
			pitch - event.relative.y * sensivilidad_mause,
			deg_to_rad(-89),
			deg_to_rad(89)
		)

		camara_3d.rotation.x = pitch

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _es_pared_vertical() -> bool:
	if not is_on_wall() or is_on_floor():
		return false

	return abs(get_wall_normal().y) < 0.2


func _soltar_pared(activar_gracia: bool = true) -> void:
	en_pared = false
	tiempo_en_pared = 0.0

	if activar_gracia:
		pared_agotada = true
		tiempo_gracia_pared_restante = tiempo_gracia_pared


func _detener_wallrun(bloquear_pared: bool = true) -> void:
	if haciendo_wallrun and bloquear_pared:
		wallrun_agotado = true

	haciendo_wallrun = false
	tiempo_wallrun_restante = 0.0
	normal_wallrun = Vector3.ZERO
	inclinacion_camara_objetivo = 0.0


func _iniciar_picada() -> void:
	if picada_activa or is_on_floor():
		return

	picada_activa = true

	# Impulso vertical inmediato hacia el suelo.
	velocity.y = -velocidad_picada

	# La picada interrumpe las mecánicas de adherencia a paredes.
	_soltar_pared(false)
	_detener_wallrun(false)

	atraccion_pared_pendiente = false
	atraccion_pared_activa = false
	direccion_atraccion_pared = Vector3.ZERO
	atraccion_salto_desde_wallrun = false

	salto_vertical_activo = false
	tiempo_salto_mantenido_restante = 0.0

	# Si se inicia durante un Dash, lo termina.
	if esta_dasheando:
		esta_dasheando = false

		if is_instance_valid(efecto_dash):
			efecto_dash.call("desactivar_efecto")


func _obtener_direccion_salto_pared(desde_wallrun: bool = false) -> Vector3:
	var normal := normal_pared_actual
	normal.y = 0.0
	normal = normal.normalized()

	if normal.length_squared() < 0.001:
		return Vector3.ZERO

	var fuerza_repulsion := empuje_lateral_pared
	var fuerza_direccional := empuje_direccional_salto_pared

	if desde_wallrun:
		fuerza_repulsion = empuje_lateral_wallrun
		fuerza_direccional = empuje_direccional_wallrun

	var impulso := normal * fuerza_repulsion

	if desde_wallrun:
		var direccion_lateral := 0.0

		if Input.is_action_pressed("Mover_derecha"):
			direccion_lateral += 1.0

		if Input.is_action_pressed("Mover_izquierda"):
			direccion_lateral -= 1.0

		if direccion_lateral != 0.0:
			var lateral := transform.basis.x
			lateral.y = 0.0
			lateral = lateral.normalized()

			impulso += (
				lateral
				* direccion_lateral
				* fuerza_direccional
			)

	return impulso


func _ejecutar_salto_pared() -> void:
	var salto_desde_wallrun := haciendo_wallrun

	if not salto_desde_wallrun:
		saltos_pared_restantes -= 1

	buffer_salto_pared_restante = 0.0
	buffer_salto_suelo_restante = 0.0

	pared_agotada = false
	en_pared = false
	tiempo_en_pared = 0.0

	if salto_desde_wallrun:
		wallrun_agotado = true

	_detener_wallrun(false)

	tiempo_gracia_pared_restante = espera_reenganche_pared
	habilitado_enganche_pared = true

	velocity.y = fuerza_salto_pared
	salto_vertical_activo = false
	tiempo_salto_mantenido_restante = 0.0

	var normal := normal_pared_actual
	normal.y = 0.0
	normal = normal.normalized()

	direccion_atraccion_pared = -normal

	atraccion_salto_desde_wallrun = salto_desde_wallrun
	atraccion_pared_pendiente = true
	atraccion_pared_activa = false
	altura_inicio_salto_pared = global_position.y

	var altura_maxima := (
		fuerza_salto_pared * fuerza_salto_pared
	) / (2.0 * maxf(gravedad, 0.01))

	var porcentaje_activacion := (
		porcentaje_inicio_atraccion_pared
		if salto_desde_wallrun
		else 0.30
	)

	altura_activacion_atraccion = (
		altura_maxima * porcentaje_activacion
	)

	if salto_desde_wallrun:
		velocity.x *= multiplicador_velocidad_salida_wallrun
		velocity.z *= multiplicador_velocidad_salida_wallrun

	var impulso_pared := _obtener_direccion_salto_pared(
		salto_desde_wallrun
	)

	velocity.x += impulso_pared.x
	velocity.z += impulso_pared.z


func _obtener_multiplicador_atraccion_pared(direccion_atraccion: Vector3) -> float:
	var direccion_rayo := direccion_atraccion
	direccion_rayo.y = 0.0
	direccion_rayo = direccion_rayo.normalized()

	if direccion_rayo.length_squared() < 0.001:
		return 1.0

	var origen_rayo := global_position + Vector3.UP * 1.0
	var distancia_contacto := maxf(distancia_contacto_estimada_pared, 0.0)
	var rango_reduccion := maxf(rango_reduccion_atraccion_pared, 0.01)
	var longitud_rayo := distancia_contacto + rango_reduccion
	var destino_rayo := origen_rayo + direccion_rayo * longitud_rayo

	var parametros := PhysicsRayQueryParameters3D.create(origen_rayo, destino_rayo)
	parametros.exclude = [get_rid()]

	var resultado := get_world_3d().direct_space_state.intersect_ray(parametros)

	if resultado.is_empty():
		return 1.0

	var distancia_pared := origen_rayo.distance_to(resultado.position)

	var progreso := clampf(
		(distancia_pared - distancia_contacto) / rango_reduccion,
		0.0,
		1.0
	)

	return lerpf(
		porcentaje_fuerza_atraccion_al_tocar_pared,
		1.0,
		progreso
	)


func _puede_iniciar_wallrun(direccion: Vector3) -> bool:
	if is_on_floor() or esta_dasheando or wallrun_agotado or picada_activa:
		return false

	if not _es_pared_vertical():
		return false

	if not habilitado_enganche_pared:
		return false

	if not Input.is_action_pressed("Mover_adelante"):
		return false

	var movimiento_lateral := (
		Input.is_action_pressed("Mover_derecha")
		or Input.is_action_pressed("Mover_izquierda")
	)

	if not movimiento_lateral:
		return false

	var normal := get_wall_normal()
	normal.y = 0.0
	normal = normal.normalized()

	if normal.length_squared() < 0.001:
		return false

	if direccion.dot(-normal) < 0.25:
		return false

	var velocidad_horizontal := Vector3(velocity.x, 0.0, velocity.z).length()

	return velocidad_horizontal >= velocidad_minima_wallrun


func _iniciar_wallrun() -> void:
	normal_wallrun = get_wall_normal()
	normal_wallrun.y = 0.0
	normal_wallrun = normal_wallrun.normalized()

	normal_pared_actual = normal_wallrun

	haciendo_wallrun = true
	tiempo_wallrun_restante = duracion_wallrun
	en_pared = false
	tiempo_en_pared = 0.0
	vino_de_dash = false
	salto_vertical_activo = false
	tiempo_salto_mantenido_restante = 0.0

	var normal_local_x := normal_wallrun.dot(transform.basis.x)

	inclinacion_camara_objetivo = (
		signf(normal_local_x) * deg_to_rad(inclinacion_camara_wallrun)
	)


func _procesar_wallrun(delta: float, direccion: Vector3) -> void:
	if not _es_pared_vertical():
		_detener_wallrun(false)
		return

	var normal_actual := get_wall_normal()
	normal_actual.y = 0.0
	normal_actual = normal_actual.normalized()

	if normal_actual.dot(normal_wallrun) < 0.75:
		normal_wallrun = normal_actual
		tiempo_wallrun_restante = duracion_wallrun

	normal_pared_actual = normal_wallrun

	var normal_local_x := normal_wallrun.dot(transform.basis.x)

	inclinacion_camara_objetivo = (
		signf(normal_local_x) * deg_to_rad(inclinacion_camara_wallrun)
	)

	if buffer_salto_pared_restante > 0.0:
		_ejecutar_salto_pared()
		return

	tiempo_wallrun_restante -= delta

	if tiempo_wallrun_restante <= 0.0:
		_detener_wallrun(true)
		velocity.y = minf(velocity.y, -velocidad_caida_wallrun)
		return

	var tangente := -transform.basis.z
	tangente -= normal_wallrun * tangente.dot(normal_wallrun)
	tangente.y = 0.0

	if tangente.length_squared() < 0.001:
		tangente = velocity
		tangente -= normal_wallrun * tangente.dot(normal_wallrun)
		tangente.y = 0.0

	if tangente.length_squared() < 0.001:
		_detener_wallrun(false)
		return

	tangente = tangente.normalized()

	var velocidad_horizontal_actual := Vector3(velocity.x, 0.0, velocity.z)

	if velocidad_horizontal_actual.length_squared() > 0.01:
		if tangente.dot(velocidad_horizontal_actual) < 0.0:
			tangente = -tangente

	var rapidez := maxf(
		velocidad_horizontal_actual.length(),
		velocidad_minima_wallrun
	)

	velocity.x = tangente.x * rapidez
	velocity.z = tangente.z * rapidez

	velocity.y -= gravedad * gravedad_wallrun * delta
	velocity.y = maxf(velocity.y, -velocidad_caida_wallrun)

	velocity.x += -normal_wallrun.x * fuerza_adhesion_wallrun * delta
	velocity.z += -normal_wallrun.z * fuerza_adhesion_wallrun * delta


func _physics_process(delta: float) -> void:
	# DETECTAR LA DOBLE PULSACIÓN DE ESPACIO EN EL AIRE.
	if tiempo_segunda_pulsacion_picada > 0.0:
		tiempo_segunda_pulsacion_picada = maxf(
			tiempo_segunda_pulsacion_picada - delta,
			0.0
		)

	if is_on_floor():
		tiempo_segunda_pulsacion_picada = 0.0
	elif Input.is_action_just_pressed("Saltar") and not picada_activa:
		if tiempo_segunda_pulsacion_picada > 0.0:
			tiempo_segunda_pulsacion_picada = 0.0
			_iniciar_picada()
		else:
			tiempo_segunda_pulsacion_picada = ventana_doble_pulsacion_picada

	# BUFFER DEL SALTO DESDE EL SUELO.
	if Input.is_action_just_pressed("Saltar"):
		buffer_salto_suelo_restante = tiempo_buffer_salto_suelo
	elif buffer_salto_suelo_restante > 0.0:
		buffer_salto_suelo_restante = maxf(
			buffer_salto_suelo_restante - delta,
			0.0
		)

	# VENTANA DEL BUNNY HOP.
	if tiempo_bunny_hop_restante > 0.0:
		tiempo_bunny_hop_restante = maxf(
			tiempo_bunny_hop_restante - delta,
			0.0
		)

		if tiempo_bunny_hop_restante <= 0.0:
			contador_bunny_hop = 0

	# BUFFER DE SALTO DE PARED.
	if Input.is_action_just_pressed("Saltar"):
		buffer_salto_pared_restante = tiempo_buffer_salto_pared
	elif buffer_salto_pared_restante > 0.0:
		buffer_salto_pared_restante = maxf(
			buffer_salto_pared_restante - delta,
			0.0
		)

	# RESTABLECER ESTADO AL TOCAR EL SUELO.
	if is_on_floor():
		puede_dash_aire = true
		saltos_pared_restantes = max_saltos_pared
		pared_agotada = false
		tiempo_gracia_pared_restante = 0.0
		habilitado_enganche_pared = false
		buffer_salto_pared_restante = 0.0

		atraccion_pared_pendiente = false
		atraccion_pared_activa = false
		direccion_atraccion_pared = Vector3.ZERO
		atraccion_salto_desde_wallrun = false

		salto_vertical_activo = false
		tiempo_salto_mantenido_restante = 0.0
		_soltar_pared(false)
		_detener_wallrun(false)
		wallrun_agotado = false

	if not is_on_wall():
		_soltar_pared(false)

		if not haciendo_wallrun:
			wallrun_agotado = false

	if tiempo_cooldown_dash > 0.0:
		tiempo_cooldown_dash -= delta

	if tiempo_cooldown_dash_tierra > 0.0:
		tiempo_cooldown_dash_tierra -= delta

	if tiempo_gracia_pared_restante > 0.0:
		tiempo_gracia_pared_restante = maxf(
			tiempo_gracia_pared_restante - delta,
			0.0
		)
	elif pared_agotada and not is_on_wall():
		pared_agotada = false

	# DIRECCIÓN DE MOVIMIENTO.
	var direccion := Vector3.ZERO

	if Input.is_action_pressed("Mover_adelante"):
		direccion -= transform.basis.z
	if Input.is_action_pressed("Mover_atras"):
		direccion += transform.basis.z
	if Input.is_action_pressed("Mover_derecha"):
		direccion += transform.basis.x
	if Input.is_action_pressed("Mover_izquierda"):
		direccion -= transform.basis.x

	direccion = direccion.normalized()

	# SALTO NORMAL Y BUNNY HOP CON BUFFER.
	if buffer_salto_suelo_restante > 0.0 and is_on_floor():
		var rapidez_antes_del_salto := Vector3(
			velocity.x,
			0.0,
			velocity.z
		).length()

		if rapidez_antes_del_salto >= 1.0:
			if tiempo_bunny_hop_restante > 0.0 and contador_bunny_hop > 0:
				contador_bunny_hop = mini(
					contador_bunny_hop + 1,
					max_saltos_bunny_hop
				)
			else:
				contador_bunny_hop = 1
		else:
			contador_bunny_hop = 0

		buffer_salto_suelo_restante = 0.0
		tiempo_bunny_hop_restante = 0.0

		velocity.y = fuerza_salto
		salto_vertical_activo = true
		tiempo_salto_mantenido_restante = tiempo_maximo_salto_mantenido

		if direccion.length_squared() > 0.001:
			direccion_impulso_salto = direccion
		else:
			direccion_impulso_salto = -transform.basis.z

		direccion_impulso_salto.y = 0.0
		direccion_impulso_salto = direccion_impulso_salto.normalized()

		habilitado_enganche_pared = true
		en_pared = false
		tiempo_en_pared = 0.0
		pared_agotada = false
		tiempo_gracia_pared_restante = espera_reenganche_pared

		atraccion_pared_pendiente = false
		atraccion_pared_activa = false
		direccion_atraccion_pared = Vector3.ZERO
		atraccion_salto_desde_wallrun = false

	# DASH.
	if Input.is_action_just_pressed("Dash") and not esta_dasheando and tiempo_cooldown_dash <= 0.0 and not picada_activa:
		var puede_usar := (
			(is_on_floor() and tiempo_cooldown_dash_tierra <= 0.0)
			or
			(not is_on_floor() and puede_dash_aire)
		)

		if puede_usar:
			dash_es_aereo = not is_on_floor()

			if is_on_floor():
				tiempo_cooldown_dash_tierra = cooldown_dash_tierra
			else:
				puede_dash_aire = false
				habilitado_enganche_pared = true

			_detener_wallrun(false)
			pared_agotada = false
			tiempo_gracia_pared_restante = 0.0
			_soltar_pared(false)

			var dir_impulso := direccion if direccion != Vector3.ZERO else -transform.basis.z
			dir_impulso.y = 0.0
			dir_impulso = dir_impulso.normalized()

			esta_dasheando = true

			var direccion_local_dash := global_transform.basis.inverse() * dir_impulso
			direccion_local_dash.y = 0.0
			direccion_local_dash = direccion_local_dash.normalized()

			var dash_lateral := 0.0
			var dash_side := 0.0
			var desplazamiento_tunel := Vector2.ZERO

			if absf(direccion_local_dash.z) < 0.1:
				dash_lateral = 1.0
				dash_side = -signf(direccion_local_dash.x)
			elif absf(direccion_local_dash.x) > 0.1:
				desplazamiento_tunel.x = signf(direccion_local_dash.x) * 0.17

			if is_instance_valid(efecto_dash):
				efecto_dash.call(
					"establecer_direccion_dash",
					dash_lateral,
					desplazamiento_tunel,
					dash_side
				)
				efecto_dash.call("activar_efecto", 0.4)

			vino_de_dash = true
			tiempo_dash_restante = duracion_dash
			tiempo_cooldown_dash = cooldown_dash
			direccion_dash = dir_impulso

			var velocidad_dash_actual := (
				velocidad_dash_aereo if dash_es_aereo else velocidad_dash
			)

			velocity.x = direccion_dash.x * velocidad_dash_actual
			velocity.z = direccion_dash.z * velocidad_dash_actual

	# MOVIMIENTO DURANTE EL DASH.
	if esta_dasheando:
		tiempo_dash_restante -= delta

		var velocidad_dash_actual := (
			velocidad_dash_aereo if dash_es_aereo else velocidad_dash
		)

		velocity.x = direccion_dash.x * velocidad_dash_actual
		velocity.z = direccion_dash.z * velocidad_dash_actual

		if not is_on_floor():
			velocity.y -= gravedad * 0.25 * delta

		if tiempo_dash_restante <= 0.0:
			esta_dasheando = false

			if is_instance_valid(efecto_dash):
				efecto_dash.call("desactivar_efecto")

			var factor_salida := 0.85 if not is_on_floor() else 0.10
			velocity.x *= factor_salida
			velocity.z *= factor_salida

	else:
		if picada_activa:
			# La picada mantiene el impulso horizontal existente.
			pass

		else:
			# ACTIVACIÓN DEL WALL RUN.
			if not haciendo_wallrun and _puede_iniciar_wallrun(direccion):
				_iniciar_wallrun()

			if haciendo_wallrun:
				_procesar_wallrun(delta, direccion)

			else:
				# DETECCIÓN DE PARED Y ADHESIÓN VOLUNTARIA EXISTENTE.
				if (
					_es_pared_vertical()
					and habilitado_enganche_pared
					and saltos_pared_restantes > 0
					and not pared_agotada
					and tiempo_gracia_pared_restante <= 0.0
					and not picada_activa
				):
					var normal_detectada := get_wall_normal()
					var normal_horizontal := Vector3(
						normal_detectada.x,
						0.0,
						normal_detectada.z
					).normalized()

					normal_pared_actual = normal_detectada
					var direccion_hacia_pared := direccion.dot(-normal_horizontal)

					if direccion_hacia_pared > umbral_direccion_enganche:
						if not en_pared:
							en_pared = true
							tiempo_en_pared = 0.0
							vino_de_dash = false
							salto_vertical_activo = false
							tiempo_salto_mantenido_restante = 0.0
					else:
						en_pared = false
						tiempo_en_pared = 0.0

				elif not _es_pared_vertical():
					en_pared = false
					tiempo_en_pared = 0.0

				# SALTO Y DESLIZAMIENTO DE PARED.
				if en_pared:
					var duracion_total := maxf(tiempo_adherencia_pared, 0.01)
					var duracion_fase := duracion_total / 3.0

					if (
						buffer_salto_pared_restante > 0.0
						and saltos_pared_restantes > 0
						and tiempo_en_pared <= duracion_total
					):
						_ejecutar_salto_pared()
					else:
						tiempo_en_pared += delta

						if tiempo_en_pared <= duracion_fase:
							velocity.y = -velocidad_deslizamiento_lento
						elif tiempo_en_pared <= duracion_fase * 2.0:
							velocity.y = -velocidad_deslizamiento_medio
						elif tiempo_en_pared <= duracion_total:
							velocity.y = -velocidad_deslizamiento_pared
						else:
							_soltar_pared(true)
							velocity.y = -velocidad_deslizamiento_pared
							velocity.x += normal_pared_actual.x * 2.5
							velocity.z += normal_pared_actual.z * 2.5

				else:
					# MOVIMIENTO NORMAL CON BONIFICACIÓN DE BUNNY HOP.
					var velocidad_actual := (
						velocidad * _obtener_multiplicador_bunny_hop()
					)

					var velocidad_horizontal := Vector3(
						velocity.x,
						0.0,
						velocity.z
					).length()

					if velocidad_horizontal <= velocidad_actual:
						vino_de_dash = false

					var freno_post_dash := (
						desaceleracion_post_dash_suelo
						if is_on_floor()
						else desaceleracion_post_dash
					)

					var freno_actual := (
						freno_post_dash
						if vino_de_dash
						else (
							desaceleracion_suelo
							if is_on_floor()
							else desaceleracion_aire
						)
					)

					if is_on_floor():
						if direccion != Vector3.ZERO:
							if (
								direccion_aceleracion_anterior.length_squared() > 0.001
								and direccion.dot(direccion_aceleracion_anterior) < 0.95
							):
								tiempo_presion_movimiento = 0.0

							tiempo_presion_movimiento += delta
							direccion_aceleracion_anterior = direccion
						else:
							tiempo_presion_movimiento = 0.0
							direccion_aceleracion_anterior = Vector3.ZERO

						var duracion_aceleracion := maxf(
							tiempo_aceleracion_movimiento,
							0.01
						)

						var progreso_aceleracion := clampf(
							tiempo_presion_movimiento / duracion_aceleracion,
							0.0,
							1.0
						)

						var velocidad_progresiva := velocidad_actual * progreso_aceleracion
						var velocidad_objetivo := direccion * velocidad_progresiva

						var velocidad_horizontal_actual := Vector3(
							velocity.x,
							0.0,
							velocity.z
						)

						if direccion != Vector3.ZERO:
							var aceleracion_actual := aceleracion_cambio_direccion_suelo

							if vino_de_dash and velocidad_horizontal > velocidad_actual:
								aceleracion_actual = control_aire

							velocidad_horizontal_actual = velocidad_horizontal_actual.move_toward(
								velocidad_objetivo,
								aceleracion_actual * delta
							)
						else:
							velocidad_horizontal_actual = velocidad_horizontal_actual.move_toward(
								Vector3.ZERO,
								freno_actual * delta
							)

						velocity.x = velocidad_horizontal_actual.x
						velocity.z = velocidad_horizontal_actual.z

					else:
						var velocidad_horizontal_actual := Vector3(
							velocity.x,
							0.0,
							velocity.z
						)

						if direccion != Vector3.ZERO:
							var velocidad_objetivo := direccion * velocidad_actual

							velocidad_horizontal_actual = velocidad_horizontal_actual.move_toward(
								velocidad_objetivo,
								aceleracion_cambio_direccion_aire * delta
							)
						else:
							velocidad_horizontal_actual = velocidad_horizontal_actual.move_toward(
								Vector3.ZERO,
								freno_actual * delta
							)

						velocity.x = velocidad_horizontal_actual.x
						velocity.z = velocidad_horizontal_actual.z

					# SALTO CON DISTANCIA VARIABLE MÁS CONTROLADA.
					if not is_on_floor():
						var gravedad_actual := gravedad

						if velocity.y > 0.0:
							if salto_vertical_activo:
								if (
									Input.is_action_pressed("Saltar")
									and tiempo_salto_mantenido_restante > 0.0
								):
									tiempo_salto_mantenido_restante = maxf(
										tiempo_salto_mantenido_restante - delta,
										0.0
									)

									gravedad_actual *= multiplicador_gravedad_subida

									if direccion.length_squared() > 0.001:
										velocity.x += (
											direccion.x
											* aceleracion_horizontal_salto
											* delta
										)

										velocity.z += (
											direccion.z
											* aceleracion_horizontal_salto
											* delta
										)
								else:
									tiempo_salto_mantenido_restante = 0.0
									gravedad_actual *= multiplicador_gravedad_salto_corto
						else:
							salto_vertical_activo = false
							tiempo_salto_mantenido_restante = 0.0
							gravedad_actual *= multiplicador_caida

						velocity.y -= gravedad_actual * delta

	# ACTIVAR LA SEGUNDA FASE AL ALCANZAR EL PORCENTAJE DE ALTURA.
	if atraccion_pared_pendiente and not picada_activa:
		var altura_actual := global_position.y - altura_inicio_salto_pared

		if altura_actual >= altura_activacion_atraccion:
			atraccion_pared_pendiente = false
			atraccion_pared_activa = true

	# ATRACCIÓN HACIA LA MISMA PARED DESDE LA QUE SALTASTE.
	if atraccion_pared_activa and not picada_activa:
		if velocity.y > 0.0:
			var direccion_atraccion := direccion_atraccion_pared
			direccion_atraccion.y = 0.0

			if direccion_atraccion.length_squared() > 0.001:
				direccion_atraccion = direccion_atraccion.normalized()

				var multiplicador := _obtener_multiplicador_atraccion_pared(
					direccion_atraccion
				)

				var fuerza_base := (
					fuerza_atraccion_pared
					if atraccion_salto_desde_wallrun
					else empuje_lateral_pared
				)

				var fuerza_actual := fuerza_base * multiplicador

				velocity.x += direccion_atraccion.x * fuerza_actual * delta
				velocity.z += direccion_atraccion.z * fuerza_actual * delta
		else:
			atraccion_pared_activa = false

	# LA PICADA IMPONE SU VELOCIDAD VERTICAL.
	if picada_activa:
		velocity.y = -velocidad_picada

	# ACTUALIZAR EL PIVOTEO.
	_procesar_pivoteo_movimiento()

	var estaba_en_suelo := is_on_floor()
	move_and_slide()

	# DETECTAR CAÍDAS Y ATERRIZAJES.
	if estaba_en_suelo and not is_on_floor():
		altura_maxima_caida = global_position.y

	elif not estaba_en_suelo and not is_on_floor():
		altura_maxima_caida = maxf(
			altura_maxima_caida,
			global_position.y
		)

	elif not estaba_en_suelo and is_on_floor():
		var altura_caida := altura_maxima_caida - global_position.y

		_iniciar_shake_caida(
			altura_caida,
			picada_activa
		)

		# La picada termina al tocar el suelo.
		picada_activa = false
		tiempo_segunda_pulsacion_picada = 0.0

		altura_maxima_caida = global_position.y

	if not estaba_en_suelo and is_on_floor():
		tiempo_bunny_hop_restante = ventana_bunny_hop

	_actualizar_shake_caida(delta)
	_actualizar_efecto_bunny_hop(delta)
	_actualizar_inclinacion_camara(delta)
	_actualizar_fov(delta)
