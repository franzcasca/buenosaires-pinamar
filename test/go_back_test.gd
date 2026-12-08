extends GdUnitTestSuite


func test_back_calls_the_screen_action_and_does_not_quit() -> void:
	var screen: Node = auto_free(Node.new())
	add_child(screen)
	var calls: Array[int] = []
	var go_back := GoBack.attach(screen, func() -> void: calls.append(1))
	assert_bool(get_tree().is_quit_on_go_back()).is_false()
	go_back.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	go_back.request()
	assert_int(calls.size()).is_equal(2)
	get_tree().set_quit_on_go_back(true)
