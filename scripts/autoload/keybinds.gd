extends Node


var binds: Dictionary


func _ready() -> void:
	Config.value_changed.connect(_on_value_changed)
	update_bindings()


func update_bindings() -> void:
	binds = Config.get_value('gameplay', 'binds')
	for prefix: StringName in binds.keys():
		for key: StringName in binds[prefix].keys():
			var action: StringName = &'%s_%s' % [prefix, key]
			for input: InputEvent in InputMap.action_get_events(action):
				if input is InputEventKey:
					InputMap.action_erase_event(action, input)

			for binding: Key in binds[prefix][key]:
				var event: InputEventKey = InputEventKey.new()
				event.keycode = binding
				InputMap.action_add_event(action, event)


func _on_value_changed(section: String, key: String, _value: Variant) -> void:
	if section != 'gameplay' and key != 'binds':
		return

	update_bindings()
