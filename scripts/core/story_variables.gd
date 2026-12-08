extends RefCounted

const REQUIRED_STORY_FLAGS := {
	"accepted_chasm_jade_request": false,
	"arrived_at_harbor": false,
	"asked_levant_directions": false,
	"chasm_jade_collected": false,
	"chasm_jade_polished": false,
	"chasm_mitro_defeated": false,
	"chasm_mitro_intro_seen": false,
	"explored_festival": false,
	"festival_intro_seen": false,
	"gilang_revealed": false,
	"heard_chasm_warning": false,
	"jade_moon_completed": false,
	"jade_moon_ending": 0,
	"met_nusantara_merchant": false,
	"met_zephyr_at_library": false,
	"rested_at_harbor_inn": false,
	"visited_competition": false,
	"visited_yixiao_at_library": false,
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
	# The older Yixiao timeline recorded the visit after giving the same request.
	if Dialogic.VAR.get_variable("Story.visited_yixiao_at_library", false) and not Dialogic.VAR.get_variable("Story.accepted_chasm_jade_request", false):
		Dialogic.VAR.set_variable("Story.accepted_chasm_jade_request", true)
