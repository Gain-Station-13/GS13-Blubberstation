/datum/emote/living/gurgle
	key = "gurgle"
	key_third_person = "gurgles"
	message = "'s belly gurgles"
	emote_type = EMOTE_AUDIBLE

/datum/emote/living/gurgle/proc/get_sound_gs13()
	return pick('modular_gs/sound/voice/gurgle1.ogg', 'modular_gs/sound/voice/gurgle2.ogg',
				'modular_gs/sound/voice/gurgle3.ogg', 'modular_gs/sound/voice/gurgle4.ogg',) // Lets get any of the gurgle sounds we have set.

/datum/emote/living/gurgle/run_emote(mob/living/user, params)
	. = ..()
	var/tmp_sound = get_sound_gs13()
	playsound(source = user,soundin = tmp_sound, vol = 50, vary = FALSE, volume_preference = /datum/preference/numeric/volume/sound_digestive)

/datum/emote/living/burp
	var/reduction_min = 50 //adjusted because "fullness reduction" happens at a rate of 15 every 2 seconds, and emotes can only reduce it every 5
	var/reduction_max = 70
	var/noise_pref = /datum/preference/numeric/volume/burping_noises
	var/percentage_of_air_released = 0.1

/datum/emote/living/burp/proc/get_sound_gs13()
	return pick('modular_gs/sound/voice/burp1.ogg')

/datum/emote/living/burp/run_emote(mob/living/user, params)
	. = ..()
	var/tmp_sound = get_sound_gs13()
	playsound(source = user,soundin = tmp_sound, vol = 50, vary = TRUE, extrarange = -4, volume_preference = noise_pref)

	var/mob/living/carbon/carbon_user = user
	carbon_user.reduce_fullness(rand(reduction_min,reduction_max))
	release_air(user)

/datum/emote/living/burp/proc/release_air(mob/living/user)
	if (!iscarbon(user))
		return

	// don't do this shit if we were made to breathe manually
	if (user.GetComponent(/datum/component/manual_breathing))
		return

	if (!user.client?.prefs?.read_preference(/datum/preference/toggle/inflation))
		return

	var/mob/living/carbon/deflatee = user
	var/datum/gas_mixture/air = deflatee.air

	var/moles_to_release = air.total_moles() * percentage_of_air_released

	var/datum/gas_mixture/release = air.remove(moles_to_release)

	var/released_pressure = release.return_pressure()

	if (released_pressure > 2 * ONE_ATMOSPHERE)
		deflatee.newtonian_move(dir2angle(turn(deflatee.dir, 180)))

	if (!isopenturf(deflatee.loc))
		return

	deflatee.loc.assume_air(release)

/datum/emote/living/burp/fart //Butt burp.
	key = "fart"
	key_third_person = "farts"
	message = "farts."
	emote_type = EMOTE_AUDIBLE //because you cant see a fart
	noise_pref = /datum/preference/numeric/volume/farting_noises

/datum/emote/living/burp/fart/get_sound_gs13()
	return pick('modular_gs/sound/voice/fart1.ogg', 'modular_gs/sound/voice/fart2.ogg',
				'modular_gs/sound/voice/fart3.ogg', 'modular_gs/sound/voice/fart4.ogg')

/datum/emote/living/burp/fart/run_emote(mob/living/user, params)
	. = ..()

	var/obj/item/book/bible/b = locate(/obj/item/book/bible) in get_turf(user) //Biblefart
	if(b)//Devine Retribution
		var/mob/living/heretic = user //Heresy.
		heretic.visible_message(
		"<span class='danger'>\The [heretic] farts on \the [b], causing a violent, otherworldly ripple to echo \
		outwards before they explode in a gorey mess of divine retribution!</span>",
		"<span class='userdanger'>You feel a deep sense of dread as you release pressure from your rear over \the [b], \
		immediately realizing your mistake as Divine Retribution rends your form into a gorey mess.</span>")
		heretic.emote("scream")
		message_admins("[ADMIN_LOOKUPFLW(heretic)] farted on a bible at [ADMIN_VERBOSEJMP(heretic)] and was gibbed.")
		log_game("[key_name(heretic)] farted on a bible at [AREACOORD(heretic)] and was gibbed")
		heretic.gib(DROP_ALL_REMAINS)
		return  //Gassy is dead

/datum/emote/living/burp/belch
	key = "belch"
	key_third_person = "belches loudly"
	message = "belches."
	//god hates me for this -Metha
	reduction_min = 60
	reduction_max = 80
	percentage_of_air_released = 0.3

/datum/emote/living/burp/belch/get_sound_gs13()
	return pick('modular_gs/sound/voice/belch1.ogg', 'modular_gs/sound/voice/belch2.ogg',
				'modular_gs/sound/voice/belch3.ogg', 'modular_gs/sound/voice/belch4.ogg',
				'modular_gs/sound/voice/belch5.ogg', 'modular_gs/sound/voice/belch6.ogg',
				'modular_gs/sound/voice/belch7.ogg', 'modular_gs/sound/voice/belch8.ogg',
				'modular_gs/sound/voice/belch9.ogg', 'modular_gs/sound/voice/belch10.ogg',
				'modular_gs/sound/voice/belch11.ogg', 'modular_gs/sound/voice/belch12.ogg',
				'modular_gs/sound/voice/belch13.ogg', 'modular_gs/sound/voice/belch14.ogg',
				'modular_gs/sound/voice/belch15.ogg', 'modular_gs/sound/voice/belch16.ogg')

/datum/emote/living/burp/fart/brap
	key = "brap"
	key_third_person = "braps"
	message = "braps."
	reduction_min = 60
	reduction_max = 80


/datum/emote/living/burp/fart/brap/get_sound_gs13()
	return pick('modular_gs/sound/voice/brap1.ogg', 'modular_gs/sound/voice/brap2.ogg',
				'modular_gs/sound/voice/brap3.ogg', 'modular_gs/sound/voice/brap4.ogg',
				'modular_gs/sound/voice/brap5.ogg', 'modular_gs/sound/voice/brap6.ogg',
				'modular_gs/sound/voice/brap7.ogg', 'modular_gs/sound/voice/brap8.ogg')

/datum/emote/living/burp/fart/brap/select_message_type(mob/living/user)
	return pick("farts loudly!", "cuts a fat one!", "rips absolute ass!")

/*/datum/emote/living/burp/fart/goon // Fart but it's funny !
	key = "goonfart"
	key_third_person = "goonfarts"
	noise_type = 'modular_gs/sound/voice/farts/fart4.ogg'

//Shhh... It's a secret! Don't tell or I'll steal your legs
/datum/emote/living/burunyu
	key = "burunyu"
	key_third_person = "burunyues"
	message = "emits a strange feline sound"
	emote_type = EMOTE_AUDIBLE
	sound = 'modular_gs/sound/voice/funnycat.ogg'*/

/datum/emote/living/oink
	key = "oink"
	key_third_person = "oinks"
	message = "oinks!"
	emote_type = EMOTE_AUDIBLE
	vary = TRUE
	sound = SFX_PIG_OINK

/datum/emote/living/bellyrub
	key = "bellyrub"
	key_third_person = "bellyrubs"
	message = "rubs their belly"
	emote_type  = EMOTE_VISIBLE

/datum/emote/living/bellyrub/run_emote(mob/living/user, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/carbon/carbon_user = user
	carbon_user.reduce_fullness(rand(4,16), FALSE)

/datum/emote/living/burp/belch/bubble
	key = "bubelch"

/datum/emote/living/burp/belch/bubble/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	if(!ishuman(user))
		return
	var/image/emote_animation = image('modular_gs/icons/mob/human/emote_visuals.dmi', user, "bubblebelch")
	flick_overlay_global(emote_animation, GLOB.clients, 2.0 SECONDS)

/datum/emote/living/mufmoan
	key = "mufmoan"
	key_third_person = "mufmoans"
	message = "makes a muffled moan."

/datum/emote/living/mufmoan/get_sound(mob/living/user)
	return pick('modular_skyrat/modules/modular_items/lewd_items/sounds/under_moan_f1.ogg',
				'modular_skyrat/modules/modular_items/lewd_items/sounds/under_moan_f2.ogg',
				'modular_skyrat/modules/modular_items/lewd_items/sounds/under_moan_f3.ogg',
				'modular_skyrat/modules/modular_items/lewd_items/sounds/under_moan_f4.ogg')

/datum/emote/living/creak
	key = "creak"
	key_third_person = "creaks"
	message = "'s body creaks."

/datum/emote/living/creak/get_sound(mob/living/user)
	return pick('modular_gs/sound/effects/inflation/creaking/Creak1.ogg',
				'modular_gs/sound/effects/inflation/creaking/Creak2.ogg',
				'modular_gs/sound/effects/inflation/creaking/Creak3.ogg',
				'modular_gs/sound/effects/inflation/creaking/Creak4.ogg')

/datum/emote/living/inhale/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if (!iscarbon(user))
		return

	// don't do this shit if we were made to breathe manually
	if (user.GetComponent(/datum/component/manual_breathing))
		return

	if (!user.client?.prefs?.read_preference(/datum/preference/toggle/inflation))
		return

	var/mob/living/carbon/inflatee = user

	var/datum/gas_mixture/breath = inflatee.get_breath_from_internal(STOMACH_VOLUME)

	if(isnull(breath)) //in case of 0 pressure internals
		if(isobj(inflatee.loc)) //Breathe from loc as object
			var/obj/loc_as_obj = inflatee.loc
			breath = loc_as_obj.handle_internal_lifeform(src, STOMACH_VOLUME)
		else if(isturf(inflatee.loc)) //Breathe from loc as turf
			var/breath_moles = 0
			var/datum/gas_mixture/environment = inflatee.loc.return_air()
			if(environment)
				breath_moles = environment.total_moles() * INHALE_PERCENTAGE
			breath = inflatee.loc.remove_air(breath_moles)
	else //Breathe from loc as obj again
		if(isobj(inflatee.loc))
			var/obj/loc_as_obj = inflatee.loc
			loc_as_obj.handle_internal_lifeform(src,0)
	
	inflatee.air.merge(breath)

/datum/emote/living/exhale/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if (!iscarbon(user))
		return

	// don't do this shit if we were made to breathe manually
	if (user.GetComponent(/datum/component/manual_breathing))
		return

	if (!user.client?.prefs?.read_preference(/datum/preference/toggle/inflation))
		return

	var/mob/living/carbon/deflatee = user
	var/datum/gas_mixture/air = deflatee.air

	var/moles_to_release = ONE_ATMOSPHERE * STOMACH_VOLUME / (R_IDEAL_GAS_EQUATION * air.return_temperature())

	var/datum/gas_mixture/release = air.remove(moles_to_release)

	deflatee.loc.assume_air(release)

// it's a kiss, but not really related to the kiss, It's inflation thing, you see
/datum/emote/living/puff_kiss
	key = "puffkiss"
	key_third_person = null
	cooldown = 3 SECONDS

/datum/emote/living/puff_kiss/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	var/kiss_type = /obj/item/hand_item/kisser/inflation

	var/obj/item/kiss_blower = new kiss_type(user)
	if(user.put_in_hands(kiss_blower))
		to_chat(user, span_notice("You ready your kiss-blowing hand."))
		return

	qdel(kiss_blower)
	to_chat(user, span_warning("You're incapable of blowing a kiss in your current state."))
