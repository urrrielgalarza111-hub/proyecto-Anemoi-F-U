extends CanvasLayer

@export var speed_effect_color_rect: ColorRect

var intensidad_bunny_hop: float = 0.0
var dash_activo: bool = false


func _ready() -> void:
	speed_effect_color_rect.material.set_shader_parameter("effect_power", 0.0)
	speed_effect_color_rect.material.set_shader_parameter("dash_lateral", 0.0)
	speed_effect_color_rect.material.set_shader_parameter("dash_side", 0.0)
	speed_effect_color_rect.material.set_shader_parameter("tunnel_offset", Vector2.ZERO)


func establecer_direccion_dash(
	lateral: float,
	desplazamiento: Vector2,
	lado: float
) -> void:
	speed_effect_color_rect.material.set_shader_parameter(
		"dash_lateral",
		clampf(lateral, 0.0, 1.0)
	)

	speed_effect_color_rect.material.set_shader_parameter(
		"dash_side",
		clampf(lado, -1.0, 1.0)
	)

	speed_effect_color_rect.material.set_shader_parameter(
		"tunnel_offset",
		desplazamiento
	)


func establecer_intensidad_bunny_hop(intensidad: float) -> void:
	intensidad_bunny_hop = clampf(intensidad, 0.0, 1.0)

	if not dash_activo:
		speed_effect_color_rect.material.set_shader_parameter(
			"effect_power",
			intensidad_bunny_hop
		)


func activar_efecto(intensidad: float = 1.0) -> void:
	dash_activo = true

	speed_effect_color_rect.material.set_shader_parameter(
		"effect_power",
		clampf(intensidad, 0.0, 1.0)
	)


func desactivar_efecto() -> void:
	dash_activo = false

	speed_effect_color_rect.material.set_shader_parameter(
		"dash_lateral",
		0.0
	)

	speed_effect_color_rect.material.set_shader_parameter(
		"dash_side",
		0.0
	)

	speed_effect_color_rect.material.set_shader_parameter(
		"tunnel_offset",
		Vector2.ZERO
	)

	speed_effect_color_rect.material.set_shader_parameter(
		"effect_power",
		intensidad_bunny_hop
	)
