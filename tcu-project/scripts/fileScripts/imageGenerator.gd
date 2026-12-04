class_name ImageGenerator
extends Node

const CERTIFICATE_FOLDER := "PromptWoodCertificates"

@export var image_size : Vector2i = Vector2i(800, 600)
@export var file_name_suffix : String = "_pw_cerficate.png"
@export var pred_score_text : String = "Your score was "

@export var viewport : SubViewport = null
@export var title_label : RichTextLabel = null
@export var score_label : RichTextLabel = null
@export var passed_label : RichTextLabel = null

#region PREDETERMINED TEXT
var predetermined_title_text : String = "CONGRATULATIONS!\n"
var passed_text : String = "For passing the quiz!\n"
var failed_text : String = "For trying and not giving up!\n"
#endregion

func getExportDir() -> String:
	var pictures : String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	return pictures.path_join(CERTIFICATE_FOLDER)

func parseUserName(original_name : String = QuizManager.user_name) -> String:
	var parsed_name : String = original_name.strip_edges().to_lower()

	# Remove characters not allowed in filenames
	parsed_name = parsed_name.validate_filename()

	# Collapse any run of whitespace into a single underscore
	var regex := RegEx.new()
	regex.compile("\\s+")
	parsed_name = regex.sub(parsed_name, "_", true)

	# Fall back if nothing usable is left
	if parsed_name.is_empty():
		parsed_name = "student"

	return parsed_name

func setPassedLabelText(passed : bool = false):
	if passed:
		passed_label.text = passed_text
	else:
		passed_label.text = failed_text

func createImage(title_text : String = predetermined_title_text, score_text : String = "No score provided!", \
		size : Vector2i = image_size) -> bool:
	# Hide viewport so that it doesnt show up when creating the certificate
	
	viewport.get_parent().visible = false
	# Apply size and text to the nodes you set up in the editor
	viewport.size = size
	viewport.transparent_bg = true
	
	# Set label text
	title_label.text = title_text + QuizManager.getUserName().to_upper() + "!"
	score_label.text = pred_score_text + score_text + "!\n"
	setPassedLabelText(QuizManager.determinePass())

	# Render once and wait for it to finish
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw

	# Make sure the target folder exists
	var export_dir : String = getExportDir()
	var dir_err : Error = DirAccess.make_dir_recursive_absolute(export_dir)
	if dir_err != OK:
		push_error("[IMAGE CREATION] Error: Could not create folder %s (error %d)" % [export_dir, dir_err])
		return false

	# Save
	var export_path : String = export_dir.path_join(parseUserName() + file_name_suffix)
	var img : Image = viewport.get_texture().get_image()
	var err : Error = img.save_png(export_path)

	if err != OK:
		push_error("[IMAGE CREATION] Error: Failed to save image! (error %d)" % err)
		return false

	print("[IMAGE CREATION] Image saved successfully to: %s" % export_path)
	return true
