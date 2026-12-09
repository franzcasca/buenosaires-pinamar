extends GdUnitTestSuite

const QUEUE := "user://test_ideas_pendientes.json"

## Bodies the fake transport got, and its callbacks to answer them
var _bodies: Array[String] = []
var _answers: Array[Callable] = []


func before_test() -> void:
	_bodies.clear()
	_answers.clear()
	DirAccess.remove_absolute(QUEUE)


func after_test() -> void:
	DirAccess.remove_absolute(QUEUE)


func _sender() -> IdeaSender:
	var sender: IdeaSender = auto_free(IdeaSender.new())
	sender.setup(IdeaConfig.load_from("res://test/fixtures/ideas/ok.json"), QUEUE)
	sender.transport = func(_url: String, _headers: PackedStringArray, body: String, done: Callable) -> void:
		_bodies.append(body)
		_answers.append(done)
	add_child(sender)
	return sender


func _answer(result: int, code: int) -> void:
	(_answers.pop_front() as Callable).call(result, code)


func test_reads_answers_as_got_no_signal_or_error() -> void:
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_SUCCESS, 200)).is_equal(IdeaSender.Outcome.SENT)
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_SUCCESS, 404)).is_equal(IdeaSender.Outcome.ERROR)
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_CANT_RESOLVE, 0)).is_equal(IdeaSender.Outcome.OFFLINE)
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_CANT_CONNECT, 0)).is_equal(IdeaSender.Outcome.OFFLINE)
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_TIMEOUT, 0)).is_equal(IdeaSender.Outcome.OFFLINE)
	assert_int(IdeaSender.outcome(HTTPRequest.RESULT_REQUEST_FAILED, 0)).is_equal(IdeaSender.Outcome.ERROR)


func test_the_body_has_both_fields_encoded() -> void:
	var config := IdeaConfig.load_from("res://test/fixtures/ideas/ok.json")
	assert_str(IdeaSender.body(config, "Un perro & un gato", "Rosa María")) \
		.is_equal("entry.111=Un%20perro%20%26%20un%20gato&entry.222=Rosa%20Mar%C3%ADa")


func test_an_idea_is_saved_before_it_goes_and_leaves_once_google_gets_it() -> void:
	var sender := _sender()
	sender.add("Un perro en la ruta", "Rosa")
	assert_int(_bodies.size()).is_equal(1)
	assert_bool(FileAccess.file_exists(QUEUE)).is_true()
	assert_int(sender.pending().size()).is_equal(1)
	_answer(HTTPRequest.RESULT_SUCCESS, 200)
	assert_array(sender.pending()).is_empty()
	var again: IdeaSender = auto_free(IdeaSender.new())
	again.setup(null, QUEUE)
	assert_array(again.pending()).is_empty()


func test_without_signal_the_idea_waits_and_goes_with_the_next() -> void:
	var sender := _sender()
	sender.add("Primera", "Rosa")
	_answer(HTTPRequest.RESULT_CANT_RESOLVE, 0)
	assert_int(sender.pending().size()).is_equal(1)
	sender.add("Segunda", "Tito")
	assert_str(_bodies[1]).contains("Primera")
	_answer(HTTPRequest.RESULT_SUCCESS, 200)
	assert_str(_bodies[2]).contains("Segunda")
	_answer(HTTPRequest.RESULT_SUCCESS, 200)
	assert_array(sender.pending()).is_empty()


func test_one_at_a_time() -> void:
	var sender := _sender()
	sender.add("Primera", "Rosa")
	sender.add("Segunda", "Tito")
	assert_int(_bodies.size()).is_equal(1)


func test_a_bad_answer_keeps_the_idea_and_says_so() -> void:
	var sender := _sender()
	var failures: Array[int] = [0]
	sender.failed.connect(func() -> void: failures[0] += 1)
	sender.add("Un perro en la ruta", "Rosa")
	_answer(HTTPRequest.RESULT_SUCCESS, 400)
	assert_int(failures[0]).is_equal(1)
	assert_int(sender.pending().size()).is_equal(1)


func test_what_was_waiting_goes_when_the_game_opens() -> void:
	var first := _sender()
	first.add("Guardada", "Rosa")
	_answer(HTTPRequest.RESULT_TIMEOUT, 0)
	remove_child(first)
	_bodies.clear()
	var second := _sender()
	assert_int(_bodies.size()).is_equal(1)
	assert_str(_bodies[0]).contains("Guardada")
	_answer(HTTPRequest.RESULT_SUCCESS, 200)
	assert_array(second.pending()).is_empty()
