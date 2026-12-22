extends CanvasLayer


@onready var pause_screen: Control = $pause_screen
@onready var tooltip: Label = $tooltip

@onready var dialogue_container: Control = $dialogue_container
@onready var dialogue: Label = $dialogue_container/dialogue_panel/dialogue

@onready var inspection_ui: Control = $inspection
@onready var object_pivot: Node3D = $inspection/SubViewportContainer/SubViewport/Node3D/ObjectPivot

@onready var crosshair: ColorRect = $crosshair

var is_typing: bool = false
var skip_typing: bool = false

var current_dialogue: Array = [""]
var current_dialog_index: int = 0
var type_speed: float = 0.02

var tooltip_hidden: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	clear_dialogue()

func _process(_delta: float) -> void:
	if not GameManager.game_running: return
	
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			pause_screen.close()
			Util.mouse_captured()
			get_tree().paused = false
		else:
			get_tree().paused = true
			pause_screen.open()
			Util.mouse_visible()
	
func show_tooltip(interactable: InteractableComponent) -> void:
	if tooltip_hidden: return
	tooltip.text = interactable.tooltip_text
	tooltip.show()
 
func hide_tooltip() -> void:
	tooltip.hide()

# dialogue

func type_letter(letter: String) -> void:
	dialogue.text += letter

func type_dialogue(dialog: Array) -> void:
	if is_typing: return
	clear_dialogue()
	
	current_dialogue = dialog
	show_dialogue()
	
	type_line(current_dialogue[current_dialog_index])
 
func type_line(line: String) -> void:
	if current_dialogue.size() <= current_dialog_index: 
		EventManager.dialogue_finished.emit()
		return 
	
	dialogue.text = ""
	
	is_typing = true
	skip_typing = false
	
	for i in range(current_dialogue[current_dialog_index].length()):
		if skip_typing:
			break
		
		dialogue.text += line[i]
		await get_tree().create_timer(type_speed, false).timeout
	
	is_typing = false
	skip_typing = false
	
	EventManager.dialogue_finished.emit()

func clear_dialogue() -> void:
	dialogue.text = ""
	current_dialogue = []
	current_dialog_index = 0
	
	is_typing = false
	skip_typing = false

func hide_dialogue() -> void:
	dialogue_container.hide()
	Util.mouse_captured()
	
	clear_dialogue()
	EventManager.close_dialogue.emit()

func show_dialogue() -> void:
	dialogue_container.show()
	Util.mouse_visible()
	EventManager.open_dialogue.emit()

func _dialogue_finished() -> void:
	pass

func dialogue_panel_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if is_typing:
			skip_typing = true
			dialogue.text = current_dialogue[current_dialog_index]
		else:
			if current_dialog_index < current_dialogue.size() - 1:
				current_dialog_index += 1
				type_line(current_dialogue[current_dialog_index])
			else:
				hide_dialogue()

func hide_crosshair() -> void:
	crosshair.hide()

func show_crosshair() -> void:
	crosshair.show()
