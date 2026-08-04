extends CanvasLayer


@export_range(0.0, 1.0, 0.001, "or_greater") var tween_length: float = 0.367

@onready var transition: ColorRect = $transition

var current_path: String = ""
var tween: Tween

signal scene_changed

enum LoadableScene {
	GAME,
	TITLE_SCREEN,
	MAIN_MENU,
	STORY_MODE,
	FREEPLAY,
	CHARACTER_SELECT,
	OPTIONS,
	CREDITS,
	FIRST_LAUNCH,
	GAME_OVER,
}

const SCENE_MAP: Dictionary[LoadableScene, StringName] = {
	LoadableScene.GAME: &'res://scenes/game/game.tscn',
	LoadableScene.TITLE_SCREEN: &'res://scenes/menus/title_screen.tscn',
	LoadableScene.MAIN_MENU: &'res://scenes/menus/main_menu.tscn',
	LoadableScene.STORY_MODE: &'res://scenes/menus/story_mode_menu.tscn',
	LoadableScene.FREEPLAY: &'res://scenes/menus/freeplay_menu.tscn',
	LoadableScene.CHARACTER_SELECT: &'res://scenes/menus/character_select.tscn',
	LoadableScene.OPTIONS: &'res://scenes/menus/options_menu.tscn',
	LoadableScene.CREDITS: &'res://scenes/menus/credits_menu.tscn',
	LoadableScene.FIRST_LAUNCH: &'res://scenes/menus/first_launch.tscn',
	LoadableScene.GAME_OVER: &'res://scenes/game/gameover.tscn',
}

func _ready() -> void:
	transition.material.set_shader_parameter(&"progress", 0.0)
	var window_size: Vector2 = transition.get_viewport_rect().size
	transition.size = window_size
	transition.pivot_offset = window_size / 2
	visible = false


func switch_to(scene_name: LoadableScene, use_transition: bool = true) -> void:
	switch_to_packed(load(SCENE_MAP[scene_name]), use_transition)

func switch_to_packed(scene: PackedScene, use_transition: bool = true) -> void:
	if not Config.get_value("interface", "scene_transitions"):
		use_transition = false

	var tree: SceneTree = get_tree()
	var killed: bool = is_instance_valid(tween) and tween.is_running()
	if killed:
		tween.kill()

	if use_transition:
		if is_instance_valid(tween) and tween.is_running():
			tween.kill()

		tree.current_scene.process_mode = Node.PROCESS_MODE_DISABLED
		visible = true
		transition.scale = Vector2.ONE
		tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(transition.material, ^"shader_parameter/progress", 1.0, tween_length)
		tween.tween_callback(func() -> void:
			transition.scale = Vector2.ONE * -1.0
			tree.change_scene_to_packed.call_deferred(scene)
			scene_changed.emit()

			tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(transition.material, ^"shader_parameter/progress", 0.0, tween_length)
			tween.tween_callback(func() -> void:
				visible = false)
		)
	else:
		if killed:
			transition.material.set_shader_parameter(&"progress", 0.0)
			visible = false

		tree.change_scene_to_packed.call_deferred(scene)
		scene_changed.emit()
