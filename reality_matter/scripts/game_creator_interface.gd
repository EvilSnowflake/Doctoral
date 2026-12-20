extends Control

const DIALOGUE_CREATOR_ENVIRONMENT = preload("res://scenes/dialogue_creator_environment.tscn")

var png_file_path: String = ""
var speadsheet_textbox
var tile_set_path_textbox
var num_of_stages: Node
var stage_premade_container: Node
var num_of_stages_path: String
var stage_premade_container_path: String

var num_of_stage_items: Array[Node]
var stage_item_premade_containers: Array[Node]
var num_of_stage_item: Node
var stage_item_premade_container: Node
var num_of_stage_item_path: String
var stage_item_premade_container_path: String


var num_of_stage_chars: Array[Node]
var stage_chars_premade_containers: Array[Node]
var num_of_stage_char: Node
var stage_chars_premade_container: Node
var num_of_stage_char_path: String
var stage_char_premade_container_path: String

var num_of_stage_tilesets: Array[Node]
var stage_tilesets_premade_containers: Array[Node]
var num_of_stage_tileset: Node
var stage_tilesets_premade_container: Node
var num_of_stage_tileset_path: String
var stage_tileset_premade_container_path: String

var char_dialogue_nm: String = "DIALOGUE_CREATOR"
var char_dialogue_button: Node
var char_dialogue_button_path: String
var char_sprite_nm: String = "PATH_INPUT"
var char_sprite_edit_box: Node
var char_sprite_edit_box_path: String
var num_of_stage_char_animation: Node
var stage_char_animation_premade_container: Node
var num_of_stage_char_animation_path: String
var stage_char_animation_premade_container_path: String

var num_of_stage_char_quest_check: Node
var stage_char_quest_check_premade_container: Node
var num_of_stage_char_quest_check_path: String
var stage_char_quest_check_premade_container_path: String

@onready var stages = %STAGES
@onready var player_creation_dictionary = %PLAYER_CREATION_DICTIONARY
@onready var quest_dictionary = %QUEST_DICTIONARY
@onready var items_dictionary = %ITEMS_DICTIONARY
@onready var theme_dictionary = %THEME_DICTIONARY
@onready var save_values_button = %SaveValuesButton
@onready var error_panel: Panel = $CanvasLayer/Panel/MarginContainer/ErrorPanel
@onready var error_label: Label = $CanvasLayer/Panel/MarginContainer/ErrorPanel/MarginContainer/ErrorLabel
@onready var error_animation_player: AnimationPlayer = $CanvasLayer/Panel/MarginContainer/ErrorPanel/MarginContainer/ErrorAnimationPlayer


var testDict: Dictionary = {}

var _tilesize: String = "TILESIZE"

# Called when the node enters the scene tree for the first time.
func _ready():
	#speadsheet_textbox = find_child("SpeadsheetTextbox")
	#tile_set_path_textbox = find_child("TileSetPathTextbox")
	#speadsheet_textbox.focus_entered.connect(on_file_path_edit_box_interacted)
	#tile_set_path_textbox.focus_entered.connect(on_tilepath_textbox_focus_entered)
	
	
	stage_premade_container = stages.find_child("StageTabContainer")
	num_of_stages = stages.find_child("NUM_OF_STAGES")
	num_of_stages_path = num_of_stages.get_path()
	stage_premade_container_path = stage_premade_container.get_path()
	#num_of_stages.text_changed.connect(duplicate_form_element.bind(stage_premade_container, stage_premade_container.get_child(0).duplicate()))
	
	stage_item_premade_container = stage_premade_container.find_child("ItemStageTabContainer")
	num_of_stage_item = stage_premade_container.find_child("NUM_OF_STAGE_ITEMS")
	num_of_stage_item_path = str(num_of_stage_item.get_path())
	stage_item_premade_container_path = str(stage_item_premade_container.get_path())
	stage_chars_premade_container = stage_premade_container.find_child("CharacterStageTabContainer")
	num_of_stage_char = stage_premade_container.find_child("NUM_OF_STAGE_CHARACTERS")
	num_of_stage_char_path = str(num_of_stage_char.get_path())
	stage_char_premade_container_path = str(stage_chars_premade_container.get_path())
	stage_tilesets_premade_container = stage_premade_container.find_child("TileSetStageTabContainer")
	num_of_stage_tileset = stage_premade_container.find_child("NUM_OF_STAGE_TILESETS")
	num_of_stage_tileset_path = str(num_of_stage_tileset.get_path())
	stage_tileset_premade_container_path = str(stage_tilesets_premade_container.get_path())
	
	char_dialogue_button = stage_chars_premade_container.find_child("CharacterDialogueCreatorButton")
	char_sprite_edit_box = stage_chars_premade_container.find_child("PathInput")
	num_of_stage_char_animation = stage_chars_premade_container.find_child("NUM_OF_STAGE_CHAR_ANIMATION")
	stage_char_animation_premade_container = stage_chars_premade_container.find_child("StageCharAnimationTabContainer")
	char_dialogue_button_path = str(char_dialogue_button.get_path())
	char_sprite_edit_box_path = str(char_sprite_edit_box.get_path())
	num_of_stage_char_animation_path = str(num_of_stage_char_animation.get_path())
	stage_char_animation_premade_container_path = str(stage_char_animation_premade_container.get_path())
	
	
	num_of_stage_char_quest_check_path = stage_chars_premade_container.find_child("NUM_OF_STAGE_CHAR_QUEST_CHECKS").get_path()
	stage_char_quest_check_premade_container_path = stage_chars_premade_container.find_child("StageCharQuestCheckTabContainer").get_path()
	
	var num_of_player_tweens_path: String = player_creation_dictionary.find_child("PLAYER_TWEENS").get_path()
	var player_tweens_container_path: String = player_creation_dictionary.find_child("PlayerTweensTabContainer").get_path()
	var player_sprite_path: String = player_creation_dictionary.find_child("PathInput").get_path()
	
	var num_of_quest_path: String = quest_dictionary.find_child("QUEST_NUM").get_path()
	var quest_container_path: String = quest_dictionary.find_child("QuestsTabContainer").get_path()
	var num_of_quest_step_path: String = quest_dictionary.find_child("STEPS_NUM").get_path()
	var quest_step_container_path: String = quest_dictionary.find_child("QuestStepTabContainer").get_path()
	var num_of_quest_reward_path: String = quest_dictionary.find_child("REWARD_ITEM_NUM").get_path()
	var quest_reward_container_path: String = quest_dictionary.find_child("QuestRewardTabContainer").get_path()
	
	var num_of_item_path: String = items_dictionary.find_child("ITEMS_NUM").get_path()
	var item_container_path: String = items_dictionary.find_child("ItemTabContainer").get_path()
	
	var benchmark1: String = "Stage"
	var benchmark12: String = "Character"
	var benchmark3: String = "Quest"
	
	testDict = {stage_premade_container_path : num_of_stages_path,
		benchmark1:
		{
			stage_item_premade_container_path: num_of_stage_item_path,
			stage_char_premade_container_path: num_of_stage_char_path,
				benchmark12 : {
					char_dialogue_nm : char_dialogue_button_path,
					char_sprite_nm: char_sprite_edit_box_path,
					stage_char_animation_premade_container_path : num_of_stage_char_animation_path,
					stage_char_quest_check_premade_container_path: num_of_stage_char_quest_check_path
				},
			stage_tileset_premade_container_path: num_of_stage_tileset_path
		},
		char_sprite_nm: player_sprite_path,
		player_tweens_container_path: num_of_player_tweens_path,
		quest_container_path: num_of_quest_path,
		benchmark3: {
			quest_step_container_path: num_of_quest_step_path,
			quest_reward_container_path: num_of_quest_reward_path
		},
		item_container_path: num_of_item_path
	}
	check_numbered_line_edits()
	check_add_remove_containers(theme_dictionary)
	save_values_button.pressed.connect(_take_components_to_dictionary)
	#$CanvasLayer/Panel/MarginContainer/VBoxContainer/TabContainer/Stages/STAGES/StageTabContainer/Stage1/VBox/HBox/HBoxContainer/CharacterStageTabContainer/Character1/ScrollContain/Vbox/CharacterSpritePath/EditBox.gui_input.connect(on_file_path_edit_box_interacted.bind($CanvasLayer/Panel/MarginContainer/VBoxContainer/TabContainer/Stages/STAGES/StageTabContainer/Stage1/VBox/HBox/HBoxContainer/CharacterStageTabContainer/Character1/ScrollContain/Vbox/CharacterSpritePath/EditBox))
	error_panel.modulate.a = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func on_player_selected_file(_path: String, _edit_node: LineEdit) -> void:
	var file_path = _path
	print_debug(file_path)
	if OS.has_feature("editor") and file_path.begins_with("res://gamefile/"):
		_edit_node.text = file_path.replace("res://gamefile/","")
		return
	elif file_path.begins_with(OS.get_executable_path().get_base_dir()):
		_edit_node.text = file_path.replace(OS.get_executable_path().get_base_dir(),"")
		return
	print_debug("File path not correct")
	#speadsheet_textbox.text = file_path
	#speadsheet_textbox.release_focus()
	#var _sprd_array : Array = []
	#var file = FileAccess.open(file_path, FileAccess.READ)
	#while not file.eof_reached():
		#var line = file.get_line()
		#_sprd_array.append(line.split(","))
	#file.close()
	#print_debug(_sprd_array)

func on_player_selected_png_file(_path: String) -> void:
	png_file_path = _path
	print_debug(png_file_path)
	if !png_file_path.ends_with(".png"):
		print_debug("FILE NOT PNG")
	tile_set_path_textbox.release_focus()
	tile_set_path_textbox.text = png_file_path

func on_file_path_edit_box_interacted(_event: InputEvent ,_edit_node: Node) -> void:
	if !_event.is_action("LeftClick") : return
	var fil_Dil: FileDialog = FileDialog.new()
	#grab_focus()
	fil_Dil.set_file_mode(FileDialog.FILE_MODE_OPEN_FILE)
	#fil_Dil.set_access(FileDialog.ACCESS_FILESYSTEM)
	fil_Dil.file_selected.connect(on_player_selected_file.bind(_edit_node))
	if OS.has_feature("editor"):
		fil_Dil.set_current_dir("res://gamefile/")
	else:
		fil_Dil.set_current_dir(OS.get_executable_path().get_base_dir())
	#fil_Dil.set_flag(Window.FLAG_POPUP, true)
	#fil_Dil.close_requested.connect(_on_closed_pressed.bind(_edit_node))
	#fil_Dil.use_native_dialog = true
	fil_Dil.add_filter("*.jpeg")
	fil_Dil.add_filter("*.png")
	add_child(fil_Dil)
	fil_Dil.show()

func on_tilepath_textbox_focus_entered() -> void:
	var fil_Dil2: FileDialog = FileDialog.new()
	fil_Dil2.set_file_mode(FileDialog.FILE_MODE_OPEN_FILE)
	fil_Dil2.set_access(FileDialog.ACCESS_FILESYSTEM)
	fil_Dil2.file_selected.connect(on_player_selected_png_file)
	fil_Dil2.use_native_dialog = true
	fil_Dil2.add_filter("*.png")
	add_child(fil_Dil2)
	fil_Dil2.show()

func duplicate_form_element(_num: String, _cont, _ch) -> void:
	var numbe: int = _num.to_int()
	if numbe <=0 :
		numbe = 1
	if numbe < _cont.get_child_count():
		for i in range(_cont.get_child_count()-1,numbe-1, -1):
			_cont.get_child(i).queue_free()
			#print_debug(_cont.get_child(-1).name)
		return
	while _cont.get_child_count() < numbe:
		var element: MarginContainer = _ch.duplicate()
		_cont.add_child(element)
		element.name = _cont.get_child(0).name
		#print_debug(_cont.get_child(-1).name)
	check_numbered_line_edits()
	#print_debug(_num)
	#print_debug(_ch)
	
func check_numbered_line_edits() -> void:
	#print_debug("CAlled")
	var currval
	var sum_of_benches: Array[String] = []
	var sum_of_counter_benches: Array = []
	var sum_of_keys: Array = []
	var currkey
	var currdictionary: Dictionary = {}
	sum_of_keys.append(testDict.keys())
	#print_debug("Current all keys: " + str(sum_of_keys))
	var counter : int = 10000
	while !sum_of_keys.is_empty():
		counter -= 1
		if counter == 0:
			break
		if sum_of_keys[-1] == []:
			#print_debug("No keys found on last sum of keys, skipping")
			sum_of_keys.pop_back()
			if sum_of_keys == []:
				break
			#sum_of_benches.pop_back()
			sum_of_counter_benches[-1] -= 1
			#print_debug("Current sum of counters for benches :" + str(sum_of_counter_benches))
			#print_debug("Current all keys: " + str(sum_of_keys))
			if sum_of_counter_benches[-1] == 0:
				sum_of_counter_benches.pop_back()
				#sum_of_keys.pop_back()
			continue
		currkey = sum_of_keys[-1].front()
		#print_debug("Current all keys: " + str(sum_of_keys))
		#print_debug("Current key: " + str(currkey))
			
		if sum_of_benches.is_empty():
			#print_debug("No benches found, getting the first one")
			currval = testDict[currkey]
			currdictionary = testDict
		else:
			#print_debug("Found benches, searching them")
			#print_debug("Current sum of benches :" + str(sum_of_benches))
			currdictionary = testDict[sum_of_benches[0]]
			for be in range(1,sum_of_benches.size()):
				currdictionary = currdictionary[sum_of_benches[be]]
			if currkey == sum_of_benches[-1]:
				sum_of_keys[-1].pop_front()
				sum_of_benches.pop_back()
				continue
			currval = currdictionary[currkey]
		#print_debug("Current value: " + str(currval))
		#print_debug(currdictionary)
		if typeof(currval) == TYPE_STRING and typeof(currkey) == TYPE_STRING:
			#print_debug("Current val is a string so applying!!")
			var new_num_path: String = currval
			var new_cont_path: String = currkey
			if new_cont_path.contains("/"):
				for b in range(sum_of_benches.size()):
					#print_debug(sum_of_benches[b]+"1" + "     " + sum_of_benches[b]+str(sum_of_counter_benches[b]))
					if sum_of_counter_benches[b] == 1:
						continue
					new_num_path = new_num_path.replace(sum_of_benches[b]+"1",sum_of_benches[b]+str(sum_of_counter_benches[b]))
					new_cont_path = new_cont_path.replace(sum_of_benches[b]+"1",sum_of_benches[b]+str(sum_of_counter_benches[b]))
				
				#print_debug(has_node(new_num_path))
				#print_debug(has_node(new_cont_path))
				var new_num_node = get_node(new_num_path)
				var new_cont_node = get_node(new_cont_path)
				if new_num_node == null or new_cont_node == null:
					print_debug("A num or cont node does not exist")
					break
				
				if !new_num_node.text_changed.is_connected(duplicate_form_element):
						#print_debug("Not connected")
						new_num_node.text_changed.connect(duplicate_form_element.bind(new_cont_node,new_cont_node.get_child(0).duplicate()))
				
				if sum_of_counter_benches.size() <= sum_of_benches.size() or sum_of_benches.size() == 0:
					var numb_num_node: int = int(new_num_node.text)
					if numb_num_node <= 0:
						numb_num_node = 0
					sum_of_counter_benches.append(numb_num_node)
				
				#print_debug("Current sum of counters for benches :" + str(sum_of_counter_benches))
				#print_debug("CURRENT NEW NUM WILL BE CONNECTED TO NEW CONT AT THE LAST NUMBER ON THE BENCHES")
				
			else:
				#print_debug(new_num_path)
				print_debug(new_cont_path)
				for b in range(sum_of_benches.size()):
					#print_debug(sum_of_benches[b]+"1" + "     " + sum_of_benches[b]+str(sum_of_counter_benches[b]))
					if sum_of_counter_benches[b] == 1:
						continue
					new_num_path = new_num_path.replace(sum_of_benches[b]+"1",sum_of_benches[b]+str(sum_of_counter_benches[b]))
					#new_cont_path = new_cont_path.replace(sum_of_benches[b]+"1",sum_of_benches[b]+str(sum_of_counter_benches[b]))
				var new_item_node: Node = get_node(new_num_path)
				if new_item_node == null: print_debug("Item node does not exist!"); break
				
				if new_cont_path == char_dialogue_nm:
					if !new_item_node.pressed.is_connected(_open_dialogue_creator):
						new_item_node.pressed.connect(_open_dialogue_creator.bind({new_cont_path:new_num_path}, sum_of_counter_benches[-1]))
				elif new_cont_path == char_sprite_nm:
					if !new_item_node.gui_input.is_connected(on_file_path_edit_box_interacted):
						new_item_node.gui_input.connect(on_file_path_edit_box_interacted.bind(new_item_node))
				
				sum_of_counter_benches.append(1)
				
			if sum_of_keys[-1].size() > 1:
					if typeof(currdictionary[sum_of_keys[-1][1]]) != TYPE_STRING:
						sum_of_counter_benches[-1] += 1
						sum_of_keys[-1].pop_front()
			
		elif typeof(currval) == TYPE_DICTIONARY:
			#print_debug("Current val is a dictionary so delving!!")
			if sum_of_counter_benches[-1] == 0:
				sum_of_keys[-1].pop_front()
			sum_of_benches.append(currkey)
			for cb in range(sum_of_counter_benches[-1]):
				sum_of_keys.append(currval.keys())
			continue
		
		sum_of_counter_benches[-1] -= 1
		if sum_of_counter_benches[-1] <= 0:
			#break
			sum_of_keys[-1].pop_front()
			if sum_of_benches.size() == sum_of_counter_benches.size():
				sum_of_benches.pop_back()
			sum_of_counter_benches.pop_back()

func check_add_remove_containers(_theme_container_node: Node) -> void:
	_check_style_boxes(_theme_container_node)
	
	var add_remove_containers: Array[Node] = _theme_container_node.find_children("AddRemoveContainer")
	for ar in add_remove_containers:
		#print_debug(ar.get_path())
		var add_button: Button = ar.get_child(0)
		var remove_button: Button = ar.get_child(1)
		var container: TabContainer = ar.get_parent().find_child("DuplicationContainer")
		add_button.pressed.connect(modify_theme_form_elements.bind(true, container, container.get_child(0).duplicate(),add_button,remove_button))
		remove_button.pressed.connect(modify_theme_form_elements.bind(false, container, container.get_child(0).duplicate(),add_button,remove_button))
		remove_button.hide()
		container.get_child(0).queue_free()

func _check_style_boxes(_sub_type_node: Node) -> void:
	#print_debug("Cheked")
	var vbox_parts: Array[Node] = _sub_type_node.find_children("VboxPart","VBoxContainer",true,false)
	#print_debug(vbox_parts)
	for vpart: Node in vbox_parts:
		#print_debug(vpart.get_children())
		var stylevboxnum: int = 0
		var styleoptnum: int = 0
		var styleflatnum: int = 0
		var styletextnum: int = 0
		if vpart.get_child_count() == 3: styleoptnum = 1; styleflatnum = 1; styletextnum = 2
		elif vpart.get_child_count() >= 4: stylevboxnum = 1; styleoptnum = 1; styleflatnum = 2; styletextnum = 3
		var style_option: OptionButton = vpart.get_child(stylevboxnum).get_child(styleoptnum)
		var flat_part: Node = vpart.get_child(styleflatnum)
		var texture_part: Node = vpart.get_child(styletextnum)
		var theme_texture_paths: Node = texture_part.find_child("THEME_TEXTURE_PATH",true,false)
		if !theme_texture_paths.gui_input.is_connected(on_file_path_edit_box_interacted):
			theme_texture_paths.gui_input.connect(on_file_path_edit_box_interacted.bind(theme_texture_paths))
		if style_option.item_selected.is_connected(show_or_hide_parts): continue
		style_option.item_selected.connect(show_or_hide_parts.bind(flat_part,texture_part))

func modify_theme_form_elements(_add: bool, _cont: Node, _ch: Node, _add_child: Node, _remove_child: Node):
	if _add:
		var element = _ch.duplicate()
		_cont.add_child(element)
		element.name = _ch.name
		if _cont.get_child_count() > 0:
			_remove_child.show()
		_check_style_boxes(_cont)
	if !_add:
		if _cont.get_child_count() > 0:
			_cont.get_child(-1).queue_free()
		if _cont.get_child_count() == 1:
			_remove_child.hide()

func show_or_hide_parts(_ind: int, _child_one_vbox: Node, _child_two_vbox: Node) -> void:
	if _ind == 0:
		_child_one_vbox.show()
		_child_two_vbox.hide()
	elif _ind == 1:
		_child_one_vbox.hide()
		_child_two_vbox.show()

func _open_dialogue_creator(_dialogue_data: Dictionary, _char_num: int) -> void:
	#print_debug("pressed dialogue creator button")
	print_debug(_dialogue_data)
	print_debug(_char_num)
	var dal_cre: Node = DIALOGUE_CREATOR_ENVIRONMENT.instantiate()
	get_child(0).hide()
	add_child(dal_cre)
	dal_cre.get_dictionary_input({})
	var rtrn : Dictionary = await dal_cre.finish_dialogue_creation
	print_debug(rtrn)
	get_child(0).show()
	dal_cre.queue_free()

func _show_error_message(_text: String) -> void:
	error_label.text = _text
	error_animation_player.play("ShowMessage")

func _take_components_to_dictionary() -> void:
	var try_tl = find_child(_tilesize)
	var tlsize: Array[int] = []
	if try_tl != null: 
		var tl1: int = int(try_tl.get_child(1).text)
		var tl2: int = int(try_tl.get_child(3).text)
		tlsize.append(tl1)
		tlsize.append(tl2)
	if tlsize != [] : print_debug(tlsize); _show_error_message(str(tlsize))
	
