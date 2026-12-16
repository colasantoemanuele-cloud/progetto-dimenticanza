class_name AbattoirAndCaptureSystem
extends RefCounted

## Secret Second Clinic ("Il Mattatoio dei Ricchi") + Aristocratic Vengeance & Non-Lethal Capture/Escape (Week 10).
## - VIP Access (aristocrat_trust >= 50): 100% safe extraction (blocked for Inextractor) + Atrocity Chambers.
## - Enmity Vengeance (aristocrat_enmity >= 50): Non-lethal Elite Captors -> Capture without Game Over ->
##   Equipment confiscation + Traumatic Operational Memory + Zero-Softlock Escape (Strength / Graft / Kinesis) ->
##   Full equipment recovery -> One-way exit via up_service_drain to slum_scrap_alley.

const VIP_TRUST_THRESHOLD: int = 50
const CAPTOR_ENMITY_THRESHOLD: int = 50
const ELITE_CAPTOR_ENEMY_PATH: String = "res://data/enemies/hub/elite_captor.tres"
const ATROCITY_OBOL_COST: int = 60
const SAFE_EXTRACTION_OBOL_COST: int = 45
const CAPTURE_MEMORY_ID: StringName = &"trauma_abattoir_leather_straps"
const CAPTURE_MEMORY_TITLE: String = "Le cinghie di cuoio nel mattatoio"


static func is_vip_unlocked() -> bool:
	return GameState.abattoir_vip_access or GameState.aristocrat_trust >= VIP_TRUST_THRESHOLD


static func should_trigger_captor_ambush() -> bool:
	return GameState.aristocrat_enmity >= CAPTOR_ENMITY_THRESHOLD


static func load_elite_captor() -> EnemyData:
	return ResourceLoader.load(ELITE_CAPTOR_ENEMY_PATH) as EnemyData


## VIP 100% safe extraction on kidnapped prisoners prepared for the player's Extraction Band.
## Strictly BLOCKED for Inextractor (ExtractionBand.NONE).
static func perform_vip_safe_extraction(target_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.AFFECTION) -> Dictionary:
	if not is_vip_unlocked():
		return { "ok": false, "reason": "NO_VIP_ACCESS" }
	if GameState.extraction_band == GameEnums.ExtractionBand.NONE:
		return { "ok": false, "reason": "INEXTRACTOR_CANNOT_EXTRACT" }
	if GameState.obols < SAFE_EXTRACTION_OBOL_COST:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	GameState.spend_obols(SAFE_EXTRACTION_OBOL_COST)
	GameState.add_exo_memory(target_tag, 3)
	MindViceManager.add_corruption(6.0)
	GameState.elite_abattoir_uses += 1
	return {
		"ok": true,
		"exo_gained": 3,
		"tag": target_tag,
		"corruption_added": 6.0,
		"elite_uses": GameState.elite_abattoir_uses,
	}


## VIP Atrocity Chambers: 0% physical risk, 100% Operational Memory yield, very low habituation,
## very high Obol cost, heavy Corruption & Sense of Self erosion, plus Affection rejection Stress spike!
static func perform_atrocity_chamber() -> Dictionary:
	if not is_vip_unlocked():
		return { "ok": false, "reason": "NO_VIP_ACCESS" }
	if HubEconomyManager.get_remaining_saturation() < 1:
		return { "ok": false, "reason": "SYNAPTIC_SATURATION_FULL" }
	if GameState.obols < ATROCITY_OBOL_COST:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	GameState.spend_obols(ATROCITY_OBOL_COST)
	GameState.hub_saturation_used += 1
	GameState.abattoir_habituation += 1
	GameState.elite_abattoir_uses += 1

	# Very low habituation: still 100% yield for the first 5 uses, slowly tapering only after extreme repetition
	var yield_chance: float = maxf(0.80, 1.0 - float(maxi(0, GameState.abattoir_habituation - 5)) * 0.05)
	MindViceManager.add_corruption(12.0)
	if GameState.anatomy_system != null:
		GameState.anatomy_system.erode_sense_of_self(8.0)

	# Rejection stress spike if [AFFECTION] Core Memory is still intact!
	var affection_intact: bool = not GameState.is_core_memory_tag_burned(GameEnums.ResonanceTag.AFFECTION)
	var rejection_stress: float = 22.0 if affection_intact else 4.0
	MindViceManager.add_synaptic_stress(rejection_stress)

	var mem_id: StringName = StringName("atrocity_chamber_%d" % GameState.elite_abattoir_uses)
	var mem_ok: bool = false
	if MemoryChainManager != null:
		mem_ok = MemoryChainManager.register_strong_experience(
			mem_id,
			"Camera delle Atrocità #%d" % GameState.elite_abattoir_uses,
			"Orrore clinico comprato con Oboli nel Mattatoio dei Ricchi."
		)

	return {
		"ok": true,
		"physical_damage": 0,
		"yield_chance": yield_chance,
		"memory_generated": mem_ok,
		"memory_id": mem_id,
		"corruption_added": 12.0,
		"self_eroded": 8.0,
		"affection_rejection_stress": rejection_stress,
		"elite_uses": GameState.elite_abattoir_uses,
	}


## Triggered on defeat against Elite Captors (NO Game Over!):
## Confiscates equipment into GameState.confiscated_equipment, registers traumatic Operational Memory,
## discovers the Secret Abattoir, and places the protagonist in the Detention Wing escape sequence.
static func trigger_non_lethal_capture() -> Dictionary:
	GameState.abattoir_discovered = true
	GameState.player_hp = maxi(20, GameState.player_hp)

	# Confiscate equipped weapon, armor, relics, and consumables into detention locker
	if GameState.inventory_system != null and GameState.confiscated_equipment.is_empty():
		var inv: InventorySystem = GameState.inventory_system
		var relic_copy: Array[RelicData] = inv.equipped_relics.duplicate()
		GameState.confiscated_equipment = {
			"weapon": inv.equipped_weapon,
			"armor": inv.equipped_armor,
			"relics": relic_copy,
			"consumables": inv.consumables.duplicate(true),
		}
		inv.equipped_weapon = null
		inv.equipped_armor = null
		inv.equipped_relics.clear()
		inv.consumables.clear()
		GameState.consumables.clear()

	var mem_unlocked: bool = false
	if MemoryChainManager != null:
		mem_unlocked = MemoryChainManager.register_strong_experience(
			CAPTURE_MEMORY_ID,
			CAPTURE_MEMORY_TITLE,
			"Risveglio legato sul tavolo d'acciaio dell'Ala Detenzione del Mattatoio."
		)

	GameState.set_hub_location(GameEnums.CityZone.UPPER_QUARTER, &"up_secret_abattoir")
	return {
		"ok": true,
		"abattoir_discovered": true,
		"memory_unlocked": mem_unlocked,
		"memory_id": CAPTURE_MEMORY_ID,
		"equipment_confiscated": not GameState.confiscated_equipment.is_empty(),
	}


## Returns available strap-escape methods (STRENGTH is ALWAYS available -> 100% zero-softlock!).
static func get_available_escape_methods() -> Array[StringName]:
	var methods: Array[StringName] = [&"strength_pure_human"]
	if GameState.anatomy_system != null and GameState.anatomy_system.get_installed_graft_count() > 0:
		methods.append(&"graft_bypass")
	if GameState.is_kinesis_awakened and not GameState.unlocked_kinesis.is_empty():
		methods.append(&"kinesis_world_tag")
	return methods


static func execute_strap_escape(method: StringName) -> Dictionary:
	var avail: Array[StringName] = get_available_escape_methods()
	if not (method in avail):
		return { "ok": false, "reason": "METHOD_UNAVAILABLE" }
	match method:
		&"strength_pure_human":
			GameState.player_hp = maxi(1, GameState.player_hp - 8)
			MindViceManager.add_synaptic_stress(8.0)
			return {
				"ok": true,
				"method": method,
				"hp_cost": 8,
				"stress_cost": 8.0,
				"message": "Ti sloghi il pollice e strappi la fibbia di cuoio a forza pura (-8 HP, +8 Stress).",
			}
		&"graft_bypass":
			return {
				"ok": true,
				"method": method,
				"hp_cost": 0,
				"stress_cost": 0.0,
				"message": "Il tuo innesto chirurgico recide di netto le cinghie senza un graffio.",
			}
		&"kinesis_world_tag":
			MindViceManager.add_synaptic_stress(4.0)
			return {
				"ok": true,
				"method": method,
				"hp_cost": 0,
				"stress_cost": 4.0,
				"message": "La tua Cinesi spezza i rivetti d'acciaio della barella (+4 Stress).",
			}
	return { "ok": false, "reason": "UNKNOWN_METHOD" }


## Recovers 100% of confiscated equipment from the Detention Locker.
static func recover_confiscated_equipment() -> Dictionary:
	if GameState.confiscated_equipment.is_empty() or GameState.inventory_system == null:
		return { "ok": false, "reason": "LOCKER_EMPTY" }
	var inv: InventorySystem = GameState.inventory_system
	inv.equipped_weapon = GameState.confiscated_equipment.get("weapon", null) as WeaponData
	inv.equipped_armor = GameState.confiscated_equipment.get("armor", null) as ArmorData
	inv.equipped_relics.clear()
	for r: Variant in (GameState.confiscated_equipment.get("relics", []) as Array):
		if r is RelicData:
			inv.equipped_relics.append(r as RelicData)
	inv.consumables = (GameState.confiscated_equipment.get("consumables", {}) as Dictionary).duplicate(true)
	GameState.consumables = inv.consumables.duplicate(true)
	GameState.confiscated_equipment.clear()
	return { "ok": true, "message": "Equipaggiamento, armi, reliquie e fiale recuperati integralmente dall'armadietto sequestri." }


## Completes escape by sliding down the ONE-WAY up_service_drain into slum_scrap_alley.
static func complete_drain_escape() -> Dictionary:
	GameState.set_hub_location(GameEnums.CityZone.SLUMS, &"slum_scrap_alley")
	return {
		"ok": true,
		"destination_zone": GameEnums.CityZone.SLUMS,
		"destination_id": &"slum_scrap_alley",
		"message": "Scivoli lungo il Condotto di Scarico di Servizio e riemergi nel Vicolo degli Scarti nei Bassifondi.",
	}
