extends Logger
## A script error inside an awaited step ends only that step, and the test would go
## on and pass. This marks the test as failed instead.

var _test: WeakRef


func _init(test: SceneTree) -> void:
	_test = weakref(test)


func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	var test: Object = _test.get_ref()
	if error_type == Logger.ERROR_TYPE_SCRIPT and test:
		test.set_deferred("failed", true)
