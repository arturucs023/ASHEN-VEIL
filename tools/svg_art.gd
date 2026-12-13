class_name SvgArt
extends RefCounted

## SVG source -> crisp PNG pipeline.
## SVGs are authored with integer coordinates and crispEdges; after
## rasterization the result is snapped to a fixed pixel-art palette and the
## alpha is thresholded. SVG is the source format, PNG is the runtime asset.


static func document(width: int, height: int, body: String, defs: String = "") -> String:
	var definition_block := "<defs>%s</defs>" % defs if not defs.is_empty() else ""
	return (
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" shape-rendering="crispEdges">%s%s</svg>'
		% [width, height, width, height, definition_block, body]
	)


static func rect(x: float, y: float, width: float, height: float, color: Color) -> String:
	return '<rect x="%s" y="%s" width="%s" height="%s" %s/>' % [_n(x), _n(y), _n(width), _n(height), _fill(color)]


static func circle(cx: float, cy: float, radius: float, color: Color) -> String:
	return '<circle cx="%s" cy="%s" r="%s" %s/>' % [_n(cx), _n(cy), _n(radius), _fill(color)]


static func ellipse(cx: float, cy: float, rx: float, ry: float, color: Color) -> String:
	return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" %s/>' % [_n(cx), _n(cy), _n(rx), _n(ry), _fill(color)]


static func path(d: String, color: Color) -> String:
	return '<path d="%s" %s/>' % [d, _fill(color)]


static func stroke_path(d: String, color: Color, width: float = 1.0) -> String:
	return '<path d="%s" fill="none" stroke="#%s" stroke-width="%s" stroke-linecap="square" stroke-linejoin="miter"%s/>' % [
		d, color.to_html(false), _n(width), _stroke_opacity(color)
	]


static func line(x1: float, y1: float, x2: float, y2: float, color: Color, width: float = 1.0) -> String:
	return '<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#%s" stroke-width="%s" stroke-linecap="square"%s/>' % [
		_n(x1), _n(y1), _n(x2), _n(y2), color.to_html(false), _n(width), _stroke_opacity(color)
	]


static func polygon(points: Array[Vector2], color: Color) -> String:
	var parts: Array[String] = []
	for point in points:
		parts.append("%s,%s" % [_n(point.x), _n(point.y)])
	return '<polygon points="%s" %s/>' % [" ".join(parts), _fill(color)]


static func text(x: float, y: float, value: String, color: Color, size: int = 12) -> String:
	return '<text x="%s" y="%s" font-family="serif" font-size="%d" fill="#%s">%s</text>' % [
		_n(x), _n(y), size, color.to_html(false), value
	]


static func rasterize(svg: String, path: String, palette: Array[Color], alpha_threshold: float = 0.5) -> void:
	var image := Image.new()
	var error := image.load_svg_from_string(svg, 1.0)
	if error != OK:
		push_error("SvgArt: no se pudo rasterizar %s (error %d)" % [path, error])
		return

	snap_palette(image, palette, alpha_threshold)

	var absolute := ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	var save_error := image.save_png(absolute)
	if save_error != OK:
		push_error("SvgArt: no se pudo guardar %s (error %d)" % [path, save_error])


static func snap_palette(image: Image, palette: Array[Color], alpha_threshold: float = 0.5) -> void:
	var cache: Dictionary = {}
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var color := image.get_pixel(x, y)
			if color.a < alpha_threshold:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			if palette.is_empty():
				color.a = 1.0
				image.set_pixel(x, y, color)
				continue

			var key := (int(color.r * 31.0) << 10) | (int(color.g * 31.0) << 5) | int(color.b * 31.0)
			var nearest := cache.get(key, Color(-1, -1, -1, -1)) as Color
			if nearest.r < 0.0:
				nearest = _nearest_color(color, palette)
				cache[key] = nearest
			nearest.a = 1.0
			image.set_pixel(x, y, nearest)


static func palette(colors: Array[String]) -> Array[Color]:
	var result: Array[Color] = []
	for value in colors:
		result.append(Color(value))
	return result


static func _nearest_color(color: Color, palette: Array[Color]) -> Color:
	var best := palette[0]
	var best_distance := INF
	for candidate in palette:
		var dr := color.r - candidate.r
		var dg := color.g - candidate.g
		var db := color.b - candidate.b
		var distance := dr * dr + dg * dg + db * db
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


static func _n(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.2f" % value


static func _fill(color: Color) -> String:
	var result := 'fill="#%s"' % color.to_html(false)
	if color.a < 0.999:
		result += ' fill-opacity="%.3f"' % color.a
	return result


static func _stroke_opacity(color: Color) -> String:
	if color.a < 0.999:
		return ' stroke-opacity="%.3f"' % color.a
	return ""
