## Sends ideas to the family's form. Each idea is saved on the phone first
## (a queue in user://), so none is lost without signal, and leaves the
## queue only once Google says it got it. Ideas go one at a time, oldest
## first; the queue is tried again when the game opens and after each idea.
class_name IdeaSender
extends Node

## Google answered, but not with 200: the form is broken or closed. The idea
## stays in the queue.
signal failed

## What came of sending an idea
enum Outcome { SENT, OFFLINE, ERROR }

## Where ideas wait until Google gets them
const QUEUE_PATH := "user://ideas_pendientes.json"
## Seconds before giving up on an answer (the idea stays in the queue)
const TIMEOUT := 10.0

## Where the ideas go
var config: IdeaConfig
## File of the queue (tests point it elsewhere)
var queue_path := QUEUE_PATH
## Does the POST: (url: String, headers: PackedStringArray, body: String,
## done: Callable(result: int, code: int)) -> void. By default, HTTPRequest.
var transport: Callable

## The one sender of the game, hanging from the root so it outlives screens
static var _shared: IdeaSender

## Ideas not yet sent, each {"idea": ..., "autor": ...}
var _queue: Array[Dictionary] = []
var _busy := false


## The game's sender for this form, made the first time; it sends what was
## waiting as soon as it is in the tree
static func shared(tree: SceneTree, p_config: IdeaConfig) -> IdeaSender:
	if _shared == null or not is_instance_valid(_shared):
		_shared = IdeaSender.new()
		_shared.name = "IdeaSender"
		_shared.setup(p_config)
		tree.root.add_child.call_deferred(_shared)
	return _shared


## How an answer from HTTPRequest reads: got, no signal, or a real error
static func outcome(result: int, code: int) -> Outcome:
	if result == HTTPRequest.RESULT_SUCCESS:
		return Outcome.SENT if code == 200 else Outcome.ERROR
	if result in [HTTPRequest.RESULT_CANT_RESOLVE, HTTPRequest.RESULT_CANT_CONNECT,
			HTTPRequest.RESULT_CONNECTION_ERROR, HTTPRequest.RESULT_NO_RESPONSE,
			HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR, HTTPRequest.RESULT_TIMEOUT]:
		return Outcome.OFFLINE
	return Outcome.ERROR


## The form's fields for this idea and author, as a POST body
static func body(p_config: IdeaConfig, idea: String, author: String) -> String:
	return "%s=%s&%s=%s" % [p_config.idea_entry, idea.uri_encode(),
		p_config.author_entry, author.uri_encode()]


## Where to send, and the queue already saved
func setup(p_config: IdeaConfig, p_queue_path: String = QUEUE_PATH) -> void:
	config = p_config
	queue_path = p_queue_path
	_queue = _load_queue()


func _ready() -> void:
	flush()


## Ideas still waiting, oldest first
func pending() -> Array[Dictionary]:
	return _queue.duplicate()


## Saves the idea right away and tries to send the queue
func add(idea: String, author: String) -> void:
	_queue.append({"idea": idea, "autor": author})
	_save_queue()
	flush()


## Sends the oldest idea waiting, if any and none is on its way
func flush() -> void:
	if _busy or _queue.is_empty() or config == null or not is_inside_tree():
		return
	_busy = true
	var entry := _queue[0]
	var send := transport if transport.is_valid() else _post
	send.call(config.form, PackedStringArray(["Content-Type: application/x-www-form-urlencoded"]),
		body(config, str(entry.get("idea", "")), str(entry.get("autor", ""))), _on_done)


func _on_done(result: int, code: int) -> void:
	_busy = false
	match outcome(result, code):
		Outcome.SENT:
			_queue.remove_at(0)
			_save_queue()
			flush()
		Outcome.OFFLINE:
			pass
		Outcome.ERROR:
			push_warning("Idea not sent: result %d, code %d" % [result, code])
			failed.emit()


func _post(url: String, headers: PackedStringArray, p_body: String, done: Callable) -> void:
	var request := HTTPRequest.new()
	request.timeout = TIMEOUT
	add_child(request)
	request.request_completed.connect(
		func(result: int, code: int, _headers: PackedStringArray, _answer: PackedByteArray) -> void:
			request.queue_free()
			done.call(result, code))
	var error := request.request(url, headers, HTTPClient.METHOD_POST, p_body)
	if error != OK:
		request.queue_free()
		done.call(HTTPRequest.RESULT_CANT_CONNECT if error == ERR_CANT_CONNECT else HTTPRequest.RESULT_REQUEST_FAILED, 0)


func _load_queue() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if not FileAccess.file_exists(queue_path):
		return found
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(queue_path))
	if not data is Array:
		push_warning("Idea queue skipped: %s is not a list" % queue_path)
		return found
	for entry: Variant in data:
		if entry is Dictionary:
			found.append(entry as Dictionary)
	return found


func _save_queue() -> void:
	var file := FileAccess.open(queue_path, FileAccess.WRITE)
	if file == null:
		push_warning("Idea queue not saved: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(_queue, "\t"))
