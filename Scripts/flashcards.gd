extends Control

const COLUMNS = 3
var db: SQLite
var grid_container: GridContainer
var current_deck = 1

# Dialog nodes
var add_dialog: Window
var question_edit: TextEdit
var answer_edit: TextEdit

func _ready():
	# Create main layout
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	
	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	
	# Add "New Card" button at the top
	var add_button = Button.new()
	add_button.text = "Add New Card"
	add_button.custom_minimum_size.x = 120
	add_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_button.pressed.connect(_on_add_button_pressed)
	vbox.add_child(add_button)
	
	# Add some spacing
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 20
	vbox.add_child(spacer)
	
	# Create grid
	grid_container = GridContainer.new()
	grid_container.columns = COLUMNS
	grid_container.add_theme_constant_override("h_separation", 10)
	grid_container.add_theme_constant_override("v_separation", 10)
	vbox.add_child(grid_container)
	
	# Create add dialog
	setup_add_dialog()
	
	# Load and display flashcards
	var flashcards = Globals.get_flashcards()
	create_flashcard_grid(flashcards)

func setup_add_dialog():
	add_dialog = Window.new()
	add_dialog.title = "Add New Flashcard"
	add_dialog.size = Vector2(400, 300)
	add_dialog.visible = false
	add_dialog.unresizable = true
	add_dialog.close_requested.connect(_on_dialog_closed)
	add_child(add_dialog)
	
	var dialog_margin = MarginContainer.new()
	dialog_margin.add_theme_constant_override("margin_left", 10)
	dialog_margin.add_theme_constant_override("margin_right", 10)
	dialog_margin.add_theme_constant_override("margin_top", 10)
	dialog_margin.add_theme_constant_override("margin_bottom", 10)
	add_dialog.add_child(dialog_margin)
	
	var dialog_vbox = VBoxContainer.new()
	dialog_margin.add_child(dialog_vbox)
	
	# Question section
	var question_label = Label.new()
	question_label.text = "Question:"
	dialog_vbox.add_child(question_label)
	
	question_edit = TextEdit.new()
	question_edit.custom_minimum_size = Vector2(0, 80)
	dialog_vbox.add_child(question_edit)
	
	# Add some spacing
	var dialog_spacer = Control.new()
	dialog_spacer.custom_minimum_size.y = 10
	dialog_vbox.add_child(dialog_spacer)
	
	# Answer section
	var answer_label = Label.new()
	answer_label.text = "Answer:"
	dialog_vbox.add_child(answer_label)
	
	answer_edit = TextEdit.new()
	answer_edit.custom_minimum_size = Vector2(0, 80)
	dialog_vbox.add_child(answer_edit)
	
	# Buttons
	var button_container = HBoxContainer.new()
	button_container.size_flags_vertical = Control.SIZE_SHRINK_END
	button_container.alignment = BoxContainer.ALIGNMENT_CENTER
	dialog_vbox.add_child(button_container)
	
	var save_button = Button.new()
	save_button.text = "Save"
	save_button.custom_minimum_size.x = 80
	save_button.pressed.connect(_on_save_pressed)
	button_container.add_child(save_button)
	
	var cancel_button = Button.new()
	cancel_button.text = "Cancel"
	cancel_button.custom_minimum_size.x = 80
	cancel_button.pressed.connect(_on_dialog_closed)
	button_container.add_child(cancel_button)

func _on_add_button_pressed():
	question_edit.text = ""
	answer_edit.text = ""
	add_dialog.popup_centered()

func _on_dialog_closed():
	add_dialog.hide()

func _on_save_pressed():
	var question = question_edit.text.strip_edges()
	var answer = answer_edit.text.strip_edges()
	
	if question.is_empty() or answer.is_empty():
		return
	
	# Save to database
	var query = "INSERT INTO flashcards (question, answer, deck) VALUES (?, ?, ?)"
	var params = [question, answer, current_deck]
	Globals.db.query_with_bindings(query, params)
	
	# Refresh grid
	var flashcards = Globals.get_flashcards()
	create_flashcard_grid(flashcards)
	
	# Close dialog
	add_dialog.hide()

func create_flashcard_grid(flashcards: Dictionary):
	# Clear existing cards
	for child in grid_container.get_children():
		child.queue_free()
	
	# Create new cards
	for index in flashcards:
		var card_data = flashcards[index]
		var card = create_card(card_data)
		grid_container.add_child(card)

func create_card(card_data: Dictionary) -> PanelContainer:
	var card = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.2)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	card.add_theme_stylebox_override("panel", style)
	
	# Make card expand horizontally
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# Create vertical container for card content
	var vbox = VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(200, 150)  # Set minimum size
	card.add_child(vbox)
	
	# Add question text
	var question = Label.new()
	question.text = card_data.question
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.custom_minimum_size = Vector2(0, 75)
	vbox.add_child(question)
	
	# Add separator
	var separator = HSeparator.new()
	vbox.add_child(separator)
	
	# Add answer text (hidden by default)
	var answer = Label.new()
	answer.text = card_data.answer
	answer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	answer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	answer.custom_minimum_size = Vector2(0, 75)
	answer.visible = false
	vbox.add_child(answer)
	
	# Make card clickable
	card.gui_input.connect(_on_card_clicked.bind(answer))
	
	return card

func _on_card_clicked(event: InputEvent, answer_label: Label):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			answer_label.visible = !answer_label.visible
