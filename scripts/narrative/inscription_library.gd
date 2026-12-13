class_name InscriptionLibrary
extends RefCounted

const ENTRIES := {
	&"capilla_01": {
		"title": "Inscripción de la Capilla",
		"lines": [
			"«La Campana no llamó al pueblo. El pueblo se llamó a sí mismo a través de ella.»",
			"«Cuando dejó de sonar, descubrimos que éramos muchos con el mismo nombre.»",
		],
	},
	&"catedral_01": {
		"title": "Inscripción del Atrio",
		"lines": [
			"«El Coro Mudo canta lo que no puede recordar. Su boca no es una herida; es una puerta cerrada.»",
			"«No interrumpas su silencio. Es lo último que les queda.»",
		],
	},
	&"catacumbas_01": {
		"title": "Inscripción de las Catacumbas",
		"lines": [
			"«Aquí yacen los nombres que nadie reclamó.»",
			"«No llores por ellos: la ceniza ya lo hizo antes de que nacieras.»",
		],
	},
	&"santuario_01": {
		"title": "Inscripción del Santuario",
		"lines": [
			"«El Veedor que rompió la Campana fue el primero en ser perdonado.»",
			"«Tú llevas su velo. Decide si lo mereces.»",
		],
	},
}


static func get_entry(inscription_id: StringName) -> Dictionary:
	return ENTRIES.get(inscription_id, {}) as Dictionary
