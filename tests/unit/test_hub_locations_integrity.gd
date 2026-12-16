extends GutTest

## Integrity Audit for all 60 Hub "La Galleria" Locations (20 Midcity + 20 Upper Quarter + 20 Slums)
## and non-negotiable architectural bans (NO archive_sim.tscn, NO mentor_sanctuary.tscn).


func test_exact_60_hub_locations_and_zero_forbidden_scenes() -> void:
	HubEconomyManager.reload_location_database()
	var mid: Array[HubLocationData] = HubEconomyManager.get_locations_in_zone(GameEnums.CityZone.MIDCITY)
	var up: Array[HubLocationData] = HubEconomyManager.get_locations_in_zone(GameEnums.CityZone.UPPER_QUARTER)
	var slums: Array[HubLocationData] = HubEconomyManager.get_locations_in_zone(GameEnums.CityZone.SLUMS)
	var all_locs: Array[HubLocationData] = HubEconomyManager.get_all_locations()

	assert_eq(mid.size(), 20, "Midcity must contain exactly 20 HubLocationData .tres.")
	assert_eq(up.size(), 20, "Upper Quarter must contain exactly 20 HubLocationData .tres.")
	assert_eq(slums.size(), 20, "Slums must contain exactly 20 HubLocationData .tres.")
	assert_eq(all_locs.size(), 60, "La Galleria must contain exactly 60 total locations.")

	# Non-negotiable bans: NO Mnemonic Simulators, NO static Black Pope Sanctuary
	assert_false(ResourceLoader.exists("res://scenes/hub/archive_sim.tscn"), "archive_sim.tscn is strictly forbidden.")
	assert_false(ResourceLoader.exists("res://scenes/hub/mentor_sanctuary.tscn"), "mentor_sanctuary.tscn is strictly forbidden.")


func test_bidirectional_connected_graph_with_single_one_way_abattoir_drain() -> void:
	HubEconomyManager.reload_location_database()
	var all_locs: Array[HubLocationData] = HubEconomyManager.get_all_locations()

	# 1. Verify all edges exist and are bidirectional EXCEPT up_service_drain -> slum_scrap_alley
	var one_way_count: int = 0
	for loc: HubLocationData in all_locs:
		assert_gt(loc.connected_location_ids.size(), 0, "Location %s must have connections." % String(loc.location_id))
		for phase_i: int in range(4):
			assert_false(
				loc.get_description_for_phase(phase_i as GameEnums.CityPhase).is_empty(),
				"Location %s must define description for CityPhase %d." % [String(loc.location_id), phase_i]
			)
		for target_id: StringName in loc.connected_location_ids:
			var target: HubLocationData = HubEconomyManager.get_location(target_id)
			assert_not_null(target, "Target %s referenced by %s must exist." % [String(target_id), String(loc.location_id)])
			if loc.location_id == &"up_service_drain" and target_id == &"slum_scrap_alley":
				one_way_count += 1
				assert_false(
					&"up_service_drain" in target.connected_location_ids,
					"up_service_drain -> slum_scrap_alley must be strictly ONE-WAY."
				)
			else:
				assert_true(
					loc.location_id in target.connected_location_ids,
					"Edge %s <-> %s must be bidirectional." % [String(loc.location_id), String(target_id)]
				)

	assert_eq(one_way_count, 1, "Exactly one one-way escape edge (up_service_drain -> slum_scrap_alley) must exist.")

	# 2. BFS connectivity check from mid_refuge -> all 60 locations reachable
	var visited: Dictionary = {}
	var queue: Array[StringName] = [&"mid_refuge"]
	while not queue.is_empty():
		var cur_id: StringName = queue.pop_front()
		if visited.has(cur_id):
			continue
		visited[cur_id] = true
		var cur: HubLocationData = HubEconomyManager.get_location(cur_id)
		for nxt: StringName in cur.connected_location_ids:
			if not visited.has(nxt):
				queue.append(nxt)
	assert_eq(visited.size(), 60, "All 60 locations must form a connected graph from mid_refuge.")

	# 3. Verify Phase 2 environmental degradation in Slums (Serpent Temple in ashes, Greenhouse poisoned)
	var temple: HubLocationData = HubEconomyManager.get_location(&"slum_serpent_temple")
	var greenhouse: HubLocationData = HubEconomyManager.get_location(&"slum_community_greenhouse")
	assert_true("CENERE" in temple.get_description_for_phase(GameEnums.CityPhase.PHASE_2_ATROCITY).to_upper())
	assert_true("AVVELENATA" in greenhouse.get_description_for_phase(GameEnums.CityPhase.PHASE_2_ATROCITY).to_upper())
