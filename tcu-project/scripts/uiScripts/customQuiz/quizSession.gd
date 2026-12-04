class_name QuizSession
extends RefCounted

# Scene paths to use in other scripts
const CUSTOM_QUIZ_FOLDER : String = "PromptWoodGame/CustomQuizzes"
const CREATOR_SCENE_PATH : String = "res://scenes/ui/customQuestion/customQuizCreator.tscn"

# Set by the quiz list, consumed by the quiz creation menu
static var pending_csv_path : String = ""

# Returns Documents/PromptWoodGame/CustomQuizzes, creating it if needed.
static func getCustomQuizPath() -> String:
	var documents : String = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	
	# Fallback if the OS can't provide a Documents folder (some platforms/sandboxes)
	if documents == "":
		documents = OS.get_user_data_dir()
	
	var path : String = documents.path_join(CUSTOM_QUIZ_FOLDER)
	
	if not DirAccess.dir_exists_absolute(path):
		var err : Error = DirAccess.make_dir_recursive_absolute(path)
		if err != OK:
			printerr("[QUIZ SESSION] Could not create custom quiz folder at: ", path, " (error ", err, ")")
	
	return path
