extends CharacterBody3D
class_name Enemigo_basico_maniqui

@export_category("Atributos")
@export var vida: float = 100.0
@export var daño: float = 10.0
@export var velocidad: float = 5.0

@export_category("Físicas")
@export var gravedad: float = 20.0


func _physics_process(delta: float) -> void:
	movimiento(delta)

	if not is_on_floor():
		velocity.y -= gravedad * delta
	else:
		velocity.y = 0.0

	move_and_slide()


func movimiento(delta: float) -> void:
	pass


func recibir_danio(cantidad: float) -> void:
	vida -= cantidad
	print("Daño recibido: ", cantidad, " | Vida: ", vida)

	if vida <= 0.0:
		Morir()


func Morir() -> void:
	queue_free()


func ataque(body: CharacterBody3D) -> void:
	pass
