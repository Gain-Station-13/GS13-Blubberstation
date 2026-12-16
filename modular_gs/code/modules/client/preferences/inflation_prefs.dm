/datum/preference/toggle/inflation
	category = INFLATION_PREFERENCES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "inflation"
	default_value = FALSE

/datum/preference/toggle/inflation/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/choiced/inflated_belly_sprite
	category = INFLATION_PREFERENCES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "inflated_belly_sprite"

/datum/preference/choiced/inflated_belly_sprite/init_possible_values()
	return assoc_to_keys_features(SSaccessories.sprite_accessories[ORGAN_SLOT_BELLY])

/datum/preference/choiced/inflated_belly_sprite/create_default_value()
	return "Round Belly"

/datum/preference/choiced/inflated_belly_sprite/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/choiced/inflated_breasts_sprite
	category = INFLATION_PREFERENCES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "inflated_breasts_sprite"

/datum/preference/choiced/inflated_breasts_sprite/init_possible_values()
	return assoc_to_keys_features(SSaccessories.sprite_accessories[ORGAN_SLOT_BREASTS])

/datum/preference/choiced/inflated_breasts_sprite/create_default_value()
	return "Pair (Alt GS13)"

/datum/preference/choiced/inflated_breasts_sprite/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/choiced/inflated_butt_sprite
	category = INFLATION_PREFERENCES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "inflated_butt_sprite"

/datum/preference/choiced/inflated_butt_sprite/init_possible_values()
	return assoc_to_keys_features(SSaccessories.sprite_accessories[ORGAN_SLOT_BUTT])

/datum/preference/choiced/inflated_butt_sprite/create_default_value()
	return "Pair (Gain Station)"

/datum/preference/choiced/inflated_butt_sprite/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return

/datum/preference/toggle/inflation_size_scaling
	category = PREFERENCE_CATEGORY_GAME_PREFERENCES
	savefile_identifier = PREFERENCE_PLAYER
	savefile_key = "inflation_size_scaling"
	default_value = FALSE

/datum/preference/numeric/helplessness/inflation_bursting
	category = BURSTING_PREFERENCES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "inflation_bursting"

/datum/preference/numeric/helplessness/inflation_bursting/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return
