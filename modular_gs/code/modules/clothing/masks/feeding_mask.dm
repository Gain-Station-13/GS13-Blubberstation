/// Handcuffs for your mouth. You have to resist out of it, anyone else can just take it off.
/// Locking you to feeding tubes is handled in feeding_tube_lock.dm
/obj/item/clothing/mask/feeding_mask
	name = "locking feeding mask"
	desc = "A heavy rubber mask with a hose fitting and a set of straps that lock behind the head. Any feeding tube plugged into it stays plugged in until somebody else decides you've had enough."
	icon = 'modular_gs/icons/obj/clothing/feeding_mask.dmi'
	worn_icon = 'modular_gs/icons/mob/clothing/feeding_mask.dmi'
	worn_icon_muzzled = 'modular_gs/icons/mob/clothing/feeding_mask_muzzled.dmi'
	icon_state = "feeding_mask"
	inhand_icon_state = "gas_alt"
	supports_variations_flags = CLOTHING_SNOUTED_VARIATION
	flags_cover = MASKCOVERSMOUTH
	w_class = WEIGHT_CLASS_SMALL
	breakouttime = 1 MINUTES
	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT, /datum/material/plastic = SHEET_MATERIAL_AMOUNT * 2)
	custom_price = PAYCHECK_CREW * 2

/obj/item/clothing/mask/feeding_mask/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/muffles_speech)

/obj/item/clothing/mask/feeding_mask/examine(mob/user)
	. = ..()
	. += span_notice("Use it on someone while not in combat mode to strap it onto their face.")
	. += span_notice("The wearer can't take it off without resisting, nor disconnect themselves from feeding tubes.")

/// TRUE if user is the one wearing it, and tells them so
/obj/item/clothing/mask/feeding_mask/proc/locked_for(mob/user)
	if(user?.get_item_by_slot(ITEM_SLOT_MASK) != src)
		return FALSE
	to_chat(user, span_warning("[src] is locked! You'll need help taking it off, or you can try to resist out of it."))
	return TRUE

/obj/item/clothing/mask/feeding_mask/can_mob_unequip(mob/user)
	if(locked_for(user))
		return FALSE
	return ..()

/obj/item/clothing/mask/feeding_mask/mouse_drop_dragged(atom/over_object, mob/user)
	if(locked_for(user))
		return
	return ..()

/obj/item/clothing/mask/feeding_mask/attack(mob/living/target, mob/living/user, list/modifiers, list/attack_modifiers)
	if(user.combat_mode || !iscarbon(target))
		return ..()

	if(!can_strap_onto(target, user))
		return TRUE

	target.visible_message(
		span_danger("[user] is trying to strap [src] onto [target == user ? "[user.p_their()] own" : "[target]'s"] face!"),
		span_userdanger("[target == user ? "You start" : "[user] is trying to"] strap [src] onto your face!"),
	)
	log_combat(user, target, "attempted to strap a feeding mask onto")
	if(!do_after(user, equip_delay_other, target) || !can_strap_onto(target, user))
		return TRUE
	if(!user.temporarilyRemoveItemFromInventory(src))
		return TRUE

	target.equip_to_slot(src, ITEM_SLOT_MASK)
	playsound(target, 'sound/items/handcuff_finish.ogg', 30, TRUE, -2)
	target.visible_message(
		span_danger("[src] locks around [target]'s head."),
		span_userdanger("[src] locks around your head!"),
	)
	log_combat(user, target, "strapped a feeding mask onto")
	return TRUE

/// Whether the mask fits on target. Tells user why if it doesn't
/obj/item/clothing/mask/feeding_mask/proc/can_strap_onto(mob/living/carbon/target, mob/living/user)
	if(target.is_mouth_covered(ITEM_SLOT_HEAD))
		target.balloon_alert(user, "mouth is covered!")
		return FALSE
	if(!mob_can_equip(target, ITEM_SLOT_MASK, disable_warning = TRUE, bypass_equip_delay_self = TRUE))
		target.balloon_alert(user, "can't wear this!")
		return FALSE
	return TRUE

// Lets you resist out of masks with a breakouttime, same as straightjackets
/mob/living/carbon/human/get_all_attached_restraints()
	. = ..()
	if(wear_mask?.breakouttime)
		. += wear_mask
