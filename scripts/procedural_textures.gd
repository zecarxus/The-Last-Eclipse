extends RefCounted

static var _material_cache: Dictionary = {}


static func get_forest_ground_material() -> StandardMaterial3D:
	if _material_cache.has("forest_ground"):
		return _material_cache["forest_ground"] as StandardMaterial3D

	var noise := _make_noise(4101, 0.055, 4)
	var detail := _make_noise(4109, 0.16, 2)
	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)

	for y in range(size):
		for x in range(size):
			var n := _tile_noise(noise, x, y, size) * 0.5 + 0.5
			var d := _tile_noise(detail, x, y, size) * 0.5 + 0.5
			# Dark mossy earth blended with pine needles and cool slate undertones.
			var moss := clampf(n * 1.15 - 0.15, 0.0, 1.0)
			var base_r := lerpf(0.052, 0.088, moss) * lerpf(0.82, 1.16, d)
			var base_g := lerpf(0.070, 0.132, moss) * lerpf(0.84, 1.18, d)
			var base_b := lerpf(0.068, 0.105, moss) * lerpf(0.88, 1.14, d)
			img.set_pixel(x, y, Color(base_r, base_g, base_b, 1.0))

	img.generate_mipmaps()
	var mat := _make_textured_material(img, 0.96, 0.0, Vector3(0.32, 0.32, 0.32), true)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_cache["forest_ground"] = mat
	return mat


static func get_gothic_stone_material(tint: Color = Color(1.0, 1.0, 1.0)) -> StandardMaterial3D:
	var key := "gothic_stone_%s" % tint.to_html(false)
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D

	var noise := _make_noise(5201, 0.08, 3)
	var moss_noise := _make_noise(5209, 0.045, 2)
	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)

	var rows := 4
	var cols := 2
	var row_h := float(size) / float(rows)
	var col_w := float(size) / float(cols)

	for y in range(size):
		var row_idx := int(floor(float(y) / row_h))
		var row_y := fmod(float(y), row_h)
		var stagger := (col_w * 0.5) if (row_idx % 2 == 1) else 0.0
		for x in range(size):
			var shifted_x := fmod(float(x) + stagger, float(size))
			var col_idx := int(floor(shifted_x / col_w))
			var col_x := fmod(shifted_x, col_w)

			var n := _tile_noise(noise, x, y, size) * 0.5 + 0.5
			var m := _tile_noise(moss_noise, x, y, size) * 0.5 + 0.5
			var block_hash := fmod(sin(float(row_idx * 17 + col_idx * 31)) * 43758.5453, 1.0)
			if block_hash < 0.0:
				block_hash += 1.0

			var is_mortar := row_y < 2.2 or col_x < 2.2
			var shade := lerpf(0.14, 0.25, n) * lerpf(0.84, 1.14, block_hash)
			if is_mortar:
				shade *= 0.48

			var r := shade * 0.86 * tint.r
			var g := shade * 0.92 * tint.g
			var b := shade * 1.04 * tint.b

			# Subtle lichen/moss creeping along damp stone faces.
			if m > 0.62 and not is_mortar:
				var moss_mix := clampf((m - 0.62) * 1.7, 0.0, 0.45)
				r = lerpf(r, 0.075, moss_mix)
				g = lerpf(g, 0.145, moss_mix)
				b = lerpf(b, 0.095, moss_mix)

			img.set_pixel(x, y, Color(r, g, b, 1.0))

	img.generate_mipmaps()
	var mat := _make_textured_material(img, 0.94, 0.02, Vector3(0.42, 0.42, 0.42), true)
	_material_cache[key] = mat
	return mat


static func get_pine_bark_material() -> StandardMaterial3D:
	if _material_cache.has("pine_bark"):
		return _material_cache["pine_bark"] as StandardMaterial3D

	var noise := _make_noise(6301, 0.11, 3)
	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)

	for y in range(size):
		for x in range(size):
			# Stretch vertically for deep pine bark furrows.
			var furrow := sin(float(x) * 0.45 + _tile_noise(noise, x, y, size) * 2.2) * 0.5 + 0.5
			var grain := _tile_noise(noise, x, y, size) * 0.5 + 0.5
			var v := lerpf(0.45, 1.05, furrow * 0.65 + grain * 0.35)
			img.set_pixel(x, y, Color(0.135 * v, 0.098 * v, 0.078 * v, 1.0))

	img.generate_mipmaps()
	var mat := _make_textured_material(img, 0.96, 0.0, Vector3(0.85, 0.45, 0.85), true)
	_material_cache["pine_bark"] = mat
	return mat


static func get_weathered_timber_material() -> StandardMaterial3D:
	if _material_cache.has("weathered_timber"):
		return _material_cache["weathered_timber"] as StandardMaterial3D

	var noise := _make_noise(7401, 0.09, 3)
	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)

	for y in range(size):
		var plank_seam := (y % 32) < 2
		for x in range(size):
			var streak := _tile_noise(noise, x / 3, y, size) * 0.5 + 0.5
			var v := lerpf(0.68, 1.15, streak)
			if plank_seam:
				v *= 0.48
			img.set_pixel(x, y, Color(0.165 * v, 0.118 * v, 0.082 * v, 1.0))

	img.generate_mipmaps()
	var mat := _make_textured_material(img, 0.91, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_material_cache["weathered_timber"] = mat
	return mat


static func get_dark_iron_material() -> StandardMaterial3D:
	if _material_cache.has("dark_iron"):
		return _material_cache["dark_iron"] as StandardMaterial3D

	var noise := _make_noise(8501, 0.14, 2)
	var size := 64
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			var n := _tile_noise(noise, x, y, size) * 0.5 + 0.5
			var v := lerpf(0.75, 1.18, n)
			img.set_pixel(x, y, Color(0.19 * v, 0.21 * v, 0.24 * v, 1.0))

	img.generate_mipmaps()
	var mat := _make_textured_material(img, 0.42, 0.68, Vector3(1.0, 1.0, 1.0), true)
	_material_cache["dark_iron"] = mat
	return mat


static func _make_noise(seed_val: int, freq: float, octaves: int) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = seed_val
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = freq
	noise.fractal_octaves = octaves
	return noise


static func _tile_noise(noise: FastNoiseLite, x: int, y: int, period: int) -> float:
	# Blend 2x2 wrapped coordinates so the texture tiles without visible seams.
	var fx := float(x)
	var fy := float(y)
	var fp := float(period)
	var u := fx / fp
	var v := fy / fp
	var n00 := noise.get_noise_2d(fx, fy)
	var n10 := noise.get_noise_2d(fx - fp, fy)
	var n01 := noise.get_noise_2d(fx, fy - fp)
	var n11 := noise.get_noise_2d(fx - fp, fy - fp)
	var nx0 := lerpf(n00, n10, u)
	var nx1 := lerpf(n01, n11, u)
	return lerpf(nx0, nx1, v)


static func _make_textured_material(
	img: Image,
	roughness_val: float,
	metallic_val: float,
	uv_scale: Vector3,
	triplanar: bool
) -> StandardMaterial3D:
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar = triplanar
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat


static func get_soft_mist_material(tint: Color = Color(0.28, 0.24, 0.56, 0.16)) -> StandardMaterial3D:
	var key := "soft_mist_%s" % tint.to_html(true)
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D

	var size := 64
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(size) * 0.5, float(size) * 0.5)
	for y in range(size):
		for x in range(size):
			var dist := Vector2(float(x), float(y)).distance_to(center) / (float(size) * 0.5)
			var falloff := pow(clampf(1.0 - dist, 0.0, 1.0), 2.4)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, tint.a * falloff))

	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_cache[key] = mat
	return mat


static func get_eclipse_corona_material() -> StandardMaterial3D:
	if _material_cache.has("eclipse_corona"):
		return _material_cache["eclipse_corona"] as StandardMaterial3D

	var size := 128
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(size) * 0.5, float(size) * 0.5)
	for y in range(size):
		for x in range(size):
			var d := Vector2(float(x), float(y)).distance_to(center) / (float(size) * 0.5)
			# Sharp eclipsed core at d < 0.34, glowing violet-magenta/cobalt corona around rim.
			var ring := exp(-pow((d - 0.37) * 9.5, 2.0))
			var outer_halo := pow(clampf(1.0 - d, 0.0, 1.0), 3.2) * 0.45
			var core_mask := smoothstep(0.32, 0.36, d)
			var alpha := clampf((ring + outer_halo) * core_mask, 0.0, 1.0)
			var col := Color(0.76, 0.44, 0.88).lerp(Color(0.42, 0.58, 0.98), clampf(d * 1.3, 0.0, 1.0))
			img.set_pixel(x, y, Color(col.r, col.g, col.b, alpha))

	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_cache["eclipse_corona"] = mat
	return mat
