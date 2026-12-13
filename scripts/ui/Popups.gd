extends Control

var virtual_joystick: VirtualJoystick
var overlay: ColorRect
var popup_active := false
var question_popup_active := false
var registered_popups: Array = []

func _ready():
	find_virtual_joystick()
	create_overlay()
	auto_register_popups()

func _input(event):
	if overlay and overlay.visible and (event is InputEventMouseButton or event is InputEventScreenTouch):
		if not is_click_on_popup(event.position):
			get_viewport().set_input_as_handled()

func create_overlay():
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.5)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.z_index = 100
	add_child(overlay)

func show_overlay():
	if overlay:
		overlay.visible = true
		overlay.z_index = 100

func hide_overlay():
	if overlay:
		overlay.visible = false

func find_virtual_joystick():
	var root = get_tree().current_scene
	virtual_joystick = find_joystick_recursive(root)
	if not virtual_joystick:
		var ui_nodes = get_tree().get_nodes_in_group("ui")
		for node in ui_nodes:
			if node is VirtualJoystick:
				virtual_joystick = node
				break

func find_joystick_recursive(node: Node) -> VirtualJoystick:
	if node is VirtualJoystick:
		return node
	for child in node.get_children():
		var result = find_joystick_recursive(child)
		if result:
			return result
	return null

func reset_joystick_for_popup():
	if virtual_joystick:
		virtual_joystick.is_pressed = false
		virtual_joystick.output = Vector2.ZERO
		virtual_joystick._touch_index = -1
		virtual_joystick._base.position = virtual_joystick._base_default_position
		virtual_joystick._tip.position = virtual_joystick._tip_default_position
		virtual_joystick._tip.modulate = virtual_joystick._default_color
		virtual_joystick.is_disabled = true
		if virtual_joystick.use_input_actions:
			var actions = [virtual_joystick.action_left, virtual_joystick.action_right, virtual_joystick.action_down, virtual_joystick.action_up]
			for action in actions:
				if Input.is_action_pressed(action):
					Input.action_release(action)

func enable_joystick_after_popup():
	if virtual_joystick:
		virtual_joystick.is_pressed = false
		virtual_joystick.output = Vector2.ZERO
		virtual_joystick._touch_index = -1
		virtual_joystick.is_disabled = false

func reset_joystick_state_only():
	if virtual_joystick:
		virtual_joystick.is_pressed = false
		virtual_joystick.output = Vector2.ZERO
		virtual_joystick._touch_index = -1
		virtual_joystick._base.position = virtual_joystick._base_default_position
		virtual_joystick._tip.position = virtual_joystick._tip_default_position
		virtual_joystick._tip.modulate = virtual_joystick._default_color
		if virtual_joystick.use_input_actions:
			var actions = [virtual_joystick.action_left, virtual_joystick.action_right, virtual_joystick.action_down, virtual_joystick.action_up]
			for action in actions:
				if Input.is_action_pressed(action):
					Input.action_release(action)

func auto_register_popups():
	var popup_nodes = find_all_popup_nodes(self)
	for popup_node in popup_nodes:
		register_popup(popup_node)

func find_all_popup_nodes(node: Node) -> Array:
	var popup_nodes = []
	if node is PopupPanel or node is Window or (
		node is Control and (
			   node.name.begins_with("Set1_Word")
			or node.name.begins_with("Set2_Word")
			or node.name.begins_with("Set1_Affix")
			or node.name.begins_with("Set2_Affix")
			or node.name.begins_with("Set1_Key")
			or node.name.begins_with("Set2_Key")
			or node.name.begins_with("Set2_Question")
			or node.name.begins_with("Set2_Answer")
			or node.name.begins_with("Set2_FirstWrongAns")
			or node.name.begins_with("Set2_SecondWrongAns")
			or node.name.begins_with("Set2_Correct")
			or node.name.begins_with("Set2_FirstWrong")
			or node.name.begins_with("Set2_SecondWrong")
			or node.name.begins_with("Question")
			or node.name.begins_with("Answer")
			or node.name.begins_with("FirstWrongAns")
			or node.name.begins_with("SecondWrongAns")
			or node.name.begins_with("Correct")
			or node.name.begins_with("FirstWrong")
			or node.name.begins_with("SecondWrong")
		)
	):
		popup_nodes.append(node)
	
	for child in node.get_children():
		popup_nodes += find_all_popup_nodes(child)
	return popup_nodes

func register_popup(popup_node: Node):
	if popup_node and popup_node not in registered_popups:
		registered_popups.append(popup_node)
		setup_single_popup(popup_node)

func setup_single_popup(popup_node):
	if popup_node:
		if popup_node is PopupPanel or popup_node is Window:
			popup_node.set_flag(Window.FLAG_POPUP, false)
			popup_node.always_on_top = true
			popup_node.unresizable = true
		else:
			popup_node.mouse_filter = Control.MOUSE_FILTER_STOP

func show_word_popup(popup_node: Node, show_overlay_bg: bool = false):
	if popup_node and popup_node in registered_popups:
		popup_active = true
		reset_joystick_for_popup()
		if show_overlay_bg:
			show_overlay()
		if popup_node.has_method("popup"):
			popup_node.popup()
		else:
			popup_node.show()
		popup_node.z_index = 101

func hide_word_popup(popup_node: Node, had_overlay: bool = false):
	if popup_node and popup_node in registered_popups:
		popup_node.hide()
		if had_overlay:
			hide_overlay()
		enable_joystick_after_popup()
		popup_active = false

func show_question_popup(popup_node: Node):
	if popup_node and popup_node in registered_popups:
		question_popup_active = true
		reset_joystick_state_only()
		if popup_node.has_method("popup"):
			popup_node.popup()
		else:
			popup_node.show()
		popup_node.z_index = 101

func hide_question_popup(popup_node: Node):
	if popup_node and popup_node in registered_popups:
		popup_node.hide()
		question_popup_active = false

func show_timed_popup(popup_name: String, duration: float = 5.0):
	var popup_node = get_node("%" + popup_name)
	show_question_popup(popup_node)
	await get_tree().create_timer(duration).timeout
	hide_question_popup(popup_node)

func is_click_on_popup(click_pos: Vector2) -> bool:
	for popup in registered_popups:
		if popup.visible and Rect2(popup.global_position, popup.size).has_point(click_pos):
			return true
	return false

func HideAllPopups():
	for i in range(1, 21):
		var w1 = get_node_or_null("%Set1_Word" + str(i))
		if w1: hide_word_popup(w1, true)
		var a1 = get_node_or_null("%Set1_Affix" + str(i))
		if a1: hide_word_popup(a1, true)
		var k1 = get_node_or_null("%Set1_Key" + str(i))
		if k1: hide_word_popup(k1, true)

	for i in range(1, 21):
		var w2 = get_node_or_null("%Set2_word" + str(i))
		if not w2:
			w2 = get_node_or_null("%Set2Word" + str(i))
		if w2: hide_word_popup(w2, true)
		var a2 = get_node_or_null("%Set2_Affix" + str(i))
		if a2: hide_word_popup(a2, true)
		var k2 = get_node_or_null("%Set2_Key" + str(i))
		if k2: hide_word_popup(k2, true)

	for i in range(1, 21):
		var q1 = get_node_or_null("%Question" + str(i))
		if q1: hide_question_popup(q1)
		var ans1 = get_node_or_null("%Answer" + str(i))
		if ans1: hide_question_popup(ans1)

	for i in range(1, 21):
		var q2 = get_node_or_null("%Set2_Question" + str(i))
		if q2: hide_question_popup(q2)
		var ans2 = get_node_or_null("%Set2_Answer" + str(i))
		if ans2: hide_question_popup(ans2)

	for i in range(1, 21):
		var fb1 = [
			get_node_or_null("%FirstWrongAns" + str(i)),
			get_node_or_null("%SecondWrongAns" + str(i)),
			get_node_or_null("%Correct" + str(i)),
			get_node_or_null("%FirstWrong" + str(i)),
			get_node_or_null("%SecondWrong" + str(i)),
			get_node_or_null("%Set2_FirstWrongAns" + str(i)),
			get_node_or_null("%Set2_SecondWrongAns" + str(i)),
			get_node_or_null("%Set2_Correct" + str(i)),
			get_node_or_null("%Set2_FirstWrong" + str(i)),
			get_node_or_null("%Set2_SecondWrong" + str(i))
		]
		for fb in fb1:
			if fb: hide_question_popup(fb)

	for i in range(1, 21):
		var invs = [
			get_node_or_null("%Set1_Word_Inv" + str(i)),
			get_node_or_null("%Set2_Word_Inv" + str(i)),
			get_node_or_null("%Set1_Affix_Inv" + str(i)),
			get_node_or_null("%Set2_Affix_Inv" + str(i)),
			get_node_or_null("%Set1_Key_Inv" + str(i)),
			get_node_or_null("%Set2_Key_Inv" + str(i))
		]
		for inv in invs:
			if inv: hide_word_popup(inv, true)

	hide_overlay()
	enable_joystick_after_popup()
	popup_active = false
	question_popup_active = false

func ShowSet1_Word(word_number: int):
	var word_node = get_node_or_null("%Set1_Word" + str(word_number))
	if word_node:
		show_word_popup(word_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(word_node, true)

func HideSet1_Word():
	for i in range(1, 21):
		var word_node = get_node_or_null("%Set1_Word" + str(i))
		if word_node:
			hide_word_popup(word_node, true)

func ShowSet1_Affix(affix_number: int):
	var affix_node = get_node_or_null("%Set1_Affix" + str(affix_number))
	if affix_node:
		show_word_popup(affix_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(affix_node, true)

func HideSet1_Affix():
	for i in range(1, 21):
		var affix_node = get_node_or_null("%Set1_Affix" + str(i))
		if affix_node:
			hide_word_popup(affix_node, true)

func ShowSet1_Key(key_number: int):
	var key_node = get_node_or_null("%Set1_Key" + str(key_number))
	if key_node:
		show_word_popup(key_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(key_node, true)

func HideSet1_Key():
	for i in range(1, 21):
		var key_node = get_node_or_null("%Set1_Key" + str(i))
		if key_node:
			hide_word_popup(key_node, true)

func ShowSet2_Words(word_number: int):
	var word_node = get_node_or_null("%Set2_Word" + str(word_number))
	if not word_node:
		word_node = get_node_or_null("%Set2Word" + str(word_number))
	if word_node:
		show_word_popup(word_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(word_node, true)

func HideSet2_Words():
	for i in range(1, 21):
		var word_node = get_node_or_null("%Set2_Word" + str(i))
		if not word_node:
			word_node = get_node_or_null("%Set2Word" + str(i))
		if word_node:
			hide_word_popup(word_node, true)

func ShowSet2_Affix(affix_number: int):
	var affix_node = get_node_or_null("%Set2_Affix" + str(affix_number))
	if affix_node:
		show_word_popup(affix_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(affix_node, true)

func HideSet2_Affix():
	for i in range(1, 21):
		var affix_node = get_node_or_null("%Set2_Affix" + str(i))
		if affix_node:
			hide_word_popup(affix_node, true)

func ShowSet2_Key(key_number: int):
	var key_node = get_node_or_null("%Set2_Key" + str(key_number))
	if key_node:
		show_word_popup(key_node, true)
		await get_tree().create_timer(5.0).timeout
		hide_word_popup(key_node, true)

func HideSet2_Key():
	for i in range(1, 21):
		var key_node = get_node_or_null("%Set2_Key" + str(i))
		if key_node:
			hide_word_popup(key_node, true)

func ShowQuestion(question_number: int):
	show_question_popup(get_node("%Question" + str(question_number)))

func HideQuestion(question_number: int):
	hide_question_popup(get_node("%Question" + str(question_number)))

func ShowAnswer(answer_number: int):
	show_question_popup(get_node("%Answer" + str(answer_number)))

func HideAnswer(answer_number: int):
	hide_question_popup(get_node("%Answer" + str(answer_number)))

func ShowSet2_Question(question_number: int):
	show_question_popup(get_node("%Set2_Question" + str(question_number)))

func HideSet2_Question(question_number: int):
	get_node("%Set2_Question" + str(question_number)).visible = false

func ShowSet2_Answer(answer_number: int):
	show_question_popup(get_node("%Set2_Answer" + str(answer_number)))

func HideSet2_Answer(answer_number: int):
	hide_question_popup(get_node("%Set2_Answer" + str(answer_number)))

func ShowFirstWrongAns(number: int):
	show_timed_popup("FirstWrongAns" + str(number))

func ShowSecondWrongAns(number: int):
	show_timed_popup("SecondWrongAns" + str(number))

func ShowCorrect(number: int):
	show_timed_popup("Correct" + str(number))

func ShowFirstWrong(number: int):
	show_timed_popup("FirstWrong" + str(number))

func ShowSecondWrong(number: int):
	show_timed_popup("SecondWrong" + str(number))

func ShowSet2_FirstWrongAns(number: int):
	show_timed_popup("Set2_FirstWrongAns" + str(number))

func ShowSet2_SecondWrongAns(number: int):
	show_timed_popup("Set2_SecondWrongAns" + str(number))

func ShowSet2_Correct(number: int):
	show_timed_popup("Set2_Correct" + str(number))

func ShowSet2_FirstWrong(number: int):
	show_timed_popup("Set2_FirstWrong" + str(number))

func ShowSet2_SecondWrong(number: int):
	show_timed_popup("Set2_SecondWrong" + str(number))

func ShowSet1_Word_Inv(word_number: int):
	show_word_popup(get_node("%Set1_Word_Inv" + str(word_number)), true)

func HideSet1_Word_Inv(word_number: int):
	hide_word_popup(get_node("%Set1_Word_Inv" + str(word_number)), true)

func ShowSet2_Word_Inv(word_number: int):
	show_word_popup(get_node("%Set2_Word_Inv" + str(word_number)), true)

func HideSet2_Word_Inv(word_number: int):
	hide_word_popup(get_node("%Set2_Word_Inv" + str(word_number)), true)

func ShowSet1_Affix_Inv(affix_number: int):
	show_word_popup(get_node("%Set1_Affix_Inv" + str(affix_number)), true)

func HideSet1_Affix_Inv(affix_number: int):
	hide_word_popup(get_node("%Set1_Affix_Inv" + str(affix_number)), true)

func ShowSet2_Affix_Inv(affix_number: int):
	show_word_popup(get_node("%Set2_Affix_Inv" + str(affix_number)), true)

func HideSet2_Affix_Inv(affix_number: int):
	hide_word_popup(get_node("%Set2_Affix_Inv" + str(affix_number)), true)

func ShowSet1_Key_Inv(key_number: int):
	show_word_popup(get_node("%Set1_Key_Inv" + str(key_number)), true)

func HideSet1_Key_Inv(key_number: int):
	hide_word_popup(get_node("%Set1_Key_Inv" + str(key_number)), true)

func ShowSet2_Key_Inv(key_number: int):
	show_word_popup(get_node("%Set2_Key_Inv" + str(key_number)), true)

func HideSet2_Key_Inv(key_number: int):
	hide_word_popup(get_node("%Set2_Key_Inv" + str(key_number)), true)

func _on_exit_bag_btn_pressed():
	for i in range(1, 21):
		var popup = get_node_or_null("%WordInv" + str(i))
		if popup and popup.visible:
			popup.visible = false
	for i in range(1, 21):
		var set2_popup = get_node_or_null("%Set2_WordInv" + str(i))
		if set2_popup and set2_popup.visible:
			set2_popup.visible = false
	hide_overlay()
	enable_joystick_after_popup()
	popup_active = false
