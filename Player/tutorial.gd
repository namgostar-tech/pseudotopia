extends Control

@onready var reticle: Reticle = $"../UserInterface/Reticle"
@onready var operating_player_state: OperatingPlayerState = $"../PlayerStateMachine/OperatingPlayerState"
@onready var player: Player = $".."
@onready var press_e_to_interact: Label = $PressEToInteract
@onready var press_space_to_exit: Label = $PressSpaceToExit
@onready var right_click_to_use: Label = $RightClickToUse
@onready var press_tab_to_put_away: Label = $PressTabToPutAway
@onready var anxiety_meter_explanation: Label = $AnxietyMeterExplanation
@onready var press_tab_to_exit: Label = $PressTabToExit
@onready var inventory_explanation: Label = $InventoryExplanation
@onready var home_button_explanation: Label = $HomeButtonExplanation
@onready var lock_button_explanation: Label = $LockButtonExplanation
@onready var sloppr_explanation: Label = $SlopprExplanation
@onready var maps_explanation: Label = $MapsExplanation
@onready var wallet_explanation: Label = $WalletExplanation
@onready var tips_explanation: Label = $TipsExplanation

var tips_look_at
var anxiety_meter_tip_dismissed : bool = false
var inventory_tip_dismissed : bool = false
var home_button_tip_dismissed : bool = false
var lock_button_tip_dismissed : bool = false
var sloppr_tip_dismissed : bool = false
var maps_tip_dismissed : bool = false
var wallet_tip_dismissed : bool = false
var tips_tip_dismissed : bool = false

func _ready():
	if Global.day != Global.DAYS.MONDAY or Global.night:
		queue_free()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dismiss_tip"):
		if sloppr_explanation.visible:
			sloppr_tip_dismissed = true
		elif maps_explanation.visible:
			maps_tip_dismissed = true
		elif wallet_explanation.visible:
			wallet_tip_dismissed = true
		elif inventory_explanation.visible:
			inventory_tip_dismissed = true
		elif anxiety_meter_explanation.visible:
			anxiety_meter_tip_dismissed = true
		elif home_button_explanation.visible:
			home_button_tip_dismissed = true
		elif lock_button_explanation.visible:
			lock_button_tip_dismissed = true
		elif tips_explanation.visible:
			tips_tip_dismissed = true

func _process(delta: float) -> void:
	if reticle.open:
		press_e_to_interact.show()
	else:
		press_e_to_interact.hide()
	
	if !player.operable:
		press_space_to_exit.hide()
		tips_explanation.hide()
	elif player.operable and player.operable is Foldout:
		press_space_to_exit.show()
		press_space_to_exit.text = "press 'SPACE' to get up"
	elif player.operable:
		if player.looking_at_phone:
			press_space_to_exit.hide()
		else:
			press_space_to_exit.show()
		if player.operable is OperableInterface and player.operable.name == "Workstation" and player.operable.desktop_os and !tips_tip_dismissed:
			tips_explanation.show()
			tips_explanation.global_position = tips_look_at.global_position
		else:
			tips_explanation.hide()
		press_space_to_exit.text = "press 'SPACE' to exit"
	
	if player.HAND.get_child_count() == 0:
		right_click_to_use.hide()
		press_tab_to_put_away.hide()
		home_button_explanation.hide()
		lock_button_explanation.hide()
		sloppr_explanation.hide()
		maps_explanation.hide()
		wallet_explanation.hide()
	else:
		press_tab_to_put_away.show()
		if player.phone_in_hand:
			right_click_to_use.show()
			if player.looking_at_phone:
				right_click_to_use.text = "'right click' to exit"
				if !home_button_tip_dismissed and player.PHONE_OS.locked:
					home_button_explanation.show()
					home_button_explanation.global_position = player.PHONE_CONTAINER.look_at_home_button.global_position
					lock_button_explanation.hide()
					sloppr_explanation.hide()
					maps_explanation.hide()
					wallet_explanation.hide()
				elif !lock_button_tip_dismissed and !player.PHONE_OS.locked and !player.PHONE_OS.app_in_use:
					home_button_explanation.hide()
					lock_button_explanation.show()
					sloppr_explanation.hide()
					maps_explanation.hide()
					wallet_explanation.hide()
					lock_button_explanation.global_position = player.PHONE_CONTAINER.look_at_lock_button.global_position
				else:
					home_button_explanation.hide()
					lock_button_explanation.hide()
				if player.PHONE_OS.app_in_use:
					if !sloppr_tip_dismissed and player.PHONE_OS.app_in_use.name == "Sloppr":
						sloppr_explanation.global_position = player.PHONE_CONTAINER.look_at_app.global_position
						sloppr_explanation.show()
						maps_explanation.hide()
						wallet_explanation.hide()
					elif !maps_tip_dismissed and player.PHONE_OS.app_in_use.name == "Maps":
						maps_explanation.global_position = player.PHONE_CONTAINER.look_at_app.global_position
						sloppr_explanation.hide()
						maps_explanation.show()
						wallet_explanation.hide()
					elif !wallet_tip_dismissed and player.PHONE_OS.app_in_use.name == "Wallet":
						wallet_explanation.global_position = player.PHONE_CONTAINER.look_at_app.global_position
						sloppr_explanation.hide()
						maps_explanation.hide()
						wallet_explanation.show()
					else:
						sloppr_explanation.hide()
						maps_explanation.hide()
						wallet_explanation.hide()
			else:
				home_button_explanation.hide()
				lock_button_explanation.hide()
				sloppr_explanation.hide()
				maps_explanation.hide()
				wallet_explanation.hide()
				right_click_to_use.text = "'right click' to look at the phone"
		elif player.HAND.get_child(0) is GoopBar:
			right_click_to_use.show()
			right_click_to_use.text = "'right click' to vape"
		elif player.HAND.get_child(0) is Coffee or player.HAND.get_child(0) is SillyDrink:
			right_click_to_use.show()
			right_click_to_use.text = "hold 'right click' to drink"
		elif player.HAND.get_child(0) is Consumable:
			right_click_to_use.show()
			right_click_to_use.text = "hold 'right click' to eat"
	
	if !anxiety_meter_tip_dismissed and get_tree().current_scene.passive_anxiety and get_tree().current_scene.passive_anxiety > 0.00002:
		anxiety_meter_explanation.show()
		anxiety_meter_explanation.global_position = player.ANXIETY_METER.point_at.global_position
	else:
		anxiety_meter_explanation.hide()
	
	if player.INVENTORY_INTERFACE.visible:
		if !inventory_tip_dismissed:
			inventory_explanation.show()
			inventory_explanation.global_position = player.INVENTORY_INTERFACE.point_at.global_position
		else:
			inventory_explanation.hide()
		press_tab_to_exit.show()
	else:
		press_tab_to_exit.hide()
		inventory_explanation.hide()
