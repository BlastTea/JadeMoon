extends RefCounted

const REQUIRED_STORY_FLAGS := {
	"arrived_at_harbor": false,
	"rested_at_harbor_inn": false,
}


static func ensure_defaults() -> void:
	# The Dialogic editor or an older save may not contain recently added flags.
	# Add missing definitions and runtime values without resetting existing progress.
	var defaults: Dictionary = ProjectSettings.get_setting("dialogic/variables", {}).duplicate(true)
	var story: Dictionary = defaults.get("Story", {})
	story.merge(REQUIRED_STORY_FLAGS, false)
	defaults["Story"] = story
	ProjectSettings.set_setting("dialogic/variables", defaults)
	Dialogic.VAR.var_storage = Dialogic.VAR.merge_folder(Dialogic.VAR.var_storage, defaults.duplicate(true))
