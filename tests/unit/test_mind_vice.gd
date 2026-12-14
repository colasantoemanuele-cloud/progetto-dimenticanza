extends GutTest

const MIND_VICE_BAR_SCENE: PackedScene = preload("res://scenes/ui/mind_vice_bar.tscn")


func before_each() -> void:
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	MindViceManager.reset_for_new_run()


func test_adr001_forgetfulness_is_strictly_irreversible() -> void:
	MindViceManager.add_forgetfulness(25.0)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001)

	# Negative delta must be ignored.
	MindViceManager.add_forgetfulness(-15.0)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001)

	# Direct setter attempts to reduce cap_dimenticanza must be blocked.
	MindViceManager.cap_dimenticanza = 0.0
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001)
	MindViceManager.cap_dimenticanza = 10.0
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001)

	# Purging corruption or recovering stress must never reduce cap_dimenticanza.
	MindViceManager.add_corruption(20.0)
	MindViceManager.purge_corruption(20.0)
	MindViceManager.add_synaptic_stress(15.0)
	MindViceManager.recover_synaptic_stress(15.0)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001)

	# Increasing further works and clamps at 100.0 with empty_shell_reached signal.
	watch_signals(MindViceManager)
	MindViceManager.add_forgetfulness(90.0)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 100.0, 0.001)
	assert_signal_emitted(MindViceManager, "empty_shell_reached")


func test_adr013_all_four_thresholds_and_signals() -> void:
	watch_signals(MindViceManager)

	# Start: 100% -> LUCID
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.LUCID)
	assert_false(MindViceManager.is_ui_lying())

	# 100 - 20 (forget) - 25 (corrupt) = 55% -> CRACKED (31-60%)
	MindViceManager.add_forgetfulness(20.0)
	MindViceManager.add_corruption(25.0)
	assert_almost_eq(MindViceManager.get_current_lucidity(), 55.0, 0.001)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.CRACKED)
	assert_false(MindViceManager.is_ui_lying())
	assert_signal_emitted_with_parameters(
		MindViceManager,
		"threshold_changed",
		[MindViceManager.ThresholdState.LUCID, MindViceManager.ThresholdState.CRACKED]
	)

	# Add 15 dissociation + 20 stress -> 100 - 20 - 40 - 20 = 20% -> FRACTURED (1-30%)
	MindViceManager.add_somatic_dissociation(15.0)
	MindViceManager.add_synaptic_stress(20.0)
	assert_almost_eq(MindViceManager.get_current_lucidity(), 20.0, 0.001)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.FRACTURED)
	assert_true(MindViceManager.is_ui_lying())
	assert_signal_emitted_with_parameters(
		MindViceManager,
		"threshold_changed",
		[MindViceManager.ThresholdState.CRACKED, MindViceManager.ThresholdState.FRACTURED]
	)

	# Add 25 stress -> 0% -> COLLAPSE
	MindViceManager.add_synaptic_stress(25.0)
	assert_almost_eq(MindViceManager.get_current_lucidity(), 0.0, 0.001)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.COLLAPSE)
	assert_true(MindViceManager.is_ui_lying())
	assert_signal_emitted(MindViceManager, "collapse_triggered")

	# Recover stress -> back up to FRACTURED (25%)
	MindViceManager.recover_synaptic_stress(25.0)
	assert_almost_eq(MindViceManager.get_current_lucidity(), 20.0, 0.001)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.FRACTURED)


func test_mind_vice_bar_widget_syncs_with_autoload() -> void:
	var bar: MindViceBar = MIND_VICE_BAR_SCENE.instantiate() as MindViceBar
	assert_not_null(bar, "MindViceBar scene must instantiate cleanly.")
	add_child_autofree(bar)

	assert_true(bar.get_status_text().contains("LUCID"))

	MindViceManager.add_forgetfulness(25.0)
	MindViceManager.add_corruption(30.0)
	assert_true(bar.get_status_text().contains("CRACKED"))

	var ratios: Dictionary = bar.get_segment_ratios()
	assert_almost_eq(float(ratios["left_pressure"]), 30.0, 0.001)
	assert_almost_eq(float(ratios["lucidity"]), 45.0, 0.001)
	assert_almost_eq(float(ratios["forgetfulness"]), 25.0, 0.001)

	MindViceManager.add_synaptic_stress(30.0)
	assert_true(bar.get_status_text().contains("FRACTURED"))

	MindViceManager.add_synaptic_stress(20.0)
	assert_true(bar.get_status_text().contains("COLLAPSE"))
