class_name GameServices
extends RefCounted

## Access to optional global services without compile-time autoload coupling.
## This keeps gameplay scripts runnable in headless test contexts where
## autoloads may not be initialized.


static func request_hitstop(context: Node, frames: int) -> void:
	if context == null:
		return
	var hitstop := context.get_node_or_null("/root/Hitstop")
	if hitstop != null and hitstop.has_method("request"):
		hitstop.request(frames)
