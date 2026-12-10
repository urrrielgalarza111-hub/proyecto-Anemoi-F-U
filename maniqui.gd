extends CharacterBody3D

@export_category("Atributos")
@export var vida: float = 100.0
@export var daño: float = 10.0
@export var velocidad: float = 5.0

@export_category("Seguimiento")
@export var aceleracion: float = 12.0
@export var distancia_minima: float = 1.5
@export var velocidad_giro: float = 8.0

@export_category("Físicas")
@export var gravedad: float = 20.0

@export_category("Jugador")
@export var jugador: CharacterBody3D


func _ready() -> void:
	add_to_group("enemigos")


func _physics_process(delta: float) -> void:
	movimiento(delta)

	if not is_on_floor():
		velocity.y -= gravedad * delta
	else:
		velocity.y = 0.0

	move_and_slide()


func movimiento(delta: float) -> void:
	if not is_instance_valid(jugador):
		frenar(delta)
		return

	var direccion: Vector3 = jugador.global_position - global_position
	direccion.y = 0.0

	if direccion.length() <= distancia_minima:
		frenar(delta)
		return

	direccion = direccion.normalized()

	velocity.x = move_toward(
		velocity.x,
		direccion.x * velocidad,
		aceleracion * delta
	)

	velocity.z = move_toward(
		velocity.z,
		direccion.z * velocidad,
		aceleracion * delta
	)

	var rotacion_objetivo: float = atan2(direccion.x, direccion.z)

	rotation.y = lerp_angle(
		rotation.y,
		rotacion_objetivo,
		1.0 - exp(-velocidad_giro * delta)
	)


func frenar(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, aceleracion * delta)
	velocity.z = move_toward(velocity.z, 0.0, aceleracion * delta)


func recibir_danio(cantidad: float) -> void:
	vida = maxf(vida - cantidad, 0.0)

	print("MANIQUÍ | Daño: ", cantidad, " | Vida: ", vida)

	if vida <= 0.0:
		Morir()


func Morir() -> void:
	vida = 100.0
	print("MANIQUÍ: vida restaurada")


func ataque(_body: CharacterBody3D) -> void:
	pass
