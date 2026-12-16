class_name CivilWarManager
extends RefCounted

## City 4-Phase Evolution & Civil War State Machine for "La Galleria" (Week 10).
## - 4 CityPhases: PHASE_1_ROTTEN_PEACE (0-25%), PHASE_2_ATROCITY (25-50%),
##   PHASE_3_CIVIL_WAR (50-75%), PHASE_4_SEAMS_COLLAPSE (75-100%).
## - 4 Civil War Objectives: funicular, barracks, abattoir_proof, sewers.
## - Deterministic 5 Political Outcomes: REV_WIN, REV_LOSE, NEUTRAL, ARIST_LOSE, ARIST_WIN.

const WAR_OBJECTIVES: Dictionary = {
	&"funicular": {
		"location_id": &"mid_funicular_station",
		"name": "Stazione della Funicolare Interna",
		"weight": 25,
	},
	&"barracks": {
		"location_id": &"up_white_guard_barracks",
		"name": "Caserma della Guardia Bianca",
		"weight": 30,
	},
	&"abattoir_proof": {
		"location_id": &"up_secret_abattoir",
		"name": "Registri del Mattatoio Segreto",
		"weight": 25,
	},
	&"sewers": {
		"location_id": &"slum_sewers",
		"name": "Brecce delle Fogne",
		"weight": 20,
	},
}


static func advance_to_phase(phase: GameEnums.CityPhase) -> void:
	GameState.set_city_phase(phase)
	if phase == GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE:
		resolve_civil_war_outcome()


static func set_stance(stance: GameEnums.CivilWarStance) -> Dictionary:
	if (
		GameState.city_phase != GameEnums.CityPhase.PHASE_3_CIVIL_WAR
		and GameState.city_phase != GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE
	):
		return { "ok": false, "reason": "CIVIL_WAR_NOT_STARTED" }
	GameState.civil_war_stance = stance
	GameState.civil_war_updated.emit(GameState.civil_war_stance, GameState.war_balance, GameState.civil_war_outcome)
	return { "ok": true, "stance": stance }


## Completes one of the 4 Civil War objectives in favor of REVOLUTIONARIES (delta < 0) or ARISTOCRATS (delta > 0).
## war_balance range: -100 (Total Revolutionary dominance) .. +100 (Total Aristocratic dominance).
static func complete_war_objective(objective_id: StringName, favor_aristocrats: bool) -> Dictionary:
	if not WAR_OBJECTIVES.has(objective_id):
		return { "ok": false, "reason": "UNKNOWN_OBJECTIVE" }
	var key: String = String(objective_id)
	if GameState.war_objectives_completed.has(key):
		return { "ok": false, "reason": "ALREADY_COMPLETED" }

	var weight: int = int((WAR_OBJECTIVES[objective_id] as Dictionary)["weight"])
	var delta: int = weight if favor_aristocrats else -weight
	GameState.war_objectives_completed[key] = "ARISTOCRATS" if favor_aristocrats else "REVOLUTIONARIES"
	GameState.war_balance = clampi(GameState.war_balance + delta, -100, 100)
	GameState.civil_war_updated.emit(GameState.civil_war_stance, GameState.war_balance, GameState.civil_war_outcome)
	return {
		"ok": true,
		"objective_id": objective_id,
		"delta": delta,
		"war_balance": GameState.war_balance,
	}


## Deterministically computes all 5 political outcomes from CivilWarStance + war_balance (-100..+100):
## - NEUTRAL / NONE stance -> NEUTRAL
## - REVOLUTIONARIES stance: war_balance <= -15 -> REV_WIN, else REV_LOSE
## - ARISTOCRATS stance: war_balance >= +15 -> ARIST_WIN, else ARIST_LOSE
static func resolve_civil_war_outcome() -> GameEnums.CivilWarOutcome:
	var outcome: GameEnums.CivilWarOutcome = GameEnums.CivilWarOutcome.NEUTRAL
	match GameState.civil_war_stance:
		GameEnums.CivilWarStance.REVOLUTIONARIES:
			outcome = GameEnums.CivilWarOutcome.REV_WIN if GameState.war_balance <= -15 else GameEnums.CivilWarOutcome.REV_LOSE
		GameEnums.CivilWarStance.ARISTOCRATS:
			outcome = GameEnums.CivilWarOutcome.ARIST_WIN if GameState.war_balance >= 15 else GameEnums.CivilWarOutcome.ARIST_LOSE
		_:
			outcome = GameEnums.CivilWarOutcome.NEUTRAL
	GameState.civil_war_outcome = outcome
	GameState.civil_war_updated.emit(GameState.civil_war_stance, GameState.war_balance, GameState.civil_war_outcome)
	return outcome


static func get_outcome_summary(outcome: GameEnums.CivilWarOutcome) -> String:
	match outcome:
		GameEnums.CivilWarOutcome.REV_WIN:
			return "VITTORIA RIVOLUZIONARIA: le barricate sfondano il Consiglio Civico; i Bassifondi impongono tribunali popolari sui Patroni."
		GameEnums.CivilWarOutcome.REV_LOSE:
			return "SCONFITTA RIVOLUZIONARIA: la Guardia Bianca soffoca la rivolta nel sangue; i Bassifondi finiscono sotto legge marziale."
		GameEnums.CivilWarOutcome.NEUTRAL:
			return "STALLO NEUTRALE: entrambe le fazioni si dissanguano lungo i condotti mentre La Galleria sprofonda nell'anarchia clinica."
		GameEnums.CivilWarOutcome.ARIST_LOSE:
			return "SCONFITTA ARISTOCRATICA: il tuo sostegno non basta; il Quartiere Alto crolla e i Patroni fuggono verso i Settori."
		GameEnums.CivilWarOutcome.ARIST_WIN:
			return "VITTORIA ARISTOCRATICA: la Dogana viene rieretta in ferro e marmo; il Mattatoio opera alla luce del sole."
	return "GUERRA IN CORSO"
