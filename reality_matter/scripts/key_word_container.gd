extends Panel

#This script is used in the Keywords that belong to Dialogue Trees. Each Dialogue can add those
# keywords or remove them accordingly. The keywords have specific variables that the dialogue
# creator can utilise, like the parent and child keyword, the current line and dialogue or whether
# or not the child continues the conversation with options. The first keyword for each dialogue
# is always the START keyword which will always contain a word and is able to have options or
# continue without them. Other keywords can contain word or keys, words can continue the dialogue
# while keys always end it. A word can have any amount of options from 0 and up. The keys inform
# the npc of what action it should do depending on the branch the user has reached in the dialogue.
# The following keys are currently used: End Conversation ( where the dialogue just ends ), Give
# Item ( where the npc offers the item currently held to the user ), Take Item ( where the npc
# attempts to take an item with a specific ID from the user's inventory, if it can't the dialogue
# does not move on ), Not Take Item ( where the dialogue just does not move on ), Can Battle ( where
# the npc becomes able to battle the user ) and Battle ( which begins fighting between the user and
# the character ). Depending on whether or not the keyword is a key or a word, certain components
# appear or disappear and at the same time the key which is currently selected also influenses
# which inputs are visible to the user. The user can choose to add options to a word with the add
# option button or remove them after adding them by pressing the remove button. Each time an
# option is added, a new keyword appears under the current one and they are connected by a line.
# Each keyword also has a specific color that it shares with its line.

## This signal is emitted whenever the user adds an option to the keyword using the add option
## button. It should inform the dialogue that a new keyword should be created that will be connected
## to this keyword. It passes on the dialogue and line this keyword is in, the text it has, its
## color, itself as a parent node, and the number of the option made.
signal option_added(_dial: int, _text: String, _cl: Array ,_lin: int, _par: Node, _opt_num: int)
## This signals is emitted when the user manages to remove an option from the keyword. It gives the
## number of the option removed along with the dialogue and line it is currently in.
signal option_removed(num: int, dial: int, line: int)
## This signal is emitted whenever any detail is changed inside the keyword. It could be the number
## of options or whether or no it has a key or a word. It passes on the keyword's dialogue and line.
signal keyword_modified(_dialogue:int, _line: int)
## This signal is emitted whenever the keyword's color is changed. It should be used by the line2D
## connecting this to it's parent and it passes the color array.
signal opt_num_modified(_ar: Array)

## This constant informs the script of what the text of the starting keyword should be.
const START: String = "STARTING_CONVERSATION"
## This constant holds the location of the option container scene. Every time an option is created
## we instantiate this scene and deposit the instance to the option vbox.
const OPTION_CONTAINER = preload("res://scenes/option_container.tscn")

## This variable holds a reference to the keyword that holds this instance as a child option, when
## changed by another script, it will emit the modified signal. When a keyword is created it needs
## this variable set when the creation is called by another keyword.
var parent_keyword: Node:
	set(v):
		parent_keyword = v; keyword_modified.emit(current_dialogue, current_line)
	get():
		return parent_keyword
## This variable holds all keywords that this instance has as options.
var child_keywords: Array[Node]
## This variable holds the current line number that this keyword resides in.
var current_line: int = 1:
	set(v):
		current_line = v
	get():
		return current_line
## This variable holds the current dialogue number in which it is being held.
var current_dialogue: int = 1:
	set(v):
		current_dialogue = v
	get():
		return current_dialogue
## This variable is filled with the option number it posseses. If it gets modified by another script
## and its title has text on it, the modify keyword title will be emitted.
var option_number: int = 0:
	set(v):
		option_number = v
		if keyword_label != null: modify_keyword_title(keyword_label.text)
	get():
		return option_number
## This variable contains the color number array of this keyword. The array has 3 elements that
## inform the red, blue and green values of the title label. If changed, it invokes the option
## number modified signal.
var col_number: Array:
	set(v):
		col_number = v; opt_num_modified.emit(col_number)
	get():
		return col_number
## This variable contains the text edits for each option instance. They are sorted based on the
## option number and when a new option is added, we also hold it's text edit here.
var word_options: Array:
	get():
		return word_options
## This variable signifies whether the keyword contains a word without options. A word without
## options is intended to continue the conversation but without giving the user a choice. It can
## be used when we have a big sentece that we my want to split into two keywords. It needs to be a
## variable because if it is true we cannot allow the addition of any options to it.
var keyword_without_opts: bool = false:
	get():
		return keyword_without_opts

## This variable points to the title of the keyword on the hierarchy of the scene
@onready var keyword_label = $MarginContainer/VBoxContainer/KeywordLabel
## This variable points to the dropdown box key or word of the keyword on the hierarchy of the scene
@onready var key_word = $MarginContainer/VBoxContainer/KeyWord
## This variable points to the key or word container of the keyword on the hierarchy of the scene
@onready var key_or_word = $MarginContainer/VBoxContainer/KeyOrWord
## This variable points to the add option button of the keyword on the hierarchy of the scene
@onready var add_option = $MarginContainer/VBoxContainer/AddOption
## This variable points to the options container of the keyword on the hierarchy of the scene
@onready var options_v_box = $MarginContainer/VBoxContainer/OptionsVBox
## This variable points to the key type dropdown of the keyword on the hierarchy of the scene
@onready var key_dropdown = $MarginContainer/VBoxContainer/KeyOrWord/KeyVboxContainer/KeyHboxContainer/KeyDropdown
## This variable points to the word text edit of the keyword on the hierarchy of the scene
@onready var word_text_edit = $MarginContainer/VBoxContainer/KeyOrWord/WordTextEdit
## This variable points to the extra info container of the keyword on the hierarchy of the scene
@onready var extra_info_h_box = $MarginContainer/VBoxContainer/KeyOrWord/KeyVboxContainer/KeyHboxContainer/ExtraInfoHBox
## This variable points to the quest info line edit of the keyword on the hierarchy of the scene
@onready var quest_info = $MarginContainer/VBoxContainer/KeyOrWord/KeyVboxContainer/QuestInfo
## This variable points to the continue conversation button of the keyword on the hierarchy of
## the scene
@onready var continue_conv = $MarginContainer/VBoxContainer/ContinueConv
## This variable points to the return options button of the keyword on the hierarchy of the scene
@onready var return_opts = $MarginContainer/VBoxContainer/ReturnOpts

## This variable should be filled with a reference to the vbox container on the hierarchy. Because
## all keywords are panels that contain margin containers that themselfes hold a container with
## all the components that need to be filled when the user creates a keyword, at the start we search
## for the child of the first child on the scene which will always be the vbox container.
var _vbx_cont: VBoxContainer

# Called when the node enters the scene tree for the first time.
func _ready():
	#During the creation of the keyword I connect some buttons and dropdown menus to various
	# functions and also recolor and resize the contents.
	add_option.pressed.connect(add_option_to_keyword)
	continue_conv.pressed.connect(continue_conversation_without_opts.bind(true))
	return_opts.pressed.connect(continue_conversation_without_opts.bind(false))
	key_word.item_selected.connect(key_word_is_key_or_word)
	key_dropdown.item_selected.connect(_on_key_dropdown_index_selected)
	if col_number != null: _apply_style_color(col_number)
	opt_num_modified.connect(_apply_style_color)
	_vbx_cont = get_child(0).get_child(0)
	_vbx_cont.resized.connect(_apply_resize)
	_apply_resize()

## This function is used to resize the panel component to the container. It is connected to the
## resized signal of the container so that it is called automatically. The size will always be
## 8 points larger than the container because there is a margin container holding the vbox container
func _apply_resize() -> void:
	custom_minimum_size.x = _vbx_cont.size.x + 8
	custom_minimum_size.y = _vbx_cont.size.y + 8

## This function should be used by other scripts in order to add a newly created keyword to the
## child keywords array if they are connected.
func add_child_keyword(_ch: Node) -> void:
	child_keywords.append(_ch)

## This function is used by other scripts to change the title of this keyword. When the keyword
## is a child option of another keyword and the user rewrites the word inside the option we need
## to be able to also change the text of the title for them to match. The text needs to not be
## empty and when changing to it I also add a number at the end marking the line it is currently in.
## If the text is the Starting Conversation we do not add that number and also we convert the
## keyword to a only be able to hold words and not keys.
func modify_keyword_title(_text: String) -> void:
	if _text != "" and _text != START: _text = _text + "#" + str(current_line-1)
	keyword_label.text = _text 
	
	if _text == START:
		key_word_is_key_or_word(1)
		key_word.hide()

## This function can be used by another script to check the base keyword sentence. It returns a
## string value.
func get_keyword_title() -> String:
	return keyword_label.text

## This function is used to inform the keyword whether it should contain a key or a sentence in it.
## It requires an input of a number because it is connected to an option button, and the values are
## -1: nothing, 1: sentence, 2: key, anything else: NONE. If it is a sentence I show the add option
## button, the continue conversation button and the word text edit components. If it is a key, we
## only show the key type dropdown menu. Otherwise we hide everything except the key or word
## dropdown menu.
func key_word_is_key_or_word(_ind: int) -> void:
	if _ind == 1 :
		add_option.show()
		continue_conv.show()
		key_or_word.get_child(0).show()
		key_or_word.get_child(1).hide()
		key_word.show()
	elif _ind == 2 : 
		add_option.hide()
		continue_conv.hide()
		key_or_word.get_child(0).hide()
		key_or_word.get_child(1).show()
		key_word.show()
	elif _ind == -1 : 
		return
	else :
		add_option.hide()
		continue_conv.hide()
		key_or_word.get_child(0).hide()
		key_or_word.get_child(1).hide()

## This function is used to append an option to the keyword. It cretes a new option container, adds
## it to the options vbox, changes the option title to match the number of options and then returns
## the text input of the option text component to the caller.
func add_option_to_keyword() -> Node:
	if continue_conv.visible == true:
		continue_conv.hide()
	var new_option: Node = OPTION_CONTAINER.instantiate()
	options_v_box.add_child(new_option)
	new_option.get_child(0).text = new_option.get_child(0).text.replace("1",str(options_v_box.get_child_count()))
	new_option.get_child(2).pressed.connect(remove_child_option.bind(options_v_box.get_child_count()-1))
	option_added.emit(current_dialogue,"", col_number ,current_line+1,self,options_v_box.get_child_count())
	var option_wrd: TextEdit = new_option.get_node("OptionWord")
	option_wrd.text_changed.connect(on_option_word_text_changed.bind(options_v_box.get_child_count()))
	word_options.append(option_wrd)
	return option_wrd
	#keyword_modified.emit(current_dialogue, current_line)

## This function is used to mark the keyword as a word without options. It requires a bool as input
## and depending on that it hides the add options button, along with the button that called the
## function, the options container and also creates a single keyword child while also showing
## the button that reverses the decision or it shows all the other buttons and container while
## attempting to remove any children the keyword has. It also connects the word text edit to the
## first child option if the input is true, otherwise it disconnects it. If the attempt to remove
## the child is not succesful, that means that it probably has other children and the function
## stops.
func continue_conversation_without_opts(_is_it: bool) -> void:
	if _is_it:
		add_option.hide()
		continue_conv.hide()
		options_v_box.hide()
		option_added.emit(current_dialogue,word_text_edit.text, col_number ,current_line+1,self)
		word_text_edit.text_changed.connect(on_option_word_text_changed.bind(0))
		return_opts.show()
	else :
		if !remove_child_option(0): return
		add_option.show()
		continue_conv.show()
		options_v_box.show()
		word_text_edit.disconnect("text_changed",on_option_word_text_changed)
		return_opts.hide()
	keyword_without_opts = _is_it

## This function attempts to delete a child from a parent keyword. It requires a number for which
## child to remove as input and starts by checking if that child has children keywords of its own.
## If that is true the function stops and it returns false. Otherwise we begin a loop that
## reorganises all the children of the keyword except for the child that will be deleted. The
## loop attempts to change the title of the option, the color and the line2d of each child after
## the child that will be deleted to align the components correctly. After fixing them it removes
## the keyword and if there are no more children it shows the continue conversation without options.
## At the end, if it reaches that point, the function returns true so that the caller knows the
## child was removed.
func remove_child_option(_ch_num: int) -> bool:
	var has_ch: bool = child_keywords[_ch_num].child_keywords.size() > 0
	if has_ch:
		print_debug("OPTIONS HAS CHILDREN, YOU CANT DELETE IT!")
		return false
	var counter: int = 0
	var counter_name: int = 0
	var options_ch: Array = options_v_box.get_children()
	var temp_color: Array = []
	var color_to_be: Array = []
	for i in range(child_keywords.size()):
		counter += 1
		if counter == _ch_num+1:
			if counter < child_keywords.size(): temp_color = child_keywords[i].col_number
			continue
		counter_name += 1
		if temp_color != []:
			color_to_be = temp_color
			temp_color = child_keywords[i].col_number
			child_keywords[i].col_number = color_to_be
		var opt_child_lb: Label = options_ch[i].get_child(0)
		var opt_child_rb: Button = options_ch[i].get_child(2)
		var option_wrd: TextEdit = options_ch[i].get_child(1)
		opt_child_lb.text = "Option " + str(counter_name)
		opt_child_rb.disconnect("pressed",remove_child_option)
		opt_child_rb.pressed.connect(remove_child_option.bind(counter_name-1))
		option_wrd.disconnect("text_changed",on_option_word_text_changed)
		option_wrd.text_changed.connect(on_option_word_text_changed.bind(counter_name))
		child_keywords[i].option_number = counter_name
	
	if child_keywords.size() == 1:
		continue_conv.show()
	word_options.pop_at(_ch_num)
	if options_v_box.visible: options_v_box.get_child(_ch_num).queue_free()
	child_keywords.pop_at(_ch_num).queue_free()
	option_removed.emit(_ch_num,current_dialogue,current_line)
	keyword_modified.emit(current_dialogue, current_line)
	return true

## This function is used to either hide or show specific elements of the keyword container based
## on the index selected on the dropdown menu. It is connected to the dropdown element so that
## when the user presses it, depending on the key type selected it: (Ending Conversation) hides
## the quest info and extra info, (Give Item) shows quest info and hides the extra info, (Take Item)
## shows quest and extra info, (Not Take Item or Can Battle or Battle) hides quest and extra info.
func _on_key_dropdown_index_selected(_ind: int):
	match _ind:
		0:
			quest_info.hide()
			extra_info_h_box.hide()
		1:
			quest_info.show()
			extra_info_h_box.hide()
		2:
			quest_info.show()
			extra_info_h_box.show()
		3:
			quest_info.hide()
			extra_info_h_box.hide()
		4:
			quest_info.hide()
			extra_info_h_box.hide()
		5:
			quest_info.hide()
			extra_info_h_box.hide()

## This function should be connected to the text edit contained in each option. It requires the
## number of the option as input and depending on the number it searches for that child option and
## modifies it's title based on what the user has written on it. If 0 is given instead a of a
## positive integer, it just modifies the first child option of the keyword.
func on_option_word_text_changed(_option_num: int):
	if _option_num != 0:
		var option_word: TextEdit = options_v_box.get_child(_option_num-1).get_node("OptionWord")
		child_keywords[_option_num-1].modify_keyword_title(option_word.text)
	else :
		child_keywords[0].modify_keyword_title(word_text_edit.text)

## This function is used to convert the given array color number given during the creation of the
## keyword into a usable color. It needs a 3 element array that it then checks each number on it
## and then divides it with 255 which is the highest number for each color and then applies the
## values that it gets into the background color for the keyword title and the panel using newly
## created flat styleboxes.
func _apply_style_color(_col: Array) -> void:
	if _col.size() < 3 : return
	var stl: StyleBoxFlat = StyleBoxFlat.new()
	var stl2: StyleBoxFlat = StyleBoxFlat.new()
	stl.bg_color = Color(_col[0]/255.0,_col[1]/255.0,_col[2]/255.0)
	stl2.bg_color = Color(_col[0]/255.0,_col[1]/255.0,_col[2]/255.0,0.6)
	keyword_label.add_theme_stylebox_override("normal", stl)
	add_theme_stylebox_override("panel", stl2)

## This function is used to get ifnormation on whether the keyword contains a word or not. It
## outputs a bool value depending on the index of the key word dropdown menu or if the title
## of the keyword is the starting one.
func is_it_word() -> bool:
	if !key_word.visible:
		if keyword_label.text == START: return true
		else: return false
	if key_word.get_selected_id() == 1: return true
	else: return false

## This function is used to inform another script of the keyword's sentence content. It returns a
## string value.
func get_word_text() -> String:
	if !word_text_edit.visible: return ""
	return word_text_edit.text

## This function is used by other scripts to receive info regarding the keywords key contents if
## the keyword happens to contain a key value. The value returned is an array containing all the
## key info in strings by gathering them one by one from the relevant components of the scene
## hierarchy.
func get_key_information() -> Array:
	var infoArr: Array = []
	if key_word.get_selected_id() == 1 or key_word.get_selected_id() == 0: return infoArr
	var keytype: String = key_dropdown.get_item_text(key_dropdown.get_selected_id())
	infoArr.append(keytype.replace(" ","_"))
	if extra_info_h_box.visible:
		infoArr[-1] = infoArr[-1]+"_"+extra_info_h_box.get_child(1).text
	if quest_info.visible and quest_info.text != "":
		infoArr.append("QUEST_"+quest_info.text)
	return infoArr

## This function is used to change the contents of the word text edit component from an external
## source. By inputing a string value and if the keyword contains a word another script can
## influence the word value and if the keyword continues without options the keyword's child option
## also changes it's title. 
func modify_word_text(_text: String) -> void:
	if word_text_edit.visible == false: return
	word_text_edit.text = _text
	if keyword_without_opts: on_option_word_text_changed(0)

## This function can be used by another script to change the type of key the keyword contains by
## giving as input the name of the key. In order to achieve the key selection on the dropdown
## menu using a name and not an index we perform a linear search of all the keys on the dropdown
## and when getting a match the function selects that key and informing other components of the
## selection made. If the key provided does not match any selection nothing happens.
func find_and_modify_key_dropdown_based_on_text(_item_text: String) -> void:
	var keys: int = key_dropdown.item_count
	_item_text = _item_text.replace(" ", "_")
	for i in range(keys):
		var curr_item: String = key_dropdown.get_item_text(i).replace(" ", "_")
		if curr_item == _item_text: 
			key_dropdown.select(i)
			_on_key_dropdown_index_selected(i)
			return
	print_debug("FOUND NONE")

## This function can be used by an external source to write information into the extra info and
## quest info in the keyword. The input it needs is the extra info text as the first one, and the
## quest info as the second. The extra and quest info are only needed on some key selections.
func fill_extra_info(_extra_text: String, quest_text: String) -> void:
	_extra_text = _extra_text.split("_")[-1]
	extra_info_h_box.get_child(1).text = _extra_text
	quest_text = quest_text.split("_")[-1]
	quest_info.text = quest_text

## This function can be used by an external script in order to dictate if the keyword contains a key
## value or a sentence. It requires an index as input that it will use to select the appropriate
## value: -1: nothing, 1: sentence, 2: key, 0 or 3+ : NONE.
func select_key_or_word(_indx: int) -> void:
	if _indx <= key_word.item_count: 
		key_word.select(_indx)
		key_word_is_key_or_word(_indx)
