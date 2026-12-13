extends Control

var overlay: ColorRect
var popup_active := false

func _ready():
	setup_popup_behavior()
	create_overlay()

func create_overlay():
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.5)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.z_index = 100
	add_child(overlay)

func setup_popup_behavior():
	setup_single_popup(%Question1)
	setup_single_popup(%Question2)
	setup_single_popup(%Question3)
	setup_single_popup(%Question4)
	setup_single_popup(%Question5)

func setup_single_popup(popup_node):
	if popup_node:
		if popup_node is PopupPanel:
			popup_node.set_flag(Window.FLAG_POPUP, false)
			popup_node.always_on_top = true
			popup_node.unresizable = true
		elif popup_node is Window:
			popup_node.set_flag(Window.FLAG_POPUP, false)
			popup_node.always_on_top = true
			popup_node.unresizable = true
		else:
			popup_node.mouse_filter = Control.MOUSE_FILTER_STOP

func show_overlay():
	if overlay:
		overlay.visible = true
		overlay.z_index = 100

func ShowQuestion1():
	popup_active = true
	show_overlay()
	%Question1.popup()
	%Question1.z_index = 101

func HideQuestion1():
	%Question1.hide()
	popup_active = false

func ShowQuestion2():
	popup_active = true
	show_overlay()
	%Question2.popup()
	%Question2.z_index = 101

func HideQuestion2():
	%Question2.hide()
	popup_active = false

func ShowQuestion3():
	popup_active = true
	show_overlay()
	%Question3.popup()
	%Question3.z_index = 101

func HideQuestion3():
	%Question3.hide()
	popup_active = false

func ShowQuestion4():
	popup_active = true
	show_overlay()
	%Question4.popup()
	%Question4.z_index = 101

func HideQuestion4():
	%Question4.hide()
	popup_active = false

func ShowQuestion5():
	popup_active = true
	show_overlay()
	%Question5.popup()
	%Question5.z_index = 101

func HideQuestion5():
	%Question5.hide()
	popup_active = false
