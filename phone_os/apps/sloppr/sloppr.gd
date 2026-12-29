extends App

@onready var slop: AnimatedSprite2D = $Slop
@onready var next_slop: Sprite2D = $NextSlop
@onready var handle: Label = $Slop/Handle
@onready var thumbs_up: Button = $ThumbsUp
@onready var thumbs_down: Button = $ThumbsDown
@onready var foreground: ColorRect = $Foreground
@onready var panel: PanelContainer = $Panel
@onready var title: Label = $Panel/VBoxContainer/Title
@onready var body: Label = $Panel/VBoxContainer/Body
@onready var blur: Panel = $Blur

@export var is_desktop_edition : bool = false

var sports_handles_string : String = "dribble_guy,sporty_guru,dribble_guy270,runner_guy_69,runner_guy_26,striker_king,racer_guru660,goalie_king_86,sportsman_central_hub,striker_guy,hoops_genius,striker_guy_hub,sportsman_junkie,dribble_zone,racer_queen_98,hoops_zone124,sporty_fan_x,athlete_genius701,striker_fan84,sportsman_genius,racer_king_67,dribble_fan_75,dribble_junkie_64,dribble_central,goalie_genius,dribble_central_z,goalie_queen_z,runner_guru_z,slam_fan_x,athlete_genius_98,goalie_king,sporty_lover960,sportsman_king_tv,racer_zone_43,dribble_king_27,racer_vibes_83,sportsman_girl_tv,athlete_lover,runner_fan_64,striker_central_71,slam_lover,dribble_lover_tv,goalie_king397,athlete_genius_55,slam_genius_12,sportsman_guy_x,slam_vibes_z,athlete_guru_tv,striker_guy_z,hoops_central_tv,slam_zone639,slam_king356,runner_genius_48,runner_queen,athlete_queen_11,slam_girl197,sportsman_guru,runner_genius_73,racer_genius_x,runner_zone_tv,sporty_king,athlete_vibes_tv,runner_lover_60,dribble_guy554"
var food_handles_string : String = "sips_queen222,bite_guy,chef_lover_tv,foodie_lover838,sips_vibes_85,bite_king776,nibbles_girl_77,snacker_girl,forkful_queen_hub,chef_king_hub,snacker_genius_64,sips_vibes_49,taster_genius,sips_junkie,taster_junkie_64,taster_zone_63,chef_guy_hub,chef_central629,chef_king724,gourmet_vibes931,nibbles_guru,chef_guru_x,gourmet_zone,bite_girl_21,bite_lover_46,sips_vibes,foodie_zone_83,bite_zone209,sips_zone_94,sips_guy524,taster_zone_45,gourmet_guru_39,yum_genius_70,gourmet_king_tv,gourmet_girl142,forkful_central_hub,bite_zone_hub,taster_zone_64,sips_junkie_23,taster_lover53,snacker_lover130,yum_lover,gourmet_lover_73,yum_king_40,chef_guru_tv,gourmet_junkie_51,chef_queen_50,nibbles_genius277,yum_zone379,taster_king754,foodie_junkie806,gourmet_fan841,yum_junkie_z,taster_genius785,foodie_king_z,gourmet_fan_32,snacker_fan_hub,taster_vibes87,taster_junkie_44,yum_guru_74,bite_king139,nibbles_guy108,bite_guru_73,foodie_guru_z"
var fashion_handles_string : String = "draped_queen808,vogue_vibes_hub,draped_guru_99,trendz_girl535,stylista_king826,stylista_genius222,vogue_junkie_tv,trendz_central404,fitcheck_guru,couture_fan712,fitcheck_guru348,threads_girl961,threads_fan_40,styled_vibes_12,chic_lover_tv,chic_fan,runway_king186,couture_king,threads_genius,threads_zone333,stylista_fan_64,couture_central495,trendz_guy611,runway_fan814,threads_king11,threads_genius550,trendz_genius,vogue_guru_64,threads_king_73,runway_fan_83,draped_guru834,runway_queen688,chic_vibes_64,couture_lover_z,threads_genius861,runway_king478,styled_guy428,chic_queen_64,vogue_king_70,styled_junkie_76,couture_fan_x,runway_junkie140,stylista_genius_83,couture_queen853,stylista_central894,styled_central,couture_vibes_tv,trendz_lover806,chic_guy,stylista_central_86,vogue_girl377,threads_fan985,runway_guru,couture_fan_43,vogue_guy_31,stylista_guy827,chic_queen_40,fitcheck_guru906,styled_lover852,fitcheck_zone_48,styled_central_x,fitcheck_queen739,couture_guy,runway_fan_tv"
var nature_handles_string : String = "trails_junkie_42,peaks_central_hub,wildpath_central_x,wanderer_guy_81,trails_junkie_x,trekker_queen_hub,earthtone_central107,peaks_girl_52,peaks_genius,wanderer_fan598,peaks_fan,wanderer_vibes476,hiker_queen996,wildpath_junkie,hiker_central,sunridge_girl,wanderer_guy_x,leafy_king_31,trekker_king_48,wildpath_guy,wanderer_genius,sunridge_guy921,wildpath_king,sunridge_lover_78,leafy_queen,wildpath_zone,trekker_king,hiker_zone,hiker_zone_60,wanderer_fan_98,trails_king_22,wanderer_genius169,wanderer_vibes,wildpath_zone831,wanderer_guru_z,oceanview_genius,peaks_queen_76,trails_genius_z,peaks_zone240,trails_girl712,trails_guy_39,wildpath_vibes_tv,wanderer_queen_29,trails_girl,oceanview_zone_76,peaks_central743,sunridge_zone155,sunridge_girl748,trails_girl_94,hiker_guru_tv,sunridge_zone_64,earthtone_genius_x,sunridge_lover,trails_guy,trails_genius383,oceanview_vibes535,sunridge_lover627,wanderer_junkie,sunridge_central,oceanview_vibes_x,oceanview_girl,trekker_junkie,sunridge_king280,wildpath_central_46"
var fitness_handles_string : String = "trainer_junkie_52,beastmode_zone_64,beastmode_central_54,trainer_guy_z,beastmode_junkie_84,reps_girl_95,flexx_genius_64,flexx_lover_20,trainer_junkie_hub,yogini_girl_z,reps_zone,fitfuel_zone_15,shredder_lover,yogini_junkie,reps_guy_z,trainer_guy_hub,gymrat_king326,gymrat_king_48,beastmode_guy,trainer_fan_64,beastmode_guru_z,liftr_central_34,flexx_vibes873,flexx_queen,trainer_central_tv,gymrat_guy,yogini_central_x,trainer_queen_66,flexx_fan_z,fitfuel_guru_tv,beastmode_zone,yogini_guru_39,liftr_fan_tv,beastmode_lover_54,trainer_genius_86,beastmode_guru586,fitfuel_zone_29,fitfuel_vibes_37,flexx_queen307,gymrat_junkie,beastmode_zone_50,trainer_guru_64,yogini_genius,reps_lover_97,flexx_king_tv,trainer_genius_47,trainer_queen_40,reps_king_86,liftr_lover_hub,liftr_fan,beastmode_king161,corefocus_genius872,shredder_junkie_61,liftr_king,liftr_zone_43,reps_vibes969,beastmode_guy_64,corefocus_girl,trainer_queen_tv,gymrat_central,yogini_genius_x,gymrat_junkie27,shredder_guru,reps_king192"
var tech_handles_string : String = "cyber_guru465,bitstream_guru,debugr_zone737,techie_queen,byte_genius,devbot_king126,techie_guru_84,bitstream_lover897,coder_guru16,glitch_lover199,coder_fan451,prompted_vibes974,compile_king_48,compile_central992,byte_genius_87,coder_girl101,glitch_junkie_77,byte_zone,cyber_central_64,prompted_junkie_38,techie_king_67,prompted_central,cyber_lover_43,glitch_junkie446,byte_genius_64,glitch_fan114,coder_king_29,techie_zone505,prompted_fan169,bitstream_vibes_11,techie_genius,prompted_girl690,cyber_central602,coder_central,byte_central155,techie_fan_85,debugr_king452,debugr_guy868,prompted_guy_tv,byte_girl_47,devbot_queen,byte_guy,byte_guy_z,debugr_fan679,techie_lover,coder_lover_68,compile_girl_x,debugr_lover,prompted_guru263,bitstream_guy_40,debugr_guru822,compile_king_72,devbot_lover123,bitstream_lover_z,cyber_queen_z,prompted_junkie,devbot_guru,techie_zone_x,glitch_junkie,devbot_genius_x,techie_guy_tv,bitstream_queen_x,compile_girl_64,bitstream_zone"
var art_handles_string : String = "artcore_central,doodle_girl_89,doodle_guy_tv,canvas_guy_tv,illustr8_girl_22,palette_central,artcore_lover132,illustr8_fan,sketcha_guru_x,palette_queen_73,palette_queen_71,artcore_central_64,brushly_zone_x,inked_guru,artcore_vibes_54,brushly_guru88,designio_central143,strokes_fan425,palette_queen_13,sketcha_zone,canvas_genius_24,illustr8_central,designio_queen_x,inked_guru_64,brushly_central331,strokes_king_29,illustr8_vibes,canvas_genius943,canvas_vibes_64,artcore_queen,designio_guru_64,inked_king_72,designio_fan251,brushly_genius,artcore_girl_50,designio_lover_tv,doodle_guru_x,brushly_girl,sketcha_vibes383,illustr8_guru_55,illustr8_fan_64,inked_vibes,doodle_vibes_z,artcore_fan_z,inked_king,brushly_queen,palette_fan24,strokes_queen733,illustr8_central_x,strokes_junkie481,sketcha_king_x,artcore_central979,strokes_lover_z,strokes_central_93,illustr8_junkie_76,canvas_central_93,strokes_guy,artcore_girl,strokes_lover925,palette_guy_z,sketcha_central_11,artcore_zone_tv,brushly_junkie_hub,artcore_queen875"
var travel_handles_string : String = "roamer_girl724,triplog_guy,exploro_genius_64,maptrail_fan_66,maptrail_girl131,flyaway_king,maptrail_central_64,layover_zone_64,flyaway_king_73,globetrot_zone_51,flyaway_queen,triplog_fan238,layover_vibes_52,exploro_king_64,flyaway_fan,exploro_zone,roamer_vibes_61,exploro_king685,flyaway_king_x,exploro_genius_41,airpath_vibes_64,globetrot_vibes999,roamer_fan923,passport_guru_z,passport_vibes_z,layover_lover_64,layover_genius,layover_fan746,destiny_lover_z,maptrail_girl_z,roamer_king_76,maptrail_genius730,flyaway_lover_88,roamer_vibes_z,flyaway_fan_z,globetrot_lover,destiny_junkie593,maptrail_fan817,layover_central,passport_central,flyaway_fan350,globetrot_central821,roamer_guru_64,maptrail_zone,maptrail_girl,exploro_zone_79,passport_guru_x,passport_junkie739,passport_vibes_64,passport_central_tv,layover_zone_54,passport_king_84,airpath_girl_44,exploro_junkie,airpath_vibes_tv,roamer_queen,maptrail_vibes_64,airpath_guy_82,globetrot_zone_tv,airpath_queen_hub,globetrot_king_92,maptrail_girl_x,destiny_central_z,exploro_king_53"
var memes_handles_string : String = "lolbyte_king,moodpost_guru_x,roflbot_lover843,clownin_guy_11,lmao_junkie,lmao_junkie282,lolbyte_queen_57,roflbot_guru781,memez_genius,hahas_girl_z,moodpost_queen_64,memez_junkie816,hahas_lover,roflbot_junkie_51,jester_guy30,moodpost_fan826,jester_king191,jester_lover_64,roflbot_zone_45,lolbyte_fan_10,clownin_girl,memez_girl_26,lolbyte_genius4,hahas_junkie221,hahas_zone_hub,lmao_guy_31,clownin_zone,jester_lover524,clownin_zone_11,roflbot_fan_58,lolbyte_queen,lolbyte_guy,lolbyte_lover_hub,lolbyte_zone,jester_vibes_64,moodpost_girl_98,jester_queen_70,snort_lover_84,lmao_central_z,gigglez_vibes_93,jester_girl_hub,moodpost_guy_tv,lmao_central_98,jester_vibes_11,roflbot_queen_z,snort_guru_64,lmao_guru_14,lolbyte_zone_77,memez_central_63,hahas_king,clownin_guy,lolbyte_central_68,lolbyte_genius629,moodpost_fan_80,hahas_zone,moodpost_central,memez_zone603,gigglez_guy_hub,moodpost_guy_26,clownin_guru_64,gigglez_king_36,lolbyte_king_44,moodpost_genius_79,hahas_zone320"
var beauty_handles_string : String = "beautify_fan_z,linerqueen_vibes,lipstix_genius_tv,makeupby_king_83,beautify_genius_72,highlighted_vibes,glammy_vibes_44,highlighted_guru_61,linerqueen_genius758,makeupby_genius57,glowedit_central_x,beautify_guru_x,linerqueen_king_22,glowedit_fan,highlighted_junkie,makeupby_lover801,blushr_zone,highlighted_central,glowedit_junkie,contour_genius,facebeat_lover,linerqueen_genius2,makeupby_guy,glammy_vibes_tv,lipstix_vibes_64,beautify_central_x,highlighted_zone_hub,makeupby_guy_42,contour_king_32,glowedit_zone788,glowedit_vibes_56,lipstix_girl,glammy_junkie_x,linerqueen_genius_66,blushr_zone_x,lipstix_lover_52,contour_king954,facebeat_junkie108,linerqueen_king402,glowedit_guru_hub,linerqueen_junkie_59,glowedit_fan_x,facebeat_genius_73,glammy_genius314,blushr_girl_z,blushr_genius,linerqueen_zone_54,facebeat_guy,blushr_vibes,highlighted_fan,glowedit_king,glowedit_girl546,glowedit_genius_38,glammy_genius_81,linerqueen_lover769,facebeat_guru_63,beautify_zone,contour_vibes_64,blushr_queen,beautify_central_z,glowedit_zone_90,makeupby_zone,contour_junkie320,glammy_fan"
var animals_handles_string : String = "furrybud_vibes,tailspin_central324,furrybud_guy,petgram_vibes_z,pawz_junkie_z,purrito_lover651,doggo_zone,tailspin_guy_48,tailspin_queen,petgram_king173,tailspin_genius_27,purrito_vibes_tv,whiskr_girl_x,barkmode_girl_hub,pawz_fan_x,petgram_lover_hub,pawz_junkie707,furrybud_central_23,pawz_girl822,petgram_vibes,pawz_guy,barkmode_guy403,doggo_guy,purrito_central_z,petgram_girl_64,pawz_fan_82,purrito_queen_35,tailspin_lover,whiskr_guru,tailspin_guy_10,petgram_lover_26,whiskr_junkie,doggo_queen_94,pawz_king117,petgram_junkie_z,pawz_guru347,petgram_queen,doggo_lover9,whiskr_central_64,petgram_genius,furrybud_girl695,furrybud_guru_80,petgram_fan260,furrybud_vibes_tv,barkmode_lover,barkmode_junkie,pawz_genius_42,snuggles_fan,purrito_central210,petgram_fan227,pawz_guy_83,doggo_guru_x,meowster_king_z,purrito_guru217,whiskr_girl_99,petgram_king,furrybud_zone_64,whiskr_central854,doggo_junkie,petgram_central_99,pawz_junkie_47,furrybud_zone_42,pawz_queen_71,barkmode_king"
var decor_handles_string : String = "homegram_central_17,cozyvibe_guy,pillowscape_vibes_16,pillowscape_guru_44,ambientz_central_86,decohaus_girl_11,cozyvibe_genius_67,plantcorner_guru_92,roomedit_vibes_64,pillowscape_central730,homegram_genius_82,modspace_girl_z,plantcorner_fan_hub,decohaus_central_42,hyggehome_junkie932,nested_central_94,decohaus_guy_hub,pillowscape_guru,ambientz_lover_x,cozyvibe_guru,decohaus_central,hyggehome_girl_13,roomedit_genius_tv,plantcorner_genius842,ambientz_guy_71,homegram_zone_16,hyggehome_guru_89,hyggehome_queen_z,roomedit_guy,hyggehome_queen224,pillowscape_queen_z,pillowscape_zone_64,roomedit_fan539,roomedit_vibes,decohaus_girl_64,homegram_girl,plantcorner_queen,decohaus_genius_60,plantcorner_queen1,plantcorner_junkie741,homegram_lover,ambientz_vibes,decohaus_zone629,plantcorner_fan_x,pillowscape_zone175,nested_lover,ambientz_lover857,hyggehome_fan_16,decohaus_queen_z,plantcorner_guru_64,nested_guy_hub,plantcorner_genius220,cozyvibe_guru436,nested_guru,homegram_vibes_z,hyggehome_guru435,modspace_king_48,decohaus_guru214,homegram_guru_hub,cozyvibe_fan_tv,nested_vibes240,decohaus_vibes819,homegram_zone_64,homegram_guy_64"

var sports_handles : Array = []
var food_handles : Array = []
var fashion_handles : Array = []
var nature_handles : Array = []
var fitness_handles : Array = []
var tech_handles : Array = []
var art_handles : Array = []
var travel_handles : Array = []
var memes_handles : Array = []
var beauty_handles : Array = []
var animals_handles : Array = []
var decor_handles : Array = []

var useable : bool = true

var preference_dict : Dictionary = {
	"sports" : 0.0,
	"food" : 0.0,
	"fashion" : 0.0,
	"nature" : 0.0,
	"fitness" : 0.0,
	"tech" : 0.0,
	"art" : 0.0,
	"travel" : 0.0,
	"memes" : 0.0,
	"beauty" : 0.0,
	"animals" : 0.0,
	"decor" : 0.0,
}

var slop_resting_position : Vector2
var next_slop_resting_position : Vector2
var mouse_over : Control
var disabled : bool = false

func _ready() -> void:
	super._ready()
	initialize_handle_arrays()
	load_new_slop(preference_dict.keys().pick_random())
	slop_resting_position = slop.position
	next_slop_resting_position = next_slop.position
	thumbs_up.mouse_entered.connect(thumbs_up_mouse_entered)
	thumbs_up.mouse_exited.connect(thumbs_up_mouse_exited)
	thumbs_down.mouse_entered.connect(thumbs_down_mouse_entered)
	thumbs_down.mouse_exited.connect(thumbs_down_mouse_exited)
	foreground.mouse_entered.connect(foreground_mouse_entered)
	foreground.mouse_exited.connect(foreground_mouse_exited)
	
func _process(delta):
	super._process(delta)
	var first_incomplete_task = TaskManager.get_first_incomplete_task()
	var data_center := Global.level as DataCenter
	if data_center and first_incomplete_task and first_incomplete_task is Dictionary:
		if data_center.clocked_in and first_incomplete_task["name"] != "Wait for Further Instruction":
			panel.show()
			if first_incomplete_task["name"] == "Check on Employee #":
				var worker_id = first_incomplete_task["worker_to_check"].worker_identity.worker_id
				title.text = first_incomplete_task["name"] + str(worker_id)
				body.text = first_incomplete_task["description"]
			elif first_incomplete_task["name"] == "Clean Up the Mess on Floor #":
				var current_floor = first_incomplete_task["current_floor"]
				title.text = first_incomplete_task["name"] + str(current_floor)
				body.text = first_incomplete_task["description"]
			else:
				title.text = first_incomplete_task["name"]
				body.text = first_incomplete_task["description"]
		else:
			panel.hide()
	else:
		panel.hide()
	blur.visible = panel.visible
	if Input.is_action_just_pressed("ui_accept") and (player.phone_in_hand or is_desktop_edition) and !panel.visible:
		if mouse_over == thumbs_up and !disabled:
			preference_dict[slop.animation] += 5.0
			thumbs_up.scale = Vector2.ONE * 0.7
		elif mouse_over == thumbs_down and !disabled:
			preference_dict[slop.animation] -= 5.0
			thumbs_down.scale = Vector2.ONE * 0.7
		elif (mouse_over == foreground or !is_desktop_edition) and !disabled:
			scroll_slop()
	if mouse_over == thumbs_up:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 1.2, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 0.8, delta * 15)
	elif mouse_over == thumbs_down:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 0.8, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 1.2, delta * 15)
	else:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 1.0, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 1.0, delta * 15)

func _physics_process(delta: float) -> void:
	preference_dict[slop.animation] += 0.1

func thumbs_up_mouse_entered():
	mouse_over = thumbs_up

func thumbs_up_mouse_exited():
	mouse_over = null

func thumbs_down_mouse_entered():
	mouse_over = thumbs_down

func thumbs_down_mouse_exited():
	mouse_over = null

func foreground_mouse_entered():
	mouse_over = foreground
	
func foreground_mouse_exited():
	mouse_over = null

func scroll_slop():
	var tween1 = get_tree().create_tween()
	tween1.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Start next_slop movement immediately (independent tween)
	tween1.tween_property(next_slop, "position:y", slop_resting_position.y, 0.2)
	tween1.parallel().tween_property(next_slop, "scale", slop.scale, 0.2)
	tween1.parallel().tween_property(next_slop, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.2)

	var tween2 = get_tree().create_tween()
	tween2.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Slop moves up slightly and fades out in parallel
	tween2.parallel().tween_property(slop, "position:y", slop_resting_position.y - 5.0, 0.1)
	tween2.parallel().tween_property(slop, "modulate", Color(0, 0, 0, 0), 0.1)

	# After fade out, teleport slop to next_slop's position
	tween2.tween_callback(Callable(slop, "set_modulate").bind(Color(0, 0, 0, 0)))
	tween2.tween_callback(Callable(slop, "set_position").bind(next_slop.position - Vector2(0.0, 3.0)))
	tween2.tween_callback(Callable(slop, "set_scale").bind(next_slop.scale))
	tween2.tween_callback(Callable(self, "load_new_slop").bind(get_weighted_random_preference()))
	tween2.tween_callback(Callable(player, "add_anxiety").bind(-0.01))

	# Animate slop back and fade in
	tween2.tween_property(slop, "position:y", slop_resting_position.y, 0.1)
	tween2.parallel().tween_property(slop, "scale", Vector2(0.667, 0.667), 0.1)
	tween2.parallel().tween_property(slop, "modulate", Color(1, 1, 1, 1), 0.1)

	# Instantly hide next_slop and teleport it
	tween2.tween_callback(Callable(next_slop, "set_modulate").bind(Color(0, 0, 0, 0)))
	tween2.tween_callback(Callable(next_slop, "set_scale").bind(Vector2(0.629, 0.629)))
	tween2.tween_callback(Callable(next_slop, "set_position").bind(next_slop_resting_position))

	# Fade next_slop back in
	tween2.tween_property(next_slop, "modulate", Color(1, 1, 1, 1), 0.1)
	
func get_weighted_random_preference() -> String:
	var keys = preference_dict.keys()
	if keys.size() == 0:
		return ""  # return empty if dictionary is empty
	
	# Sort keys by their values (highest first)
	var sorted_keys = keys.duplicate()
	sorted_keys.sort_custom(func(a, b): return preference_dict[b] < preference_dict[a])

	var highest = sorted_keys[0]
	var second_highest = ""
	if sorted_keys.size() > 1:
		second_highest = sorted_keys[1]
	
	var other_keys = []
	for i in range(2, sorted_keys.size()):
		other_keys.append(sorted_keys[i])
	
	var rand = randf()
	if rand < 0.4:
		return highest
	elif rand < 0.6 and second_highest != "":
		return second_highest
	else:
		# Randomly select from the remaining keys
		if other_keys.size() == 0:
			# Only one or two keys exist
			return highest if second_highest == "" else second_highest
		else:
			return other_keys[randi() % other_keys.size()]

func load_new_slop(category : String):
	pick_random_name_from_category(category)
	slop.animation = category
	slop.set_frame_and_progress(randi_range(0, 63), 0.0)

func pick_random_name_from_category(category : String):
	var selection : String = "null"
	match category:
		"sports":
			selection = sports_handles.pick_random()
		"food":
			selection = food_handles.pick_random()
		"fashion":
			selection = fashion_handles.pick_random()
		"nature":
			selection = nature_handles.pick_random()
		"fitness":
			selection = fitness_handles.pick_random()
		"tech":
			selection = tech_handles.pick_random()
		"art":
			selection = art_handles.pick_random()
		"travel":
			selection = travel_handles.pick_random()
		"memes":
			selection = memes_handles.pick_random()
		"beauty":
			selection = beauty_handles.pick_random()
		"animals":
			selection = animals_handles.pick_random()
		"decor":
			selection = decor_handles.pick_random()
	handle.text = "@" + selection

func initialize_handle_arrays():
	sports_handles = sports_handles_string.split(",")
	food_handles = food_handles_string.split(",")
	fashion_handles = fashion_handles_string.split(",")
	nature_handles = nature_handles_string.split(",")
	fitness_handles = fitness_handles_string.split(",")
	tech_handles = tech_handles_string.split(",")
	art_handles = art_handles_string.split(",")
	travel_handles = travel_handles_string.split(",")
	memes_handles = memes_handles_string.split(",")
	beauty_handles = beauty_handles_string.split(",")
	animals_handles = animals_handles_string.split(",")
	decor_handles = decor_handles_string.split(",")
