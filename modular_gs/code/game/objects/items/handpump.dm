#define MIN_PUMP_SLOW 1
#define MAX_PUMP_SLOW 4
#define PUMP_SLOW_RANGE (MAX_PUMP_SLOW - MIN_PUMP_SLOW)
#define MAX_MIN_PRESSURE_DIFF (VOLUME_PUMP_MAX_OUTPUT_PRESSURE - PUMP_MAX_PRESSURE)

/obj/item/handpump
	name = "handpump"
	desc = "You use this to pump things with the power of your hands."
	icon = 'modular_gs/icons/obj/items/devices.dmi'
	icon_state = "handpump"
	custom_materials = list(
		/datum/material/iron = SMALL_MATERIAL_AMOUNT,
		/datum/material/plastic = 3 * SMALL_MATERIAL_AMOUNT
		)

/obj/item/handpump/attack_self(mob/user, modifiers)
	. = ..()

	if (!iscarbon(user))
		return

	if(!isopenturf(user.loc))
		balloon_alert(user, "not on an open turf!")
		return

	user.visible_message(
		span_notice("[user] plugs [src] into [user.p_themselves()] and begins pumping..."),
		span_notice("You plug yourself into [src] and begin pumping..."))
	pump_air(user, user)

/obj/item/handpump/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if (!iscarbon(interacting_with))
		return

	if(!isopenturf(user.loc))
		balloon_alert(user, "not on an open turf!")
		return

	user.visible_message(
		span_warning("[user] plugs [src] into [interacting_with]..."),
		span_notice("You plug [src] into [interacting_with]...")
		)
	if (do_after(user, 1.5 SECONDS))
		user.visible_message(
			span_warning("[user] begins pumping..."),
			span_notice("You begin pumping...")
		)
		pump_air(user, interacting_with)

/// handles the progress bar and pumping. User and target can be the same thing.
/obj/item/handpump/proc/pump_air(mob/living/user, mob/living/carbon/carbon_target)
	if (!carbon_target.client?.prefs?.read_preference(/datum/preference/toggle/inflation))
		return

	var/pressure = carbon_target.air.return_pressure()
	icon_state = "handpump-pumping"
	update_icon_state()
	while(do_after(user, calculate_pumping_slowdown(pressure) SECONDS, target = user))
		var/breath_moles = 0
		var/datum/gas_mixture/environment = carbon_target.loc.return_air()
		if(environment)
			breath_moles = environment.total_moles() * INHALE_PERCENTAGE
		var/datum/gas_mixture/pumped = carbon_target.loc.remove_air(breath_moles)
		carbon_target.air.merge(pumped)
		pressure = carbon_target.air.return_pressure()

	icon_state = "handpump"
	update_icon_state()

/obj/item/handpump/proc/calculate_pumping_slowdown(pressure)
	if (pressure <= PUMP_MAX_PRESSURE)
		return MIN_PUMP_SLOW
	if (pressure >= VOLUME_PUMP_MAX_OUTPUT_PRESSURE)
		return MAX_PUMP_SLOW
	
	// linear function. Will equal to `MIN_PUMP_SLOW` at `PUMP_MAX_PRESSURE`. Will equal to `MAX_PUMP_SLOW` at `VOLUME_PUMP_MAX_OUTPUT_PRESSURE`.
	// Specifically, the output of this function will look like this:
	/*
	-------------------------|
	.|                       |
	Y|             /---------|
	.|            /          |
	.|           /           |
	.|          /            |
	.|         /             |
	X|--------/              |
	.|                       |
	----------Z----M---------|
	The X axis represents the person inside the person
	The Y axis represents the multiplicative slowdown for pumping (2 means it takes twice as long, 4 means it takes 4 times as long etc)
	where:
	X = MIN_PUMP_SLOW
	Y = MAX_PUMP_SLOW
	Z = PUMP_MAX_PRESSURE
	M = VOLUME_PUMP_MAX_OUTPUT_PRESSURE
	*/
	return ((PUMP_SLOW_RANGE) * (pressure - MIN_PUMP_SLOW) / (MAX_MIN_PRESSURE_DIFF)) + MIN_PUMP_SLOW

#undef MIN_PUMP_SLOW
#undef MAX_PUMP_SLOW
#undef PUMP_SLOW_RANGE
#undef MAX_MIN_PRESSURE_DIFF
