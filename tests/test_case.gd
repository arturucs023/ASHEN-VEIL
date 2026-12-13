class_name TestCase
extends RefCounted

## Minimal test base used by the Phase 0 harness.
## Test methods must start with "test_" and record failures through these helpers.

var failures: Array[String] = []


func assert_true(condition: bool, message: String = "") -> void:
	if not condition:
		failures.append(message if message != "" else "Se esperaba true.")


func assert_false(condition: bool, message: String = "") -> void:
	if condition:
		failures.append(message if message != "" else "Se esperaba false.")


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		var detail := "Se esperaba %s, se obtuvo %s." % [str(expected), str(actual)]
		failures.append("%s %s" % [message, detail] if message != "" else detail)


func assert_not_null(value: Variant, message: String = "") -> void:
	if value == null:
		failures.append(message if message != "" else "Se esperaba un valor no nulo.")


func assert_approx(actual: float, expected: float, epsilon: float = 0.001, message: String = "") -> void:
	if absf(actual - expected) > epsilon:
		var detail := "Se esperaba ~%f, se obtuvo %f (epsilon %f)." % [expected, actual, epsilon]
		failures.append("%s %s" % [message, detail] if message != "" else detail)
