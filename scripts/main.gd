extends Node3D
## Entry point. Until Phase 1 it only shows the title and the build number.

const BUILD_INFO := "res://build_info.txt"

@onready var build_label: Label = $UI/Build


func _ready() -> void:
	var build := "dev"
	if FileAccess.file_exists(BUILD_INFO):
		build = FileAccess.get_file_as_string(BUILD_INFO).strip_edges()
	build_label.text = "build " + build
	print("Hungry Sorrow: project boots, build ", build)
