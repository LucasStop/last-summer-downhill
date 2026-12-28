class_name Controls
extends RefCounted
## Ações da seção 5 do GDD, no teclado e no controle. Adaptado do Templo Torto:
## aqui não há mouse, e frear também vale no gatilho esquerdo. Trocar tecla é da US-15.

## Qualquer controle: o número que o sistema dá a cada um varia.
const ANY_GAMEPAD: int = -1
const DEADZONE: float = 0.2
const KEYS: Dictionary[StringName, Array] = {
	&"virar_esquerda": [KEY_A],
	&"virar_direita": [KEY_D],
	&"frear": [KEY_S, KEY_SPACE],
	&"jogar": [KEY_E],
	&"olhar_tras": [KEY_Q],
	&"pausar": [KEY_ESCAPE],
	&"pegar": [KEY_SPACE],
}
const BUTTONS: Dictionary[StringName, JoyButton] = {
	&"jogar": JOY_BUTTON_A,
	&"olhar_tras": JOY_BUTTON_Y,
	&"pausar": JOY_BUTTON_START,
	&"pegar": JOY_BUTTON_A,
}
## Eixo e sentido: o analógico vira, o gatilho freia.
const AXES: Dictionary[StringName, Array] = {
	&"virar_esquerda": [JOY_AXIS_LEFT_X, -1.0],
	&"virar_direita": [JOY_AXIS_LEFT_X, 1.0],
	&"frear": [JOY_AXIS_TRIGGER_LEFT, 1.0],
}


static func register() -> void:
	for action: StringName in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, DEADZONE)
		for key: Key in KEYS[action]:
			var event: InputEventKey = InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
		if BUTTONS.has(action):
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.device = ANY_GAMEPAD
			button.button_index = BUTTONS[action]
			InputMap.action_add_event(action, button)
		if AXES.has(action):
			var motion: InputEventJoypadMotion = InputEventJoypadMotion.new()
			motion.device = ANY_GAMEPAD
			motion.axis = AXES[action][0]
			motion.axis_value = AXES[action][1]
			InputMap.action_add_event(action, motion)


## Volante de -1 (esquerda) a 1 (direita), do teclado ou do analógico.
static func virar() -> float:
	return Input.get_axis(&"virar_esquerda", &"virar_direita")


static func frear() -> bool:
	return Input.is_action_pressed(&"frear")


## Segurar e pegar, no carrinho dividido.
static func pegar() -> bool:
	return Input.is_action_pressed(&"pegar")
