class_name SceneButton extends MainMenuButton


@export var scene_name: SceneManager.LoadableScene = SceneManager.LoadableScene.FREEPLAY


func accept() -> bool:
	SceneManager.switch_to(scene_name)
	return true
