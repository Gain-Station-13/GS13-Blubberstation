/mob/living/carbon/proc/handle_inflation()
	if (!client?.prefs?.read_preference(/datum/preference/toggle/inflation))
		return

	var/datum/gas_mixture/environment = loc.return_air()
	
	var/pressure_difference = air.return_pressure() - environment.return_pressure()
	pressure_difference = max(pressure_difference, 0)	// don't go negative
	inflation_value = pressure_difference / ONE_ATMOSPHERE
	refresh_gravity()
	var/new_inflation_stage = round(inflation_value, 1)
	if (inflation_stage == new_inflation_stage)
		SEND_SIGNAL(src, COMSIG_INFLATION_CHANGED)
		return

	inflation_stage = new_inflation_stage
	SEND_SIGNAL(src, COMSIG_INFLATION_CHANGED)

	var/obj/item/organ/genital/belly/belly = get_organ_slot(ORGAN_SLOT_BELLY)
	var/obj/item/organ/genital/breasts/breasts = get_organ_slot(ORGAN_SLOT_BREASTS)
	var/obj/item/organ/genital/butt/butt = get_organ_slot(ORGAN_SLOT_BUTT)

	var/fatness_stage = get_fatness_to_stage(fatness)
	if(belly)
		belly.update_size_from_weight(fatness_stage)
		update_body()
		if (belly.set_genital_size + fatness_stage + inflation_stage > belly.max_genital_size)
			inflation_resize()
	if (breasts)
		breasts.update_size_from_weight(fatness_stage)
		update_body()
		if (breasts.set_genital_size + fatness_stage + inflation_stage > breasts.max_genital_size)
			inflation_resize()
	if (butt)
		butt.update_size_from_weight(fatness_stage)
		update_body()
		if (butt.set_genital_size + fatness_stage + inflation_stage > butt.max_genital_size)
			inflation_resize()

/mob/living/carbon/has_gravity()
	if (inflation_value > INFLATION_STAGE_NO_GRAVITY)
		return FALSE

	return ..()

/mob/living/carbon/proc/inflation_resize()
	var/datum/component/temporary_size/existing_size_component = GetComponent(/datum/component/temporary_size)
	if (!ishuman(src))
		return FALSE

	if(isnull(existing_size_component) && !QDELETED(src))
		AddComponent(/datum/component/temporary_size/xwg)

	return TRUE
