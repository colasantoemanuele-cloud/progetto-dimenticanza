extends Node

## Central Hub Economy & Balance of Terror Autoload for "La Galleria" (Week 10 — ADR-014, ADR-030).
## Loads all 60 HubLocationData (.tres), enforces Customs/Upper Quarter access, Slum ambushes,
## Legal vs Black Markets, Legal vs Illegal Clinics, Legal Experiences vs 7 Deadly Sins,
## Synaptic Saturation, Anhedonia, and Spontaneous Slum Predation.

const HUB_ZONE_DIRS: Dictionary = {
	GameEnums.CityZone.MIDCITY: "res://data/hub/midcity",
	GameEnums.CityZone.UPPER_QUARTER: "res://data/hub/upper_quarter",
	GameEnums.CityZone.SLUMS: "res://data/hub/slums",
}
const WHITE_GUARD_ENEMY_PATH: String = "res://data/enemies/hub/white_guard.tres"
const SLUM_PREDATOR_ENEMY_PATH: String = "res://data/enemies/hub/slum_predator.tres"
const BRASS_MASK_RELIC_ID: StringName = &"relic_maschera_da_medico_d_ottone"

const BASE_MAX_CYCLE_SATURATION: int = 3
const LEGAL_HABITUATION_CHANCES: Array[float] = [0.50, 0.25, 0.10, 0.0]

signal location_entered(location: HubLocationData)
signal customs_rejected(reason: String, can_insist: bool)
signal insistence_combat_triggered(enemy: EnemyData)
signal street_event_triggered(event_data: Dictionary)
signal experience_resolved(location_id: StringName, result: Dictionary)

var _locations_by_id: Dictionary = {}
var _locations_by_zone: Dictionary = {
	GameEnums.CityZone.MIDCITY: [] as Array[HubLocationData],
	GameEnums.CityZone.UPPER_QUARTER: [] as Array[HubLocationData],
	GameEnums.CityZone.SLUMS: [] as Array[HubLocationData],
}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	reload_location_database()


func reload_location_database() -> void:
	_locations_by_id.clear()
	for z: int in [GameEnums.CityZone.MIDCITY, GameEnums.CityZone.UPPER_QUARTER, GameEnums.CityZone.SLUMS]:
		_locations_by_zone[z] = [] as Array[HubLocationData]
		var dir_path: String = String(HUB_ZONE_DIRS[z])
		var dir: DirAccess = DirAccess.open(dir_path)
		if dir == null:
			continue
		var files: Array[String] = []
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.ends_with(".tres"):
				files.append(fname)
			fname = dir.get_next()
		dir.list_dir_end()
		files.sort()
		for f: String in files:
			var full: String = "%s/%s" % [dir_path, f]
			var res: HubLocationData = ResourceLoader.load(full) as HubLocationData
			if res != null and not res.location_id.is_empty():
				_locations_by_id[res.location_id] = res
				(_locations_by_zone[z] as Array[HubLocationData]).append(res)


func get_location(location_id: StringName) -> HubLocationData:
	if _locations_by_id.is_empty():
		reload_location_database()
	return _locations_by_id.get(location_id, null) as HubLocationData


func get_locations_in_zone(zone: GameEnums.CityZone) -> Array[HubLocationData]:
	if _locations_by_id.is_empty():
		reload_location_database()
	var out: Array[HubLocationData] = []
	for loc: HubLocationData in (_locations_by_zone.get(zone, []) as Array):
		out.append(loc)
	return out


func get_all_locations() -> Array[HubLocationData]:
	if _locations_by_id.is_empty():
		reload_location_database()
	var out: Array[HubLocationData] = []
	for loc_v: Variant in _locations_by_id.values():
		if loc_v is HubLocationData:
			out.append(loc_v as HubLocationData)
	return out


# ==============================================================================
# BALANCE OF TERROR — NOTORIETY, CUSTOMS & SLUM AMBUSHES
# ==============================================================================

func has_brass_doctor_mask_equipped() -> bool:
	if GameState.inventory_system == null:
		return false
	for relic: RelicData in GameState.inventory_system.equipped_relics:
		if relic != null and relic.item_id == BRASS_MASK_RELIC_ID:
			return true
	return false


func get_total_graft_weight() -> float:
	if GameState.anatomy_system == null:
		return 0.0
	var u: Dictionary = GameState.anatomy_system.evaluate_graft_u_curve(GameState.extraction_band)
	return float(u.get("total_points", 0.0))


func is_monstrous_apotheosis() -> bool:
	if GameState.anatomy_system == null:
		return false
	var u: Dictionary = GameState.anatomy_system.evaluate_graft_u_curve(GameState.extraction_band)
	return bool(u.get("is_apotheosis", false))


## Returns 0..100 composite notoriety score from Corruption, Somatic Dissociation, and Graft Weight.
func get_modification_notoriety() -> float:
	var cor: float = MindViceManager.livello_corruzione
	var diss: float = MindViceManager.dissociazione_somatica
	var graft_score: float = minf(100.0, get_total_graft_weight() * 12.5)
	return clampf(maxf(maxf(cor, diss), graft_score), 0.0, 100.0)


## Checks whether the protagonist can legally pass the Brass Customs into the Upper Quarter.
func is_upper_quarter_accessible() -> Dictionary:
	# Phase 3-4: Civil War shatters the Brass Customs blockade (or Aristocrat pass grants access)
	if (
		GameState.city_phase == GameEnums.CityPhase.PHASE_3_CIVIL_WAR
		or GameState.city_phase == GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE
	):
		return { "allowed": true, "reason": "CUSTOMS_BREACHED_CIVIL_WAR" }

	if is_monstrous_apotheosis():
		return { "allowed": false, "reason": "MONSTROUS_APOTHEOSIS_REJECTED" }

	var has_mask: bool = has_brass_doctor_mask_equipped()
	var threshold: float = 75.0 if has_mask else 50.0
	var graft_limit: float = 6.0 if has_mask else 4.0

	if MindViceManager.livello_corruzione >= threshold:
		return { "allowed": false, "reason": "CORRUPTION_TOO_HIGH", "threshold": threshold }
	if MindViceManager.dissociazione_somatica >= threshold:
		return { "allowed": false, "reason": "DISSOCIATION_TOO_HIGH", "threshold": threshold }
	if get_total_graft_weight() >= graft_limit:
		return { "allowed": false, "reason": "VISIBLE_GRAFTS_TOO_HIGH", "threshold": graft_limit }

	return { "allowed": true, "reason": "CLEARED" }


## Slum street ambush probability in [!] alleys:
## High (~45%) for Pure Human / low modifications; drops down to <=5% when heavily modified or allied with Revolutionaries in Phase 3+.
func get_slum_ambush_chance(location_id: StringName = &"") -> float:
	if not location_id.is_empty():
		var loc: HubLocationData = get_location(location_id)
		if loc != null and not loc.has_street_ambush_risk:
			return 0.0
	if (
		GameState.civil_war_stance == GameEnums.CivilWarStance.REVOLUTIONARIES
		and (
			GameState.city_phase == GameEnums.CityPhase.PHASE_3_CIVIL_WAR
			or GameState.city_phase == GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE
		)
	):
		return 0.04
	var notoriety: float = get_modification_notoriety()
	# Linearly drops from 0.45 at notoriety 0 to 0.05 at notoriety >= 80
	var factor: float = clampf(notoriety / 80.0, 0.0, 1.0)
	return lerpf(0.45, 0.05, factor)


func is_location_accessible(location_id: StringName) -> bool:
	var loc: HubLocationData = get_location(location_id)
	if loc == null:
		return false
	if loc.is_hidden_until_discovered and not GameState.abattoir_discovered:
		return false
	if loc.zone == GameEnums.CityZone.UPPER_QUARTER:
		return bool(is_upper_quarter_accessible().get("allowed", false))
	return true


## Navigates to an adjacent location (enforcing Customs Balance of Terror & Hidden Abattoir).
func try_enter_location(target_id: StringName, ignore_adjacency: bool = false) -> Dictionary:
	var target: HubLocationData = get_location(target_id)
	if target == null:
		return { "ok": false, "reason": "UNKNOWN_LOCATION" }

	if target.is_hidden_until_discovered and not GameState.abattoir_discovered:
		return { "ok": false, "reason": "LOCATION_HIDDEN" }

	if not ignore_adjacency:
		var current: HubLocationData = get_location(GameState.current_hub_location_id)
		if current != null and current.location_id != target_id:
			if not (target_id in current.connected_location_ids):
				return { "ok": false, "reason": "NOT_ADJACENT" }

	# Entering Upper Quarter from outside checks Customs Balance of Terror
	if target.zone == GameEnums.CityZone.UPPER_QUARTER and GameState.current_city_zone != GameEnums.CityZone.UPPER_QUARTER:
		var check: Dictionary = is_upper_quarter_accessible()
		if not bool(check.get("allowed", false)):
			var reason: String = String(check.get("reason", "REJECTED"))
			customs_rejected.emit(reason, true)
			return { "ok": false, "reason": reason, "can_insist": true, "target_id": target_id }

	GameState.set_hub_location(target.zone, target.location_id)
	location_entered.emit(target)

	var event_data: Dictionary = {}
	if target.has_street_ambush_risk:
		event_data = roll_slum_street_event(target.location_id)
	return { "ok": true, "location": target, "street_event": event_data }


## Player insists / forces entry after Customs or civil Upper Quarter rejection -> White Guard fight + Aristocrat Enmity!
func insist_against_denial(target_id: StringName = &"up_high_customs_plaza") -> Dictionary:
	GameState.add_aristocrat_enmity(20)
	var guard: EnemyData = ResourceLoader.load(WHITE_GUARD_ENEMY_PATH) as EnemyData
	if guard != null:
		insistence_combat_triggered.emit(guard)
	return {
		"ok": true,
		"enemy": guard,
		"target_id": target_id,
		"enmity_added": 20,
		"total_enmity": GameState.aristocrat_enmity,
	}


## Spontaneous Slum Predation: either a predator attacks using EXTRACT or player witnesses two NPCs extracting each other.
func roll_slum_street_event(location_id: StringName, forced_roll: float = -1.0) -> Dictionary:
	var chance: float = get_slum_ambush_chance(location_id)
	if chance <= 0.0:
		return {}
	var r: float = forced_roll if forced_roll >= 0.0 else rng.randf()
	if r >= chance:
		return {}
	# 70% direct predator ambush (attempts EXTRACT on player); 30% scavenging two NPCs extracting each other
	var sub_roll: float = rng.randf() if forced_roll < 0.0 else 0.2
	if sub_roll < 0.70:
		var pred: EnemyData = ResourceLoader.load(SLUM_PREDATOR_ENEMY_PATH) as EnemyData
		var ev: Dictionary = {
			"type": &"predator_ambush",
			"enemy": pred,
			"message": "Un Predatore dei Vicoli balza fuori dall'ombra tentando un'ESTRAZIONE forzata sulle tue tempie!",
		}
		street_event_triggered.emit(ev)
		return ev
	var scav: Dictionary = {
		"type": &"npc_extraction_scavenge",
		"obols_found": 8,
		"exo_tag": GameEnums.ResonanceTag.VOID,
		"message": "Sorprendi due sbandati intenti a estrarsi la memoria a vicenda: puoi sciacallare Oboli o andartene.",
	}
	street_event_triggered.emit(scav)
	return scav


# ==============================================================================
# REFUGE RULES (ADR-030 — STRICT ZERO FREE HEALS)
# ==============================================================================

func use_refuge_rest_or_etcher(slot_id: int = 1) -> Dictionary:
	## Saves via Mnemonic Etcher JSON v2. NEVER restores HP or Lucidity/Stress for free (ADR-030).
	var hp_before: int = GameState.player_hp
	var stress_before: float = MindViceManager.stress_sinaptico
	var saved: bool = MetaSaveManager.save_game(slot_id, Vector2.ZERO, "res://scenes/hub/galleria_city.tscn")
	return {
		"ok": saved,
		"hp_delta": GameState.player_hp - hp_before,
		"stress_delta": MindViceManager.stress_sinaptico - stress_before,
		"message": "Incisione Mnemonica registrata nel Rifugio (Slot %d). Nessuna cura gratuita di HP o Lucidità." % slot_id,
	}


func deposit_storage_item(item_id: StringName) -> bool:
	if item_id.is_empty():
		return false
	if GameState.inventory_system != null and GameState.inventory_system.get_consumable_count(item_id) > 0:
		GameState.inventory_system.consumables[item_id] = GameState.inventory_system.get_consumable_count(item_id) - 1
		GameState.hub_storage_items.append(item_id)
		return true
	return false


func withdraw_storage_item(item_id: StringName) -> bool:
	var idx: int = GameState.hub_storage_items.find(item_id)
	if idx < 0:
		return false
	GameState.hub_storage_items.remove_at(idx)
	if GameState.inventory_system != null:
		GameState.inventory_system.add_consumable(item_id, 1)
	return true


# ==============================================================================
# SYNAPTIC SATURATION, ANHEDONIA, LEGAL EXPERIENCES & 7 DEADLY SINS
# ==============================================================================

func get_anhedonia_penalty() -> int:
	var pen: int = 0
	if GameState.is_core_memory_tag_burned(GameEnums.ResonanceTag.PASSION):
		pen += 1
	if GameState.is_core_memory_tag_burned(GameEnums.ResonanceTag.AFFECTION):
		pen += 1
	return pen


func get_max_cycle_saturation() -> int:
	return maxi(1, BASE_MAX_CYCLE_SATURATION - get_anhedonia_penalty())


func get_remaining_saturation() -> int:
	return maxi(0, get_max_cycle_saturation() - GameState.hub_saturation_used)


func reset_cycle_saturation() -> void:
	GameState.hub_saturation_used = 0


func get_legal_experience_chance(location_id: StringName) -> float:
	var uses: int = int(GameState.legal_venue_habituation.get(String(location_id), 0))
	var idx: int = mini(uses, LEGAL_HABITUATION_CHANCES.size() - 1)
	return LEGAL_HABITUATION_CHANCES[idx]


## Legal Experiences (Opera House, Marble Baths): expensive, 0% risk, rapid habituation 50% -> 25% -> 10% -> 0%.
func perform_legal_experience(location_id: StringName, forced_roll: float = -1.0) -> Dictionary:
	var loc: HubLocationData = get_location(location_id)
	if loc == null or loc.role != GameEnums.HubLocationRole.LEGAL_EXPERIENCE:
		return { "ok": false, "reason": "NOT_LEGAL_EXPERIENCE" }
	if get_remaining_saturation() < loc.saturation_cost:
		return { "ok": false, "reason": "SYNAPTIC_SATURATION_FULL" }
	if GameState.obols < loc.obol_cost:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	GameState.spend_obols(loc.obol_cost)
	GameState.hub_saturation_used += loc.saturation_cost

	var chance: float = get_legal_experience_chance(location_id)
	var key: String = String(location_id)
	var prev_uses: int = int(GameState.legal_venue_habituation.get(key, 0))
	GameState.legal_venue_habituation[key] = prev_uses + 1

	var roll: float = forced_roll if forced_roll >= 0.0 else rng.randf()
	var memory_generated: bool = (chance > 0.0 and roll < chance)
	var mem_id: StringName = &""
	if memory_generated and MemoryChainManager != null:
		mem_id = StringName("legal_%s_%d" % [key, prev_uses + 1])
		MemoryChainManager.register_strong_experience(
			mem_id,
			"Eco di %s (#%d)" % [loc.name_key, prev_uses + 1],
			"Esperienza legale sicura ma sempre più sbiadita."
		)

	var res: Dictionary = {
		"ok": true,
		"location_id": location_id,
		"obol_cost": loc.obol_cost,
		"chance_used": chance,
		"next_chance": get_legal_experience_chance(location_id),
		"memory_generated": memory_generated,
		"memory_id": mem_id,
		"negative_effect": &"",
	}
	experience_resolved.emit(location_id, res)
	return res


## 7 Deadly Sins (Wrath, Greed, Lust, Envy, Gluttony, Sloth, Pride):
## High Operational Memory yield (85-95%), 40-65% real negative consequences!
func perform_sin_experience(
	location_id: StringName,
	forced_mem_roll: float = -1.0,
	forced_risk_roll: float = -1.0
) -> Dictionary:
	var loc: HubLocationData = get_location(location_id)
	if loc == null:
		return { "ok": false, "reason": "UNKNOWN_LOCATION" }
	if not _is_sin_role(loc.role):
		return { "ok": false, "reason": "NOT_SIN_LOCATION" }
	if get_remaining_saturation() < loc.saturation_cost:
		return { "ok": false, "reason": "SYNAPTIC_SATURATION_FULL" }
	if GameState.obols < loc.obol_cost:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	GameState.spend_obols(loc.obol_cost)
	GameState.hub_saturation_used += loc.saturation_cost
	if loc.corruption_delta > 0.0:
		MindViceManager.add_corruption(loc.corruption_delta)

	var key: String = String(location_id)
	var prev_uses: int = int(GameState.sin_venue_habituation.get(key, 0))
	GameState.sin_venue_habituation[key] = prev_uses + 1

	var mem_chance: float = maxf(0.55, 0.92 - float(prev_uses) * 0.05)
	var m_roll: float = forced_mem_roll if forced_mem_roll >= 0.0 else rng.randf()
	var memory_generated: bool = (m_roll < mem_chance)
	var mem_id: StringName = &""
	if memory_generated and MemoryChainManager != null:
		mem_id = StringName("sin_%s_%d" % [key, prev_uses + 1])
		MemoryChainManager.register_strong_experience(
			mem_id,
			"Febbre di %s (#%d)" % [loc.name_key, prev_uses + 1],
			"Esperienza di perdizione incisa nella carne."
		)

	# Concrete negative risks (40-65% depending on Sin)
	var risk_chance: float = _get_sin_risk_chance(loc.role)
	var r_roll: float = forced_risk_roll if forced_risk_roll >= 0.0 else rng.randf()
	var negative_triggered: bool = (r_roll < risk_chance)
	var negative_effect: StringName = &""
	var negative_detail: String = ""

	if negative_triggered:
		match loc.role:
			GameEnums.HubLocationRole.SIN_GLUTTONY:
				negative_effect = &"organ_toxicity_gluttony"
				if GameState.inventory_system != null:
					GameState.inventory_system.stomach_load = minf(100.0, GameState.inventory_system.stomach_load + 35.0)
					GameState.inventory_system.hepatic_toxicity = minf(100.0, GameState.inventory_system.hepatic_toxicity + 30.0)
				GameState.player_hp = maxi(1, GameState.player_hp - 10)
				negative_detail = "Distillato marcio: +35 Stomaco, +30 Tossicità Epatica, -10 HP."
			GameEnums.HubLocationRole.SIN_SLOTH:
				negative_effect = &"sleep_extraction_and_self_drop"
				if GameState.inventory_system != null:
					GameState.inventory_system.lung_contamination = minf(100.0, GameState.inventory_system.lung_contamination + 30.0)
				if GameState.anatomy_system != null:
					GameState.anatomy_system.erode_sense_of_self(10.0)
				MindViceManager.add_synaptic_stress(18.0)
				negative_detail = "Torpore d'etere: +30 Polmoni, -10% Sense of Self e un Onirofago ti ha estratto nel sonno (+18 Stress)!"
			GameEnums.HubLocationRole.SIN_ENVY:
				negative_effect = &"aristocrat_enmity_spike"
				GameState.add_aristocrat_enmity(25)
				negative_detail = "Il sabotaggio è stato tracciato fino a te: +25 Ostilità Aristocratica!"
			GameEnums.HubLocationRole.SIN_LUST:
				negative_effect = &"infection_and_wound"
				GameState.player_hp = maxi(1, GameState.player_hp - 14)
				MindViceManager.add_corruption(6.0)
				negative_detail = "Ferita infetta nella Casa di Velluto Marcio: -14 HP, +6% Corruzione."
			GameEnums.HubLocationRole.SIN_PRIDE:
				negative_effect = &"blood_duel_wound"
				GameState.player_hp = maxi(1, GameState.player_hp - 24)
				MindViceManager.add_synaptic_stress(12.0)
				negative_detail = "Il proiettile ti sfiora nel Circolo del Sangue: -24 HP, +12 Stress."
			GameEnums.HubLocationRole.SIN_GREED:
				negative_effect = &"pickpocket_ambush"
				var stolen: int = mini(GameState.obols, 12)
				GameState.spend_obols(stolen)
				negative_detail = "Borseggiato all'uscita della Bisca (-%d Oboli)." % stolen
			GameEnums.HubLocationRole.SIN_WRATH:
				negative_effect = &"pit_bruising"
				GameState.player_hp = maxi(1, GameState.player_hp - 15)
				negative_detail = "Contusioni profonde dalla gabbia (-15 HP)."
			_:
				pass
	elif loc.role == GameEnums.HubLocationRole.SIN_ENVY:
		# Envy espionage ALWAYS raises at least mild Aristocrat Enmity
		GameState.add_aristocrat_enmity(10)

	var res: Dictionary = {
		"ok": true,
		"location_id": location_id,
		"obol_cost": loc.obol_cost,
		"memory_generated": memory_generated,
		"memory_id": mem_id,
		"negative_triggered": negative_triggered,
		"negative_effect": negative_effect,
		"negative_detail": negative_detail,
	}
	experience_resolved.emit(location_id, res)
	return res


func _is_sin_role(role: GameEnums.HubLocationRole) -> bool:
	return role in [
		GameEnums.HubLocationRole.SIN_WRATH,
		GameEnums.HubLocationRole.SIN_GREED,
		GameEnums.HubLocationRole.SIN_LUST,
		GameEnums.HubLocationRole.SIN_ENVY,
		GameEnums.HubLocationRole.SIN_GLUTTONY,
		GameEnums.HubLocationRole.SIN_SLOTH,
		GameEnums.HubLocationRole.SIN_PRIDE,
	]


func _get_sin_risk_chance(role: GameEnums.HubLocationRole) -> float:
	match role:
		GameEnums.HubLocationRole.SIN_PRIDE:
			return 0.65
		GameEnums.HubLocationRole.SIN_SLOTH:
			return 0.60
		GameEnums.HubLocationRole.SIN_GLUTTONY:
			return 0.55
		GameEnums.HubLocationRole.SIN_LUST:
			return 0.50
		GameEnums.HubLocationRole.SIN_ENVY:
			return 0.55
		GameEnums.HubLocationRole.SIN_GREED:
			return 0.45
		GameEnums.HubLocationRole.SIN_WRATH:
			return 0.45
	return 0.45


# ==============================================================================
# 2 DISTINCT MARKETS (LEGAL NORMAL MARKET vs BLACK MARKET)
# ==============================================================================

func get_legal_market_catalog() -> Array[Dictionary]:
	var is_pure_human: bool = (GameState.anatomy_system != null and GameState.anatomy_system.get_installed_graft_count() == 0)
	var mult: float = 0.85 if is_pure_human else 1.0
	var raw: Array[Dictionary] = [
		{ "id": &"bandage", "type": &"consumable", "name": "Benda Sterile", "price": 10, "path": "res://data/items/consumables/bandage.tres" },
		{ "id": &"suture_kit", "type": &"consumable", "name": "Kit di Sutura Clinica", "price": 14, "path": "res://data/items/consumables/suture_kit.tres" },
		{ "id": &"antidote", "type": &"consumable", "name": "Antidoto Polivalente", "price": 16, "path": "res://data/items/consumables/antidote.tres" },
		{ "id": &"item_siero_di_dialisi_rapida", "type": &"consumable", "name": "Siero di Dialisi Rapida", "price": 24, "path": "res://data/items/consumables/item_siero_di_dialisi_rapida.tres" },
		{ "id": &"weapon_rivoltella_d_ottone_clinica", "type": &"weapon", "name": "Rivoltella d'Ottone Clinica", "price": 45, "path": "res://data/items/weapons/weapon_rivoltella_d_ottone_clinica.tres" },
		{ "id": &"armor_corpetto_in_cuoio_d_ottone", "type": &"armor", "name": "Corpetto in Cuoio d'Ottone", "price": 50, "path": "res://data/items/armors/armor_corpetto_in_cuoio_d_ottone.tres" },
		{ "id": &"relic_maschera_da_medico_d_ottone", "type": &"relic", "name": "Maschera da Medico d'Ottone (Dogana <75%)", "price": 65, "path": "res://data/items/relics/relic_maschera_da_medico_d_ottone.tres" },
		{ "id": &"relic_sigillo_dell_uomo_integro", "type": &"relic", "name": "Sigillo dell'Uomo Integro (Solo 0-Innesti)", "price": 70, "path": "res://data/items/relics/relic_sigillo_dell_uomo_integro.tres" },
	]
	var out: Array[Dictionary] = []
	for entry: Dictionary in raw:
		var e: Dictionary = entry.duplicate()
		e["price"] = maxi(1, int(round(float(entry["price"]) * mult)))
		e["pure_human_discount"] = is_pure_human
		out.append(e)
	return out


func get_black_market_catalog() -> Array[Dictionary]:
	return [
		{ "id": &"ether_vial", "type": &"consumable", "name": "Fiala d'Etere Grezzo", "price": 12, "path": "res://data/items/consumables/ether_vial.tres" },
		{ "id": &"item_fiala_d_acido_vitriolico", "type": &"consumable", "name": "Fiala d'Acido Vitriolico", "price": 18, "path": "res://data/items/consumables/item_fiala_d_acido_vitriolico.tres" },
		{ "id": &"item_stimolante_tiroideo", "type": &"consumable", "name": "Stimolante Tiroideo Proibito", "price": 22, "path": "res://data/items/consumables/item_stimolante_tiroideo.tres" },
		{ "id": &"weapon_mannaia_da_macello", "type": &"weapon", "name": "Mannaia da Macello (Amputatrice)", "price": 42, "path": "res://data/items/weapons/weapon_mannaia_da_macello.tres" },
		{ "id": &"weapon_sega_a_catena_pneumatica", "type": &"weapon", "name": "Sega a Catena Pneumatica", "price": 68, "path": "res://data/items/weapons/weapon_sega_a_catena_pneumatica.tres" },
		{ "id": &"graft_chitin_skin", "type": &"graft", "name": "Innesto Contrabbando [BIO]: Derma Chitinoso", "price": 45, "path": "res://data/grafts/graft_chitin_skin.tres" },
		{ "id": &"graft_bone_phalanges", "type": &"graft", "name": "Innesto Contrabbando [NECRO]: Falangi Ossee", "price": 48, "path": "res://data/grafts/graft_bone_phalanges.tres" },
		{ "id": &"graft_vitrified_eye", "type": &"graft", "name": "Innesto Contrabbando [ONIRICO]: Occhio Vetrificato", "price": 52, "path": "res://data/grafts/graft_vitrified_eye.tres" },
	]


func buy_market_item(is_black_market: bool, item_id: StringName) -> Dictionary:
	var catalog: Array[Dictionary] = get_black_market_catalog() if is_black_market else get_legal_market_catalog()
	var found: Dictionary = {}
	for entry: Dictionary in catalog:
		if entry["id"] == item_id:
			found = entry
			break
	if found.is_empty():
		return { "ok": false, "reason": "ITEM_NOT_SOLD_HERE" }
	var price: int = int(found["price"])
	if GameState.obols < price:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }
	GameState.spend_obols(price)

	var itype: StringName = found["type"] as StringName
	var path: String = String(found["path"])
	if GameState.inventory_system != null:
		match itype:
			&"consumable":
				GameState.inventory_system.add_consumable(item_id, 1)
				GameState.add_consumable(item_id, 1)
			&"weapon":
				var w: WeaponData = ResourceLoader.load(path) as WeaponData
				if w != null:
					GameState.inventory_system.equip_weapon(w)
			&"armor":
				var a: ArmorData = ResourceLoader.load(path) as ArmorData
				if a != null:
					GameState.inventory_system.equip_armor(a)
			&"relic":
				var r: RelicData = ResourceLoader.load(path) as RelicData
				if r != null:
					GameState.inventory_system.equip_relic(r)
			&"graft":
				GameState.inventory_system.add_harvested_graft(item_id, String(found["name"]))
	return { "ok": true, "item_id": item_id, "price": price, "black_market": is_black_market }


# ==============================================================================
# 2 DISTINCT CLINICS (LEGAL CLINIC vs ILLEGAL CLINIC)
# ==============================================================================

## Legal Clinic ONLY installs civilian base CYBER grafts; strictly refuses BIO, NECRO, ONEIRIC, COSMIC, SYNAPTIC.
func can_legal_clinic_install_graft(mod: BodyModificationData) -> bool:
	if mod == null:
		return false
	return mod.graft_type == GameEnums.GraftType.CYBER and mod.tier <= 2


## Illegal Clinic accepts ALL 6 GraftTypes without restriction.
func can_illegal_clinic_install_graft(mod: BodyModificationData) -> bool:
	return mod != null


func use_legal_clinic_treatment(treatment_type: StringName) -> Dictionary:
	match treatment_type:
		&"full_clean_heal":
			if GameState.obols < 30:
				return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }
			GameState.spend_obols(30)
			GameState.player_hp = GameState.player_max_hp
			return { "ok": true, "message": "Sutura sterile completa: HP ripristinati al 100% senza effetti collaterali." }
		&"clean_dialysis":
			if GameState.obols < 35:
				return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }
			GameState.spend_obols(35)
			if GameState.inventory_system != null:
				GameState.inventory_system.hepatic_toxicity = 0.0
				GameState.inventory_system.stomach_load = 0.0
				GameState.inventory_system.lung_contamination = 0.0
			return { "ok": true, "message": "Dialisi clinica pulita: Stomaco, Fegato e Polmoni azzerati." }
	return { "ok": false, "reason": "UNKNOWN_TREATMENT" }


## Illegal Clinic radical Threshold Scar excision: cheaper, lowers corruption_floor by 1 tier (25%), but inflicts HP/infection side effects!
func use_illegal_clinic_scar_excision() -> Dictionary:
	if GameState.obols < 25:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }
	if MindViceManager.corruption_floor <= 0.0:
		return { "ok": false, "reason": "NO_THRESHOLD_SCAR" }
	GameState.spend_obols(25)
	MindViceManager.corruption_floor = maxf(0.0, MindViceManager.corruption_floor - 25.0)
	MindViceManager.livello_corruzione = maxf(MindViceManager.corruption_floor, MindViceManager.livello_corruzione - 20.0)
	GameState.player_hp = maxi(1, GameState.player_hp - 18)
	MindViceManager.add_synaptic_stress(10.0)
	return {
		"ok": true,
		"new_floor": MindViceManager.corruption_floor,
		"message": "Asportazione radicale Cicatrice di Soglia completata (Pavimento -> %.0f%%), ma l'intervento clandestino costa -18 HP e +10 Stress." % MindViceManager.corruption_floor,
	}
