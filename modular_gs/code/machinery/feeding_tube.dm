/obj/machinery/iv_drip
	/// What is the name of the thing being attached to the mob?
	var/attachment_point = "needle"
	/// Whether the feeding mask locks people to this
	var/mask_lockable = FALSE
	/// Max distance before the tube pops out
	var/tube_range = 1


/obj/machinery/iv_drip/feeding_tube
	name = "\improper Feeding tube"
	desc = "Originally meant to automatically feed cattle and farm animals, this model was repurposed for more... personal usage. Comes with a nifty portable blender"
	icon = 'modular_gs/icons/obj/feeding_tube.dmi'
	base_icon_state = "feeding_tube"
	icon_state = "feeding_tube"
	attachment_point = "tube"
	inject_only = TRUE
	alert_type = /atom/movable/screen/alert/tube_connected
	mask_lockable = TRUE

	/// What blender is currently in here?
	var/obj/item/portable_blender/our_blender
	/// What is the path of the blender we want to spawn with?
	var/default_blender_path = /obj/item/portable_blender


/obj/machinery/iv_drip/feeding_tube/Initialize(mapload)
	. = ..()
	if(ispath(default_blender_path))
		new default_blender_path(src)

/obj/machinery/iv_drip/feeding_tube/eject_beaker()
	if(!isliving(usr))
		to_chat(usr, span_warning("You can't do that!"))
		return
	if(!usr.can_perform_action(src))
		return
	if(usr.incapacitated)
		return
	if(mask_blocks_user(usr))
		return
	if(reagent_container || our_blender)
		if(attachment)
			visible_message(span_warning("[attachment?.attached_to] is detached from [src]."))
			detach_iv()

		if(istype(our_blender))
			our_blender.forceMove(drop_location())
			our_blender = null
		else
			reagent_container.forceMove(drop_location())

		reagent_container = null
		update_appearance(UPDATE_ICON)

/obj/machinery/iv_drip/feeding_tube/proc/insert_blender(obj/item/portable_blender/new_blender)
	if(reagent_container)
		eject_beaker() //Pop the old beaker out.

	if(!istype(new_blender) || !new_blender?.loaded_reagent_container)
		return FALSE

	our_blender = new_blender
	reagent_container = our_blender.loaded_reagent_container

	update_appearance(UPDATE_ICON)
	return TRUE


/obj/machinery/iv_drip/feeding_tube/toggle_mode()
	return FALSE

/obj/machinery/iv_drip/feeding_tube/process(seconds_per_tick)
	if(!attachment)
		return PROCESS_KILL

	var/atom/attached_to = attachment.attached_to

	if(!is_attached_in_range())
		visible_message(span_warning("[attached_to] is detached from [src]."))
		detach_iv()
		return PROCESS_KILL

	var/datum/reagents/drip_reagents = get_reagents()
	if(!drip_reagents)
		return PROCESS_KILL

	var/mob/living/carbon/attached_carbon = attached_to
	if(!istype(attached_carbon))
		return FALSE

	if(!transfer_rate)
		return

	var/obj/item/organ/stomach/target_stomach = attached_carbon?.get_organ_slot(ORGAN_SLOT_STOMACH)
	if(!istype(target_stomach))
		return FALSE
	// BS Collar stuff
	var/mob/living/carbon/human/human_eater = attached_carbon // human eater, not human eater.
	var/obj/item/clothing/neck/human_petcollar/locked/bluespace_collar_transmitter/bs_collar_trans = human_eater.wear_neck

	// Give reagents
	if(mode)
		if(drip_reagents.total_volume)
			if (!(istype(bs_collar_trans, /obj/item/clothing/neck/human_petcollar/locked/bluespace_collar_transmitter) && bs_collar_trans.transpose_feeding(human_eater, drip_reagents, transfer_rate * seconds_per_tick))) // Bluespace collar check
				drip_reagents.trans_to(target_stomach.reagents, transfer_rate * seconds_per_tick, show_message = FALSE) //make reagents reacts, but don't spam messages
			update_appearance(UPDATE_ICON)

/obj/machinery/iv_drip/feeding_tube/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	var/obj/item/food/inserted_food = tool
	if(istype(inserted_food) && our_blender)
		our_blender.insert_food(inserted_food, user, TRUE)
		update_appearance(UPDATE_ICON)
		return ITEM_INTERACT_BLOCKING

	var/obj/item/portable_blender/new_blender = tool
	if(istype(new_blender))
		if(our_blender)
			to_chat(user, span_warning("There is already a blender inserted!"))
		else
			if(user.transferItemToLoc(new_blender, src))
				insert_blender(new_blender)
				return ITEM_INTERACT_BLOCKING

	return ..()

//it sure is a solution.
/obj/machinery/iv_drip/feeding_tube/toggle_mode()
	return FALSE

/atom/movable/screen/alert/tube_connected
	name = "Feeding Tube Connected"
	desc = "You have a feeding tube connected to you!"
	icon_state = "food_buff_2" //Placeholder for now

// Feeding mask stuff. If you're wearing one you can't unhook yourself from the machine.
// Loose machines get dragged along with you (and the other way around), anchored ones keep you there.
// Teleporting still unhooks you, and the mask doesn't lock dead people.

/obj/machinery/iv_drip/proc/is_mask_locked()
	if(!mask_lockable || !iscarbon(attachment?.attached_to))
		return FALSE
	var/mob/living/carbon/wearer = attachment.attached_to
	return wearer.stat != DEAD && istype(wearer.get_item_by_slot(ITEM_SLOT_MASK), /obj/item/clothing/mask/feeding_mask)

/obj/machinery/iv_drip/proc/is_locked_to(mob/user)
	return !isnull(user) && attachment?.attached_to == user && is_mask_locked()

/// is_locked_to() but with a balloon alert
/obj/machinery/iv_drip/proc/mask_blocks_user(mob/user)
	if(!is_locked_to(user))
		return FALSE
	balloon_alert(user, "locked to your mask!")
	return TRUE

// Wearer can look but not touch
/obj/machinery/iv_drip/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(is_locked_to(user))
		return min(., UI_UPDATE)

/// Whether the tube still reaches whoever is hooked up. Needs an attachment
/obj/machinery/iv_drip/proc/is_attached_in_range()
	var/atom/attached_to = attachment.attached_to
	var/turf/our_turf = get_turf(src)
	var/turf/attached_turf = get_turf(attached_to)
	// get_dist() ignores floors
	if(isnull(our_turf) || isnull(attached_turf) || our_turf.z != attached_turf.z)
		return FALSE
	// Lockers and mechs only count as out of range without the mask
	if(!isturf(attached_to.loc) && !is_mask_locked())
		return FALSE
	return get_dist(our_turf, attached_turf) <= tube_range

/obj/machinery/iv_drip/proc/can_follow_wearer()
	return !anchored && isturf(loc)

/// Steps towards the wearer. Returns TRUE if we're still in range of new_turf
/obj/machinery/iv_drip/proc/follow_wearer(atom/movable/dragged_by, turf/new_turf)
	if(!can_follow_wearer())
		return FALSE
	var/turf/next_turf = get_step_towards(src, get_turf(dragged_by))
	if(isnull(next_turf))
		return FALSE
	// Let us through whatever dense thing they're inside of
	var/old_pass_flags = pass_flags
	pass_flags |= dragged_by.pass_flags_self
	Move(next_turf, get_dir(src, next_turf), dragged_by.glide_size)
	pass_flags = old_pass_flags
	return get_dist(src, new_turf) <= tube_range

/datum/iv_drip_attachment
	/// So the held back alert doesn't get spammed
	COOLDOWN_DECLARE(held_back_alert_cooldown)
	/// Set while we move things ourselves, so the handlers don't loop
	var/dragging = FALSE
	/// Where the hose goes on the machine, saved for when we have to redraw it
	var/hose_pixel_x
	var/hose_pixel_y

/// The hose deletes itself whenever its ends are on different floors, even for a moment
/datum/iv_drip_attachment/proc/on_hose_deleted(datum/beam/source)
	SIGNAL_HANDLER

	hose_pixel_x = source.override_origin_pixel_x
	hose_pixel_y = source.override_origin_pixel_y
	beam = null

/datum/iv_drip_attachment/proc/restore_hose()
	SIGNAL_HANDLER

	if(beam || !isturf(iv_drip.loc) || !isturf(attached_to.loc) || iv_drip.z != attached_to.z)
		return
	beam = iv_drip.Beam(
		attached_to,
		icon_state = "1-full",
		beam_color = COLOR_SILVER,
		layer = BELOW_MOB_LAYER,
		override_origin_pixel_x = hose_pixel_x,
		override_origin_pixel_y = hose_pixel_y,
	)
	RegisterSignal(beam, COMSIG_QDELETING, PROC_REF(on_hose_deleted))

/// What actually needs to move to move the wearer (locker, mech, chair...)
/datum/iv_drip_attachment/proc/get_attached_mover()
	var/atom/movable/mover = get_atom_on_turf(attached_to)
	if(isliving(mover))
		var/mob/living/living_mover = mover
		if(living_mover.buckled)
			mover = living_mover.buckled
	return mover

/datum/iv_drip_attachment/proc/same_floor(turf/old_turf, turf/new_turf, turf/other_end)
	if(isnull(old_turf) || isnull(new_turf) || isnull(other_end))
		return FALSE
	return old_turf.z == other_end.z && new_turf.z == other_end.z

/// Would going from old_turf to new_turf stretch the tube too far?
/datum/iv_drip_attachment/proc/pulls_tube_taut(turf/old_turf, turf/new_turf, turf/other_end)
	if(get_dist(other_end, new_turf) <= iv_drip.tube_range)
		return FALSE
	// Already out of range, process() will unhook them
	return get_dist(other_end, old_turf) <= iv_drip.tube_range

/// Did leader just change floors while follower_turf was in reach?
/datum/iv_drip_attachment/proc/took_stairs_in_reach(atom/movable/leader, turf/old_turf, turf/new_turf, turf/follower_turf)
	// Stairs, ladders and falls only. Teleports should still unhook you
	if(!leader.currently_z_moving || !(get_dir_multiz(old_turf, new_turf) & (UP|DOWN)))
		return FALSE
	return follower_turf?.z == old_turf.z && get_dist(follower_turf, old_turf) <= iv_drip.tube_range

/// Moves follower to another floor without setting off our own handlers
/datum/iv_drip_attachment/proc/z_move_along(atom/movable/follower, turf/new_turf)
	dragging = TRUE
	follower.zMove(target = new_turf, z_move_flags = ZMOVE_CHECK_PULLEDBY)
	dragging = FALSE

/datum/iv_drip_attachment/New(obj/machinery/iv_drip/iv_drip, atom/attached_to)
	. = ..()
	if(!iv_drip.mask_lockable || !iscarbon(attached_to))
		return
	RegisterSignal(beam, COMSIG_QDELETING, PROC_REF(on_hose_deleted))
	RegisterSignal(attached_to, COMSIG_MOVABLE_MOVED, PROC_REF(restore_hose))
	RegisterSignal(attached_to, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_attached_pre_move))
	RegisterSignal(attached_to, COMSIG_CAN_Z_MOVE, PROC_REF(on_attached_can_z_move))
	RegisterSignal(attached_to, COMSIG_LADDER_TRAVEL, PROC_REF(on_attached_ladder_travel))
	RegisterSignal(attached_to, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(on_attached_z_changed))
	RegisterSignal(attached_to, COMSIG_MOB_BUCKLED, PROC_REF(on_attached_buckled))
	RegisterSignal(attached_to, COMSIG_MOB_UNBUCKLED, PROC_REF(on_attached_unbuckled))
	RegisterSignal(attached_to, COMSIG_MOB_CLICKON, PROC_REF(on_attached_click))
	var/mob/living/carbon/wearer = attached_to
	if(wearer.buckled)
		on_attached_buckled(wearer, wearer.buckled)
	var/static/list/container_connections = list(
		COMSIG_MOVABLE_PRE_MOVE = PROC_REF(on_attached_pre_move),
		COMSIG_CAN_Z_MOVE = PROC_REF(on_attached_can_z_move),
	)
	AddComponent(/datum/component/connect_containers, attached_to, container_connections)
	RegisterSignal(iv_drip, COMSIG_MOVABLE_MOVED, PROC_REF(restore_hose))
	RegisterSignal(iv_drip, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_drip_pre_move))
	RegisterSignal(iv_drip, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(on_drip_z_changed))
	RegisterSignal(iv_drip, COMSIG_MOUSEDROP_ONTO, PROC_REF(on_drip_mousedrop))

/// Blocks every click on the machine except examine and pull
/datum/iv_drip_attachment/proc/on_attached_click(mob/source, atom/clicked_on, list/modifiers)
	SIGNAL_HANDLER

	if(clicked_on != iv_drip || LAZYACCESS(modifiers, SHIFT_CLICK) || LAZYACCESS(modifiers, CTRL_CLICK))
		return NONE
	if(!iv_drip.mask_blocks_user(source))
		return NONE
	return COMSIG_MOB_CANCEL_CLICKON

/datum/iv_drip_attachment/proc/on_drip_mousedrop(obj/machinery/iv_drip/source, atom/over, mob/user)
	SIGNAL_HANDLER

	if(!iv_drip.mask_blocks_user(user))
		return NONE
	return COMPONENT_CANCEL_MOUSEDROP_ONTO

/datum/iv_drip_attachment/proc/alert_held_back()
	if(!COOLDOWN_FINISHED(src, held_back_alert_cooldown))
		return
	COOLDOWN_START(src, held_back_alert_cooldown, 2 SECONDS)
	attached_to.balloon_alert(attached_to, "held back by the tube!")

/datum/iv_drip_attachment/proc/on_attached_pre_move(atom/movable/source, atom/new_location)
	SIGNAL_HANDLER

	if(dragging || !iv_drip.is_mask_locked())
		return NONE

	var/turf/old_turf = get_turf(source)
	var/turf/new_turf = get_turf(new_location)
	var/turf/drip_turf = get_turf(iv_drip)
	if(!same_floor(old_turf, new_turf, drip_turf))
		return NONE
	// Don't let them walk into a hole
	if(!iv_drip.can_follow_wearer() && source.can_z_move(DOWN, new_turf, z_move_flags = ZMOVE_FALL_FLAGS))
		alert_held_back()
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
	if(!pulls_tube_taut(old_turf, new_turf, drip_turf))
		return NONE

	dragging = TRUE
	var/kept_up = iv_drip.follow_wearer(source, new_turf)
	dragging = FALSE
	if(kept_up)
		return NONE

	alert_held_back()
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/// Anchored machines keep you on this floor
/datum/iv_drip_attachment/proc/on_attached_can_z_move(atom/movable/source, turf/start, turf/destination)
	SIGNAL_HANDLER

	if(!iv_drip.is_mask_locked() || iv_drip.can_follow_wearer())
		return NONE
	var/turf/drip_turf = get_turf(iv_drip)
	if(drip_turf?.z != start.z || get_dist(drip_turf, start) > iv_drip.tube_range)
		return NONE
	// Can't stop gravity
	if((get_dir_multiz(start, destination) & DOWN) && !(source.movement_type & (FLYING|FLOATING)) && source.has_gravity(start))
		return NONE
	alert_held_back()
	return COMPONENT_CANT_Z_MOVE

/datum/iv_drip_attachment/proc/on_attached_ladder_travel(mob/source)
	SIGNAL_HANDLER

	if(!iv_drip.is_mask_locked() || iv_drip.can_follow_wearer())
		return NONE
	alert_held_back()
	return LADDER_TRAVEL_BLOCK

/// Loose machines come with you to the new floor
/datum/iv_drip_attachment/proc/on_attached_z_changed(atom/movable/source, turf/old_turf, turf/new_turf)
	SIGNAL_HANDLER

	if(dragging || isnull(old_turf) || isnull(new_turf) || !iv_drip.is_mask_locked() || !iv_drip.can_follow_wearer())
		return
	var/atom/movable/mover = get_atom_on_turf(source)
	if(!took_stairs_in_reach(mover, old_turf, new_turf, get_turf(iv_drip)))
		return
	// Otherwise the stairs drag it back down to the bottom step
	if(mover.currently_z_moving == CURRENTLY_Z_ASCENDING)
		iv_drip.pulledby?.stop_pulling()
	z_move_along(iv_drip, new_turf)

/// Someone's dragging the machine, drag the wearer along
/datum/iv_drip_attachment/proc/on_drip_pre_move(obj/machinery/iv_drip/source, atom/new_location)
	SIGNAL_HANDLER

	if(dragging || !iv_drip.is_mask_locked())
		return NONE

	var/turf/old_turf = get_turf(source)
	var/turf/new_turf = get_turf(new_location)
	var/turf/wearer_turf = get_turf(attached_to)
	if(!same_floor(old_turf, new_turf, wearer_turf) || !pulls_tube_taut(old_turf, new_turf, wearer_turf))
		return NONE

	var/atom/movable/mover = get_attached_mover()
	if(!mover.anchored)
		var/turf/next_turf = get_step_towards(mover, new_turf)
		if(next_turf)
			dragging = TRUE
			mover.Move(next_turf, get_dir(mover, next_turf), source.glide_size)
			dragging = FALSE
	if(get_dist(new_turf, get_turf(attached_to)) <= iv_drip.tube_range)
		return NONE

	// Wearer is stuck, so the machine is too
	alert_held_back()
	if(source.pulledby)
		source.balloon_alert(source.pulledby, "the tube is caught!")
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/// Machine got taken to another floor, bring the wearer too
/datum/iv_drip_attachment/proc/on_drip_z_changed(obj/machinery/iv_drip/source, turf/old_turf, turf/new_turf)
	SIGNAL_HANDLER

	if(dragging || isnull(old_turf) || isnull(new_turf) || !iv_drip.is_mask_locked())
		return
	if(!took_stairs_in_reach(source, old_turf, new_turf, get_turf(attached_to)))
		return
	var/atom/movable/mover = get_attached_mover()
	if(mover.anchored || mover.currently_z_moving)
		return
	// Same stairs problem as above
	if(source.currently_z_moving == CURRENTLY_Z_ASCENDING)
		source.pulledby?.stop_pulling()
		mover.pulledby?.stop_pulling()
	z_move_along(mover, new_turf)

/// Chairs and vehicles are what actually take the stairs, so watch those too
/datum/iv_drip_attachment/proc/on_attached_buckled(mob/living/source, atom/movable/buckled_to)
	SIGNAL_HANDLER

	RegisterSignal(buckled_to, COMSIG_CAN_Z_MOVE, PROC_REF(on_attached_can_z_move))

/datum/iv_drip_attachment/proc/on_attached_unbuckled(mob/living/source, atom/movable/unbuckled_from)
	SIGNAL_HANDLER

	UnregisterSignal(unbuckled_from, COMSIG_CAN_Z_MOVE)
