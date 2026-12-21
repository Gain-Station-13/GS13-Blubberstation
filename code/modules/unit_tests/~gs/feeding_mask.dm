/// Base type for the feeding mask tests
/datum/unit_test/feeding_mask
	abstract_type = /datum/unit_test/feeding_mask
	/// Whoever has the mask on
	var/mob/living/carbon/human/consistent/wearer
	/// The mask they're wearing
	var/obj/item/clothing/mask/feeding_mask/mask

/// Spawns the wearer and puts the mask on them
/datum/unit_test/feeding_mask/proc/setup_wearer()
	wearer = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	mask = allocate(__IMPLIED_TYPE__)
	wearer.equip_to_slot(mask, ITEM_SLOT_MASK)
	TEST_ASSERT_EQUAL(wearer.wear_mask, mask, "The feeding mask could not be equipped")

/// Hooks the wearer up without the do_after
/datum/unit_test/feeding_mask/proc/connect(obj/machinery/iv_drip/machine)
	machine.attachment = new /datum/iv_drip_attachment(machine, wearer)

/// Makes the wearer walk a few steps
/datum/unit_test/feeding_mask/proc/walk_wearer(direction, steps)
	for(var/i in 1 to steps)
		wearer.Move(get_step(wearer, direction), direction)

/// Whether the hose between the machine and the wearer can be seen
/datum/unit_test/feeding_mask/proc/hose_visible(obj/machinery/iv_drip/machine)
	for(var/obj/effect/ebeam/segment in range(machine.tube_range, machine))
		if(segment.owner?.origin == machine && segment.owner.target == wearer)
			return TRUE
	return FALSE

/// You can't take the mask off yourself, but you can resist out of it
/datum/unit_test/feeding_mask/restraint

/datum/unit_test/feeding_mask/restraint/Run()
	setup_wearer()
	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__)

	TEST_ASSERT(wearer.is_mouth_covered(), "The feeding mask does not cover the mouth")
	TEST_ASSERT(!mask.can_mob_unequip(wearer), "The wearer can take off the feeding mask")
	TEST_ASSERT(mask.canStrip(helper, wearer), "Other people can't strip the feeding mask")
	TEST_ASSERT(!HAS_TRAIT(wearer, TRAIT_RESTRAINED), "The feeding mask restrains the hands of the wearer")
	TEST_ASSERT_EQUAL(wearer.get_attached_restraint(), mask, "The feeding mask can't be resisted out of")
	wearer.clear_cuffs(mask)
	TEST_ASSERT_NULL(wearer.wear_mask, "Resisting did not take the feeding mask off")

/// Loose tubes follow the wearer, who can't unhook themselves
/datum/unit_test/feeding_mask/loose_tube

/datum/unit_test/feeding_mask/loose_tube/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	connect(tube)
	var/turf/start = get_turf(wearer)

	walk_wearer(EAST, 3)
	TEST_ASSERT_EQUAL(get_dist(start, wearer), 3, "The wearer could not drag a loose feeding tube along")
	TEST_ASSERT(get_dist(tube, wearer) <= 1, "The loose feeding tube did not follow the wearer")
	tube.process(1)
	TEST_ASSERT_NOTNULL(tube.attachment, "The loose feeding tube disconnected from the wearer")

	// Wearer can't touch it
	var/old_rate = tube.transfer_rate
	click_wrapper(wearer, tube)
	TEST_ASSERT_NOTNULL(tube.attachment, "The wearer could disconnect themselves by clicking the feeding tube")
	click_wrapper(wearer, tube, list(LEFT_CLICK = 1, ALT_CLICK = 1, BUTTON = LEFT_CLICK))
	TEST_ASSERT_EQUAL(tube.transfer_rate, old_rate, "The wearer could change the flow rate")
	TEST_ASSERT(SEND_SIGNAL(tube, COMSIG_MOUSEDROP_ONTO, wearer, wearer) & COMPONENT_CANCEL_MOUSEDROP_ONTO, "The wearer could drag the feeding tube onto themselves")
	TEST_ASSERT(tube.ui_status(wearer, GLOB.default_state) < UI_INTERACTIVE, "The wearer could use the feeding tube's menu")
	var/obj/structure/closet/closet = allocate(__IMPLIED_TYPE__, get_turf(wearer))
	wearer.forceMove(closet)
	TEST_ASSERT(tube.is_attached_in_range(), "The wearer could disconnect by hiding in a closet")
	closet.Move(get_step(closet, EAST), EAST)
	TEST_ASSERT_EQUAL(get_dist(start, closet), 4, "The closet the wearer is in could not move")
	TEST_ASSERT_EQUAL(get_dist(start, tube), 3, "The loose feeding tube did not follow the closet the wearer is in")
	wearer.forceMove(get_turf(closet))

	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__)
	tube.quick_toggle(helper)
	TEST_ASSERT_NULL(tube.attachment, "Other people can't disconnect the wearer")

	connect(tube)
	wearer.dropItemToGround(mask, force = TRUE)
	walk_wearer(WEST, 3)
	tube.process(1)
	TEST_ASSERT_NULL(tube.attachment, "Walking away without the mask did not disconnect the feeding tube")

/// Anchored tubes hold the wearer in place
/datum/unit_test/feeding_mask/anchored_machine

/datum/unit_test/feeding_mask/anchored_machine/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	tube.set_anchored(TRUE)
	connect(tube)

	walk_wearer(EAST, 3)
	TEST_ASSERT_EQUAL(get_dist(tube, wearer), 1, "The anchored feeding tube did not hold the wearer back")

	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__, get_step(wearer, EAST))
	helper.start_pulling(wearer, supress_message = TRUE)
	TEST_ASSERT_EQUAL(helper.pulling, wearer, "The helper could not pull the wearer")
	helper.Move(get_step(helper, EAST), EAST)
	TEST_ASSERT_EQUAL(get_dist(tube, wearer), 1, "The wearer could be dragged away from an anchored feeding tube")
	tube.process(1)
	TEST_ASSERT_NOTNULL(tube.attachment, "Being pulled by someone else disconnected the anchored feeding tube")

	// Teleporting still unhooks you
	wearer.forceMove(get_step(helper, NORTH))
	tube.process(1)
	TEST_ASSERT_NULL(tube.attachment, "The wearer is still connected after being teleported away")

	wearer.forceMove(get_turf(tube))
	connect(tube)
	wearer.death()
	TEST_ASSERT(!tube.is_mask_locked(), "The feeding mask still locks dead people")

/// Someone else pulling the wearer around with a loose tube
/datum/unit_test/feeding_mask/pulled_by_others

/datum/unit_test/feeding_mask/pulled_by_others/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	connect(tube)
	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__, get_step(wearer, EAST))
	helper.start_pulling(wearer, supress_message = TRUE)

	for(var/direction in list(EAST, EAST, NORTHEAST, NORTH, NORTHWEST, WEST, SOUTHWEST, SOUTH, SOUTHEAST, NORTH, NORTH))
		helper.Move(get_step(helper, direction), direction)
		tube.process(1)
		TEST_ASSERT_EQUAL(helper.pulling, wearer, "The helper lost their grip on the wearer after moving [dir2text(direction)]")
		TEST_ASSERT_NOTNULL(tube.attachment, "Being pulled [dir2text(direction)] by someone else disconnected the wearer")

	// Swap places with the wearer
	helper.Move(get_step(helper, SOUTH), SOUTH)
	tube.process(1)
	TEST_ASSERT_NOTNULL(tube.attachment, "Swapping places with someone else disconnected the wearer")

/// The automated feeder has a longer hose
/datum/unit_test/feeding_mask/plumbing_feeder

/datum/unit_test/feeding_mask/plumbing_feeder/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/gs13/plumbing_feeder/feeder = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	feeder.set_anchored(TRUE)
	connect(feeder)
	walk_wearer(EAST, 4)
	TEST_ASSERT_EQUAL(get_dist(feeder, wearer), 3, "The automated feeder did not hold the wearer at the end of its hose")

/// Unwrenching the feeder stops the food, not the range check
/datum/unit_test/feeding_mask/unwrenched_feeder

/datum/unit_test/feeding_mask/unwrenched_feeder/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/gs13/plumbing_feeder/feeder = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__)
	var/obj/item/wrench/wrench = allocate(__IMPLIED_TYPE__)
	wrench.toolspeed = 0
	helper.put_in_active_hand(wrench)
	feeder.set_anchored(TRUE)
	connect(feeder)
	feeder.begin_processing()
	feeder.reagents.add_reagent(/datum/reagent/water, 50)

	feeder.wrench_act(helper, wrench)
	TEST_ASSERT(!feeder.anchored, "The feeder could not be unwrenched")
	TEST_ASSERT(feeder.datum_flags & DF_ISPROCESSING, "Unwrenching the feeder stopped it from checking its range")
	feeder.process(1)
	TEST_ASSERT_EQUAL(feeder.reagents.total_volume, 50, "The feeder kept feeding after being unwrenched")
	wearer.forceMove(locate(feeder.x + 4, feeder.y, feeder.z))
	feeder.process(1)
	TEST_ASSERT_NULL(feeder.attachment, "The unwrenched feeder did not disconnect a wearer that was teleported away")

/// The mask doesn't do anything with milkers
/datum/unit_test/feeding_mask/milker

/datum/unit_test/feeding_mask/milker/Run()
	setup_wearer()
	var/obj/machinery/iv_drip/gs13/plumbing_milker/milker = allocate(__IMPLIED_TYPE__, run_loc_floor_bottom_left)
	connect(milker)
	TEST_ASSERT(!milker.is_mask_locked(), "The feeding mask locks the wearer to the milker")
	TEST_ASSERT(!milker.mask_blocks_user(wearer), "The wearer can't disconnect themselves from the milker")

/// Dragging the tube drags the wearer too
/datum/unit_test/feeding_mask/dragging_the_machine

/datum/unit_test/feeding_mask/dragging_the_machine/Run()
	setup_wearer()
	var/turf/start = get_turf(wearer)
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, get_step(start, EAST))
	connect(tube)
	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__, get_step(tube, EAST))
	helper.start_pulling(tube, supress_message = TRUE)
	TEST_ASSERT_EQUAL(helper.pulling, tube, "The helper could not pull the feeding tube")

	// Room is 5x5, keep it short
	for(var/i in 1 to 2)
		helper.Move(get_step(helper, EAST), EAST)
		tube.process(1)
		TEST_ASSERT_EQUAL(helper.pulling, tube, "The helper lost their grip on the feeding tube after [i] steps")
		TEST_ASSERT(get_dist(tube, wearer) <= tube.tube_range, "Dragging the feeding tube did not drag the wearer along after [i] steps")
		TEST_ASSERT_NOTNULL(tube.attachment, "Dragging the feeding tube disconnected the wearer after [i] steps")
	TEST_ASSERT_EQUAL(get_dist(start, wearer), 2, "The wearer was not dragged along with the feeding tube")

	// Wearer stuck on an anchored bed, machine shouldn't budge
	var/obj/structure/bed/bed = allocate(__IMPLIED_TYPE__, get_turf(wearer))
	bed.set_anchored(TRUE)
	TEST_ASSERT(bed.buckle_mob(wearer, force = TRUE), "The wearer could not be buckled to the bed")
	var/turf/bed_turf = get_turf(bed)
	for(var/i in 1 to 3)
		helper.Move(get_step(helper, NORTH), NORTH)
	TEST_ASSERT_EQUAL(get_turf(wearer), bed_turf, "The wearer was dragged off an anchored bed")
	TEST_ASSERT(get_dist(tube, wearer) <= tube.tube_range, "The feeding tube could be dragged away from a wearer that can't move")
	tube.process(1)
	TEST_ASSERT_NOTNULL(tube.attachment, "Dragging the feeding tube away from a buckled wearer disconnected them")
	bed.unbuckle_mob(wearer, force = TRUE)

	wearer.dropItemToGround(mask, force = TRUE)
	tube.forceMove(get_step(wearer, NORTH))
	helper.forceMove(get_step(tube, NORTH))
	helper.start_pulling(tube, supress_message = TRUE)
	var/turf/unmasked_start = get_turf(wearer)
	helper.Move(get_step(helper, NORTH), NORTH)
	helper.Move(get_step(helper, NORTH), NORTH)
	TEST_ASSERT_EQUAL(get_turf(wearer), unmasked_start, "People without the mask get dragged along with the feeding tube")
	tube.process(1)
	TEST_ASSERT_NULL(tube.attachment, "Dragging the feeding tube away without the mask did not disconnect the wearer")

/// Base type for the tests that need more than one floor
/datum/unit_test/feeding_mask/floors
	abstract_type = /datum/unit_test/feeding_mask/floors
	/// Bottom and top floor
	var/static/list/datum/space_level/floors
	/// Space areas have no gravity, so we need our own
	var/static/area/floors_area
	/// Bottom floor, right before the stairs
	var/turf/bottom_turf
	/// Stairs go up to the east
	var/turf/stairs_turf
	/// Top floor, where the stairs leave you
	var/turf/top_turf

/// Builds two rooms joined by stairs and puts the wearer on the stairs
/datum/unit_test/feeding_mask/floors/proc/setup_floors()
	if(isnull(floors))
		floors = list(
			SSmapping.add_new_zlevel("Feeding mask bottom floor", list(ZTRAIT_UP = TRUE)),
			SSmapping.add_new_zlevel("Feeding mask top floor", list(ZTRAIT_DOWN = TRUE)),
		)
		floors_area = new /area/misc/testroom/gateway_room()
	var/center_x = round(world.maxx / 2)
	var/center_y = round(world.maxy / 2)
	for(var/datum/space_level/level as anything in floors)
		var/list/turf/room = block(center_x - 3, center_y - 3, level.z_value, center_x + 3, center_y + 3, level.z_value)
		var/list/turf/room_and_walls = block(center_x - 4, center_y - 4, level.z_value, center_x + 4, center_y + 4, level.z_value)
		for(var/turf/wall_turf as anything in room_and_walls - room)
			wall_turf.ChangeTurf(/turf/closed/indestructible)
		for(var/turf/room_turf as anything in room)
			room_turf.change_area(room_turf.loc, floors_area)
			room_turf.ChangeTurf(/turf/open/floor/iron)

	stairs_turf = locate(center_x, center_y, floors[1].z_value)
	bottom_turf = get_step(stairs_turf, WEST)
	top_turf = get_step_multiz(stairs_turf, EAST|UP)
	var/turf/above_stairs = get_step_multiz(stairs_turf, UP)
	above_stairs.ChangeTurf(/turf/open/openspace)
	var/obj/structure/stairs/east/stairs = allocate(__IMPLIED_TYPE__, stairs_turf)
	TEST_ASSERT(stairs.isTerminator(), "The stairs do not lead anywhere")

	setup_wearer()
	wearer.forceMove(stairs_turf)

/// Loose tubes take the stairs with the wearer
/datum/unit_test/feeding_mask/floors/loose_tube

/datum/unit_test/feeding_mask/floors/loose_tube/Run()
	setup_floors()
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, bottom_turf)
	connect(tube)

	for(var/pulling in list(FALSE, TRUE))
		var/how = pulling ? "while being pulled" : "by itself"
		if(pulling)
			tube.forceMove(bottom_turf)
			wearer.start_pulling(tube, supress_message = TRUE)
			TEST_ASSERT_EQUAL(wearer.pulling, tube, "The wearer could not pull the feeding tube")
		walk_wearer(EAST, 1)
		TEST_ASSERT_EQUAL(get_turf(wearer), top_turf, "The wearer could not go upstairs with a loose feeding tube")
		TEST_ASSERT(tube.is_attached_in_range(), "The loose feeding tube did not go upstairs [how]")

		if(pulling)
			wearer.start_pulling(tube, supress_message = TRUE)
		walk_wearer(WEST, 1)
		TEST_ASSERT_EQUAL(get_turf(wearer), stairs_turf, "The wearer could not go downstairs with a loose feeding tube")
		TEST_ASSERT(tube.is_attached_in_range(), "The loose feeding tube did not go downstairs [how]")
		tube.process(1)
		TEST_ASSERT_NOTNULL(tube.attachment, "The loose feeding tube disconnected on the stairs [how]")
		wearer.stop_pulling()
		walk_wearer(WEST, 1)
		TEST_ASSERT(hose_visible(tube), "The hose disappeared after taking the stairs [how]")
		wearer.forceMove(stairs_turf)

	// Teleporting to another floor still unhooks you
	wearer.stop_pulling()
	wearer.forceMove(top_turf)
	tube.process(1)
	TEST_ASSERT_NULL(tube.attachment, "The wearer is still connected after being teleported to another floor")

/// Anchored machines don't let the wearer change floors
/datum/unit_test/feeding_mask/floors/anchored_machine

/datum/unit_test/feeding_mask/floors/anchored_machine/Run()
	setup_floors()
	var/obj/machinery/iv_drip/gs13/plumbing_feeder/feeder = allocate(__IMPLIED_TYPE__, bottom_turf)
	feeder.set_anchored(TRUE)
	connect(feeder)

	walk_wearer(EAST, 1)
	TEST_ASSERT_EQUAL(get_turf(wearer), stairs_turf, "The wearer could go upstairs while connected to an anchored machine")

	var/obj/structure/chair/office/chair = allocate(__IMPLIED_TYPE__, stairs_turf)
	TEST_ASSERT(chair.buckle_mob(wearer, force = TRUE), "The wearer could not be buckled to the chair")
	chair.Move(get_step(chair, EAST), EAST)
	TEST_ASSERT_EQUAL(get_turf(wearer), stairs_turf, "The wearer could be taken upstairs on a chair while connected to an anchored machine")
	chair.unbuckle_mob(wearer, force = TRUE)

	var/obj/structure/ladder/top_ladder = allocate(__IMPLIED_TYPE__, top_turf)
	var/obj/structure/ladder/bottom_ladder = allocate(__IMPLIED_TYPE__, get_step(stairs_turf, NORTH), top_ladder)
	bottom_ladder.travel(wearer, TRUE)
	TEST_ASSERT_EQUAL(get_turf(wearer), stairs_turf, "The wearer could use a ladder while connected to an anchored machine")

	feeder.forceMove(get_step(top_turf, EAST))
	wearer.forceMove(top_turf)
	walk_wearer(WEST, 1)
	TEST_ASSERT_EQUAL(get_turf(wearer), top_turf, "The wearer could go downstairs while connected to an anchored machine")
	feeder.process(1)
	TEST_ASSERT_NOTNULL(feeder.attachment, "The stairs disconnected the anchored machine")

	wearer.dropItemToGround(mask, force = TRUE)
	walk_wearer(WEST, 1)
	TEST_ASSERT_EQUAL(get_turf(wearer), stairs_turf, "People without the mask can't go downstairs while connected")
	feeder.process(1)
	TEST_ASSERT_NULL(feeder.attachment, "People without the mask stay connected to a machine on another floor")

/// Pulling the tube upstairs brings the wearer along
/datum/unit_test/feeding_mask/floors/dragging_the_machine

/datum/unit_test/feeding_mask/floors/dragging_the_machine/Run()
	setup_floors()
	wearer.forceMove(get_step(bottom_turf, WEST))
	var/obj/machinery/iv_drip/feeding_tube/tube = allocate(__IMPLIED_TYPE__, bottom_turf)
	connect(tube)
	var/mob/living/carbon/human/consistent/helper = allocate(__IMPLIED_TYPE__, stairs_turf)
	helper.start_pulling(tube, supress_message = TRUE)
	TEST_ASSERT_EQUAL(helper.pulling, tube, "The helper could not pull the feeding tube")

	// Pulled things stop on the bottom step, and only go up on the next step
	helper.Move(get_step(helper, EAST), EAST)
	TEST_ASSERT_EQUAL(get_turf(helper), top_turf, "The helper could not go upstairs while pulling the feeding tube")
	TEST_ASSERT_EQUAL(get_turf(tube), stairs_turf, "The feeding tube was not pulled onto the stairs")
	TEST_ASSERT_EQUAL(get_turf(wearer), bottom_turf, "Pulling the feeding tube onto the stairs did not drag the wearer along")
	helper.Move(get_step(helper, EAST), EAST)
	TEST_ASSERT_EQUAL(tube.z, top_turf.z, "The feeding tube was not pulled upstairs")
	TEST_ASSERT_EQUAL(wearer.z, top_turf.z, "Pulling the feeding tube upstairs did not drag the wearer along")
	tube.process(1)
	TEST_ASSERT_NOTNULL(tube.attachment, "Pulling the feeding tube upstairs disconnected the wearer")
