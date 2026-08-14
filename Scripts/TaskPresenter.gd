class_name TaskPresenter
extends RefCounted

## Formats a TaskManager instance dictionary for UI display.
## Returns {"title": String, "body": String}.
static func format(task: Dictionary) -> Dictionary:
	if task.is_empty():
		return {"title": "", "body": ""}
	var title: String = str(task.get("name", ""))
	var body: String = str(task.get("description", ""))
	var template_id: String = str(task.get("template_id", ""))
	if template_id == "check_on_employee" or title == "Check on Employee #":
		if task.has("worker_to_check") and task["worker_to_check"]:
			var worker_id = task["worker_to_check"].worker_identity.worker_id
			title = title + str(worker_id)
	elif template_id == "clean_up_mess_server_room" or template_id == "clean_up_mess_worker" \
			or title == "Clean Up the Mess on Floor #":
		if task.has("current_floor"):
			title = title + str(task["current_floor"])
	return {"title": title, "body": body}

static func apply_to_labels(task: Dictionary, title_label: Label, body_label: Label) -> void:
	var formatted := format(task)
	title_label.text = formatted["title"]
	body_label.text = formatted["body"]
