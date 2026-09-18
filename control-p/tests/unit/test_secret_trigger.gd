extends GutTest


func _make_trigger() -> SecretTrigger:
	var trigger: SecretTrigger = SecretTrigger.new()
	add_child_autoqfree(trigger)
	return trigger


func _make_player_body() -> Node3D:
	var body: Node3D = Node3D.new()
	add_child_autoqfree(body)
	body.add_to_group("player")
	return body


func test_discovered_emitted_when_player_enters() -> void:
	var trigger: SecretTrigger = _make_trigger()
	watch_signals(trigger)
	var body: Node3D = _make_player_body()
	trigger._on_body_entered(body)
	assert_signal_emitted(trigger, "discovered")
	assert_true(trigger.already_discovered)


func test_discovered_not_emitted_for_non_player() -> void:
	var trigger: SecretTrigger = _make_trigger()
	watch_signals(trigger)
	var body: Node3D = Node3D.new()
	add_child_autoqfree(body)
	trigger._on_body_entered(body)
	assert_signal_not_emitted(trigger, "discovered")
	assert_false(trigger.already_discovered)


func test_discovered_only_emitted_once() -> void:
	var trigger: SecretTrigger = _make_trigger()
	watch_signals(trigger)
	var body: Node3D = _make_player_body()
	trigger._on_body_entered(body)
	trigger._on_body_entered(body)
	assert_signal_emit_count(trigger, "discovered", 1)
