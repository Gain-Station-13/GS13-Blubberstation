/// it was revealed to me in a dream.

// borrowed from modular_gs/code/modules/mob/living/bursting.dm
#define BURSTING_SOUND_VOLUME 45 ///Sound volume for all the sounds
#define BURSTING_FAT_SLOSH_SOUNDS list(\
	'modular_gs/sound/effects/inflation/sloshing/slosh_1.ogg',\
	'modular_gs/sound/effects/inflation/sloshing/slosh_2.ogg',\
	'modular_gs/sound/effects/inflation/sloshing/slosh_3.ogg'\
)

/datum/component/edible/RegisterWithParent()
	. = ..()
	RegisterSignal(parent, COMSIG_ITEM_PRE_ATTACK, PROC_REF(jelly_force_insert))

/datum/component/edible/UnregisterFromParent()
	. = ..()
	UnregisterSignal(parent, COMSIG_ITEM_PRE_ATTACK)

/datum/component/edible/proc/jelly_force_insert(datum/source, atom/target, mob/living/user, list/modifiers, list/attack_modifiers)
	SIGNAL_HANDLER

	if(!isliving(user))
		return NONE

	var/mob/living/feeder = user
	var/mob/living/grabbed_mob = feeder.pulling

	if(grabbed_mob != target)
		return NONE

	if(!isliving(target) || !isjellyperson(target))
		return NONE

	var/mob/living/feedee = target
	var/obj/item/clothing/exosuit = feedee.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	var/obj/item/clothing/under/jumpsuit = feedee.get_item_by_slot(ITEM_SLOT_ICLOTHING)

	if(exosuit || (jumpsuit && jumpsuit.adjusted != ALT_STYLE))
		to_chat(feeder, span_warning("[feedee] needs [feedee.p_their()] gut exposed for that!"))
		return COMPONENT_CANCEL_ATTACK_CHAIN

	to_chat(feeder, span_notice("You line the [parent] up with [feedee]'s gut, ready to push it deep!"))
	INVOKE_ASYNC(src, PROC_REF(jelly_force_insert_after), feedee, feeder, parent)

	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/edible/proc/jelly_force_insert_after(mob/living/feedee, mob/living/feeder, obj/item/used_item)
	if(!do_after(feeder, eat_time, feedee))
		return

	feeder.visible_message(
		span_notice("[feeder] shoves the last of the [used_item] into [feedee]'s gut with a satisfying jiggle, the food sinking into [feedee.p_their()] body."),
		span_notice("You shove the last of the [used_item] into [feedee]'s gut with a satisfying jiggle, feeling it sink into [feedee.p_their()] body."),
	)
	// do the fancy attack animation, cus we're like jamming it in there type shit.
	feeder.do_attack_animation(feedee, used_item = used_item)

	playsound(feedee, pick(BURSTING_FAT_SLOSH_SOUNDS), BURSTING_SOUND_VOLUME, 1, 1, 1.2, ignore_walls = FALSE, volume_preference = /datum/preference/numeric/volume/sound_digestive)
	take_whole(feedee, feeder)

/// Like TakeBite, but eats all of the food at once.
/datum/component/edible/proc/take_whole(mob/living/feedee, mob/living/feeder)
	var/atom/owner = parent

	if(!owner.reagents)
		stack_trace("[feedee] failed to eat [owner], because [owner] had no reagents.")
		return FALSE
	if(feedee.satiety > -200)
		feedee.satiety -= junkiness
	playsound(feedee.loc, 'sound/items/eatfood.ogg', rand(10,50), TRUE, volume_preference = /datum/preference/numeric/volume/sound_digestive)
	if(!owner.reagents.total_volume)
		return FALSE

	SEND_SIGNAL(feedee, COMSIG_LIVING_EAT_FOOD, owner, foodtypes)
	var/sig_return = SEND_SIGNAL(parent, COMSIG_FOOD_EATEN, feedee, feeder, bitecount, owner.reagents.total_volume)
	if(sig_return & DESTROY_FOOD)
		qdel(owner)
		return FALSE

	//Give a buff when the dish is hand-crafted and unbitten
	if(bitecount == 0)
		apply_buff(feedee)

	owner.reagents.trans_to(feedee, owner.reagents.total_volume, transferred_by = feeder, methods = INGEST)
	var/atom/movable/screen/hunger/hunger_bar = feedee.hud_used?.screen_objects[HUD_MOB_HUNGER]
	if(istype(hunger_bar))
		hunger_bar.update_hunger_bar()
	bitecount++

	checkLiked(1, feedee)
	check_materials(feedee, 1)
	On_Consume(feedee, feeder)

	after_eat?.Invoke(feedee, feeder, bitecount)

	//Invoke the feedee's stomach's after_eat callback if valid
	if(iscarbon(feedee))
		var/mob/living/carbon/carbon_feedee = feedee
		var/obj/item/organ/stomach/stomach = carbon_feedee.get_organ_slot(ORGAN_SLOT_STOMACH)
		if(istype(stomach))
			stomach.after_eat(owner)

	return TRUE

#undef BURSTING_SOUND_VOLUME
#undef BURSTING_FAT_SLOSH_SOUNDS
