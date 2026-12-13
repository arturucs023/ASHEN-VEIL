class_name SaveCodec
extends RefCounted

## Versioned, checksummed save envelope.
## The payload is stored as a JSON string so the checksum is computed over
## exactly the bytes that are validated on load.

const FORMAT_VERSION := 1


static func encode(payload: Dictionary) -> String:
	var payload_json := JSON.stringify(payload)
	var envelope := {
		"format": FORMAT_VERSION,
		"checksum": _sha256(payload_json),
		"payload": payload_json,
	}
	return JSON.stringify(envelope, "\t")


static func decode(text: String) -> Dictionary:
	var outer_json := JSON.new()
	if outer_json.parse(text) != OK:
		return {"ok": false, "error": "JSON inválido: %s" % outer_json.get_error_message()}

	var outer: Variant = outer_json.data
	if not outer is Dictionary:
		return {"ok": false, "error": "El guardado no contiene un objeto válido."}

	var envelope := outer as Dictionary
	var format_version := int(envelope.get("format", 0))
	if format_version != FORMAT_VERSION:
		return {"ok": false, "error": "Versión de guardado no soportada: %d" % format_version}

	var payload_json := str(envelope.get("payload", ""))
	var expected_checksum := str(envelope.get("checksum", ""))
	if payload_json.is_empty() or _sha256(payload_json) != expected_checksum:
		return {"ok": false, "error": "Checksum inválido: el guardado está corrupto."}

	var payload_json_parser := JSON.new()
	if payload_json_parser.parse(payload_json) != OK:
		return {"ok": false, "error": "El payload del guardado no es JSON válido."}
	var payload: Variant = payload_json_parser.data
	if not payload is Dictionary:
		return {"ok": false, "error": "El payload del guardado no es un objeto válido."}

	return {"ok": true, "data": payload as Dictionary}


static func _sha256(text: String) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(text.to_utf8_buffer())
	return context.finish().hex_encode()
