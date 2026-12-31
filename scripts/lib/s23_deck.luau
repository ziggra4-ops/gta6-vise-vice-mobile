--!nonstrict
-- Samsung Galaxy S23 Ultra (19.0:9) — Seamless Dual-RT One UI 7 Bottom Dock
-- Always active when the S23 Ultra is out. Zero radio, zero dock toggle, zero extra touch dot.
--   TOP (prop_am_smartphone_01a #1 -> RT 35):    live stock interactive phone OS (full top edge)
--   BOT (prop_am_smartphone_01a #2 -> RT 32767): passive One UI 7 widgets over seamless wallpaper continuation
--   Alt + W: cycle bottom wallpaper continuation (sunset_1..4, neon_1..4, custom dark gray #1C1E24)

local Glyphs = require("ober_glyphs")

local M = {}

local SPRITE = "GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV"
local SIG    = "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->"

local TW, TH   = 690, 1226
local DOCK_Y0  = 979              -- exact pixel where TOP bottom (-0.05396) meets BOT
local DOCK_H   = TH - DOCK_Y0     -- 247 px (27.20 mm)

-- Tight parallax-free alignment to s23_ultra.zdr (77.60 x 163.43 x 8.20 mm, offset_y=-0.0056 -> rim=-0.00970):
--   TOP top edge  = +0.07716 + 0.0040 = +0.08116 (0.55 mm INSIDE +0.08171 top rim -> zero overhang!)
--   BOT bot edge  = -0.05796 - 0.0232 = -0.08116 (0.55 mm INSIDE -0.08171 bot rim -> zero overhang!)
local DUAL_TOP_OFF = { 0.0, -0.0010,  0.0040 }
local DUAL_BOT_OFF = { 0.0, -0.0008, -0.0232 }

local WP_EXT_LIST = {
	{ id = "sunset_1", path = "media/s23_wp_ext_sunset_1.png", name = "s23_wp_s1", label = "Burgundy Silk" },
	{ id = "sunset_2", path = "media/s23_wp_ext_sunset_2.png", name = "s23_wp_s2", label = "Wine Rose Gold" },
	{ id = "sunset_3", path = "media/s23_wp_ext_sunset_3.png", name = "s23_wp_s3", label = "Sunset Burgundy" },
	{ id = "sunset_4", path = "media/s23_wp_ext_sunset_4.png", name = "s23_wp_s4", label = "Dusk Plum" },
	{ id = "neon_1",   path = "media/s23_wp_ext_neon_1.png",   name = "s23_wp_n1", label = "Midnight Galaxy" },
	{ id = "neon_2",   path = "media/s23_wp_ext_neon_2.png",   name = "s23_wp_n2", label = "Crimson Indigo" },
	{ id = "neon_3",   path = "media/s23_wp_ext_neon_3.png",   name = "s23_wp_n3", label = "Vice Sapphire" },
	{ id = "neon_4",   path = "media/s23_wp_ext_neon_4.png",   name = "s23_wp_n4", label = "Velvet Orchid" },
	{ id = "custom",   path = nil,                             name = nil,         label = "Dark Gray (Custom)" },
}

-- Convert sRGB 0..255 -> linear 0..255 to compensate RT 32767 (DXGI format 28 UNORM) 1/2.2 display lift!
local function lin(c)
	return {
		math.floor(((c[1] / 255.0) ^ 2.2) * 255.0 + 0.5),
		math.floor(((c[2] / 255.0) ^ 2.2) * 255.0 + 0.5),
		math.floor(((c[3] / 255.0) ^ 2.2) * 255.0 + 0.5),
	}
end

local C = {
	white   = { 255, 255, 255 },
	dark    = lin({ 22,  26,  40  }),
	muted   = lin({ 68,  82,  106 }),
	wblue   = lin({ 92,  143, 245 }), -- One UI 7 Weather royal blue
	wblue_n = lin({ 46,  74,  156 }), -- Night Weather deep indigo
	pill    = lin({ 214, 232, 250 }), -- One UI 7 ice-blue capsule pill
	pink    = lin({ 238, 76,  128 }), -- Samsung Health Pulse ring
	green   = lin({ 28,  192, 118 }), -- HP / Cash ring
	blue    = lin({ 48,  132, 244 }), -- Armor ring
	amber   = lin({ 255, 208, 42  }), -- Sun
	cyan    = lin({ 136, 214, 255 }), -- Rain drops
	fallbk  = lin({ 28,  30,  36  }), -- Dark gray fallback for unknown custom wallpapers
	navcut  = lin({ 20,  14,  28  }), -- Matching dark inner cutout for Home icon
	-- Google Pixel / Material You palette (pre-linearized for RT 32767)
	px_bg   = lin({ 24,  28,  36  }), -- Material You Obsidian card
	px_atg  = lin({ 215, 245, 247 }), -- Pixel Weather iconic pale ice-aqua pebble
	px_teal = lin({ 20,  109, 114 }), -- Pixel Weather deep teal numeral ink
	px_pill = lin({ 211, 227, 253 }), -- Material You sky tonal scallop
	px_mint = lin({ 194, 240, 216 }), -- Material You sage/mint 4-lobe clover
	px_ink  = lin({ 18,  28,  44  }), -- Deep tonal ink on light pills
	px_sub  = lin({ 52,  68,  92  }), -- Secondary tonal ink
	px_dot  = lin({ 124, 178, 252 }), -- Pixel accent blue
	px_red  = lin({ 238, 92,  122 }), -- Pixel heart accent
}

local WEATHER_LABELS = {}
local function init_weather_labels()
	if next(WEATHER_LABELS) ~= nil or type(vise.joaat) ~= "function" then return end
	local list = {
		{ "EXTRASUNNY", "SUNNY" },
		{ "CLEAR",      "CLEAR" },
		{ "CLOUDS",     "CLOUDY" },
		{ "OVERCAST",   "OVERCAST" },
		{ "RAIN",       "RAIN" },
		{ "THUNDER",    "STORM" },
		{ "CLEARING",   "CLEARING" },
		{ "FOGGY",      "FOG" },
		{ "SMOG",       "HAZE" },
		{ "LIGHTSNOW",  "SNOW" },
		{ "BLIZZARD",   "STORM" },
		{ "NEUTRAL",    "MILD" },
	}
	for _, it in ipairs(list) do
		local ok, h = pcall(vise.joaat, it[1])
		if ok and type(h) == "number" then WEATHER_LABELS[h] = it[2] end
	end
end

local FACES = Glyphs.faces
local pics = {}
local pics_tried = false

local ST = {
	t = 0.0,
	tel_t = 999.0,
	wp_ext_idx = 1,
	wp_loaded = false,
	prev_vk = {},

	rt_top = -1,
	rt_bot = -1,
	rt_top_ent = nil,
	rt_bot_ent = nil,
	rt_top_linked = false,
	rt_bot_linked = false,
	rt_drawn = 0,
	was_duck = false,

	scr_hash = nil,
	scr_valid = nil,
	scr_warned = false,
	scr_req = 0,
	scr_req_slot = 0,
	scr_top = nil,
	scr_bot = nil,
	scr_parent = nil,

	hp_pct = 100,
	arm_pct = 0,
	bpm = 72,
	bpm_smooth = 72.0,
	ped_spd = 0.0,
	is_shooting = false,
	in_veh = false,
	speed_kmh = 0,
	temp_c = 25,
	hour = 12,
	is_night = false,
	weather_lbl = "CLEAR",
	weather_logged = false,
	cash = 0,
	bank_cash = nil,
	wallet_cash = nil,
}

local function log(msg)
	if type(vise.log) == "function" then
		pcall(vise.log, "[s23_deck] " .. msg)
	end
end

local function ncall(name, sig, ...)
	return pcall(vise.native.call, name, sig, ...)
end

local function exists(h)
	if h == nil or not vise.native.handle_valid(h) then return false end
	local ok, ex = ncall("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
	return ok and ex == true
end

local function key_down(vk)
	if not vise.input or type(vise.input.is_key_down) ~= "function" then return false end
	local ok, d = pcall(vise.input.is_key_down, vk)
	return ok and d == true
end

local function key_pressed(vk)
	local is_d = key_down(vk)
	local was_d = (ST.prev_vk[vk] == true)
	ST.prev_vk[vk] = is_d
	return is_d and not was_d
end

local function load_wp_pref()
	if ST.wp_loaded then return end
	ST.wp_loaded = true
	if vise.storage and type(vise.storage.get) == "function" then
		local ok, v = pcall(vise.storage.get, "s23_wp_ext_idx")
		if ok and type(v) == "number" and v >= 1 and v <= #WP_EXT_LIST then
			ST.wp_ext_idx = math.floor(v)
		end
	end
end

local function save_wp_pref()
	if vise.storage and type(vise.storage.set) == "function" then
		pcall(vise.storage.set, "s23_wp_ext_idx", ST.wp_ext_idx)
	end
end

local function load_pic(path, name, w, h)
	local g = vise.gameui
	if g == nil or g.picture_load == nil then return end
	local ok, key, err = pcall(g.picture_load, path, name)
	if ok and key then
		pics[name] = { key = tostring(key), hash = vise.joaat(name), w = w, h = h }
	else
		log(string.format("sprite %s not loaded: %s", name, tostring(ok and err or key)))
	end
end

local function ensure_pics()
	if pics_tried then return end
	pics_tried = true
	load_pic("media/ober_px.png", "s23_deck_px", 8, 8)
	load_pic("media/ober_round.png", "s23_deck_round", 256, 256)
	load_pic("media/ober_glyphs.png", "s23_deck_glyphs", Glyphs.width, Glyphs.height)
	load_pic("media/px_shape_pebble.png", "px_pebble", 256, 256)
	load_pic("media/px_shape_scallop.png", "px_scallop", 256, 256)
	load_pic("media/px_shape_clover.png", "px_clover", 256, 256)
	for _, it in ipairs(WP_EXT_LIST) do
		if it.path ~= nil and it.name ~= nil then
			load_pic(it.path, it.name, TW, DOCK_H)
		end
	end
end

local function pics_ready()
	return pics.s23_deck_px ~= nil and pics.s23_deck_round ~= nil and pics.s23_deck_glyphs ~= nil
end

local function fmt_money(n)
	local s = tostring(math.floor(math.max(0, n or 0)))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return "$" .. out
end

local function utf8_codes(s)
	local out = {}
	local i, n = 1, #s
	while i <= n do
		local b = string.byte(s, i)
		if b < 0x80 then
			table.insert(out, b); i = i + 1
		elseif b >= 0xC2 and b <= 0xDF and i < n then
			table.insert(out, (b - 0xC0) * 64 + (string.byte(s, i + 1) - 0x80)); i = i + 2
		elseif b >= 0xE0 and b <= 0xEF and i + 1 < n then
			table.insert(out, (b - 0xE0) * 4096 + (string.byte(s, i + 1) - 0x80) * 64 + (string.byte(s, i + 2) - 0x80)); i = i + 3
		else
			i = i + (b >= 0xF0 and 4 or 1)
		end
	end
	return out
end

local function glyph_code(code)
	if code == 0x0406 then return 0x0049 elseif code == 0x0456 then return 0x0069 end -- Ukrainian І/і -> pixel-identical I/i
	return code
end

local function r_twidth(s, weight, sz)
	local f = FACES[weight] or FACES.bold
	if not f then return 0 end
	local w, last = 0, 0
	for _, raw_c in ipairs(utf8_codes(s)) do
		local code = glyph_code(raw_c)
		local g = f.glyphs[code]
		if g ~= nil then
			w = w + g[7] + (f.kern[last * 65536 + code] or 0)
			last = code
		end
	end
	return w * sz / f.px
end

local function r_fit_sz(s, weight, max_sz, max_w)
	local w = r_twidth(s, weight, max_sz)
	return (w > max_w and w > 0) and math.max(12, max_sz * max_w / w) or max_sz
end

local function r_spr(p, x, y, w, h, c, a, u1, v1, u2, v2)
	ncall(SPRITE, SIG, p.key, p.hash, (x + w * 0.5) / TW, (y + h * 0.5) / TH, w / TW, h / TH, 0,
		c[1], c[2], c[3], math.floor((a or 1) * 255 + 0.5), u1, v1, u2, v2)
end

local function r_rect(x, y, w, h, c, a)
	r_spr(pics.s23_deck_px, x, y, w, h, c, a or 1, 0.25, 0.25, 0.75, 0.75)
end

local function r_circ(cx, cy, rad, c, a)
	r_spr(pics.s23_deck_round, cx - rad, cy - rad, rad * 2, rad * 2, c, a or 1, 0, 0, 1, 1)
end

local function r_rrect(x, y, w, h, rad, c, a)
	rad = math.min(rad, w * 0.5, h * 0.5)
	local p = pics.s23_deck_round
	r_spr(p, x, y, rad, rad, c, a, 0, 0, 0.5, 0.5)
	r_spr(p, x + w - rad, y, rad, rad, c, a, 0.5, 0, 1, 0.5)
	r_spr(p, x, y + h - rad, rad, rad, c, a, 0, 0.5, 0.5, 1)
	r_spr(p, x + w - rad, y + h - rad, rad, rad, c, a, 0.5, 0.5, 1, 1)
	if w > rad * 2 then r_rect(x + rad, y, w - rad * 2, h, c, a) end
	if h > rad * 2 then
		r_rect(x, y + rad, rad, h - rad * 2, c, a)
		r_rect(x + w - rad, y + rad, rad, h - rad * 2, c, a)
	end
end

local function r_text(x, y_mid, s, weight, sz, c, a, align)
	local f = FACES[weight] or FACES.bold
	local gp = pics.s23_deck_glyphs
	if not f or not gp then return end
	local sc = sz / f.px
	local w = r_twidth(s, weight, sz)
	local pen = (align == "right") and (x - w) or ((align == "center") and (x - w * 0.5) or x)
	local y_top = y_mid + sz * 0.727 * 0.5 - f.ascent * sc
	local aw, ah = Glyphs.width, Glyphs.height
	local last = 0
	for _, raw_c in ipairs(utf8_codes(s)) do
		local code = glyph_code(raw_c)
		local g = f.glyphs[code]
		if g ~= nil then
			pen = pen + (f.kern[last * 65536 + code] or 0) * sc
			last = code
			if g[3] > 0 and g[4] > 0 then
				r_spr(gp, pen + g[5] * sc, y_top + g[6] * sc, g[3] * sc, g[4] * sc, c, a or 1,
					g[1] / aw, g[2] / ah, (g[1] + g[3]) / aw, (g[2] + g[4]) / ah)
			end
			pen = pen + g[7] * sc
		end
	end
end

local function cleanup_scr_req()
	if ST.scr_req ~= nil and ST.scr_req > 0 then
		ncall("VISE::_CREATE_RELEASE", "u32->b", ST.scr_req)
	end
	ST.scr_req = 0
	ST.scr_req_slot = 0
end

local function delete_ent_safe(ent)
	if ent ~= nil and exists(ent) then
		ncall("ENTITY::DETACH_ENTITY", "h,b,b->", ent, false, false)
		ncall("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ent, true, true)
		local b = buffer.fromstring(ent)
		ncall("ENTITY::DELETE_ENTITY", "buf->", b)
	end
end

local function cleanup_scr_ent()
	cleanup_scr_req()
	delete_ent_safe(ST.scr_top)
	delete_ent_safe(ST.scr_bot)
	ST.scr_top = nil
	ST.scr_bot = nil
	ST.scr_parent = nil
end

local function detach_rt()
	if ST.rt_top >= 1000 then ncall("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", ST.rt_top) end
	if ST.rt_bot >= 1000 then ncall("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", ST.rt_bot) end
	ST.rt_top = -1
	ST.rt_bot = -1
	ST.rt_top_ent = nil
	ST.rt_bot_ent = nil
	ST.rt_top_linked = false
	ST.rt_bot_linked = false
	ST.rt_drawn = 0
	cleanup_scr_ent()
end

local function ensure_dual_ents(ped, hand_ent)
	if ST.scr_parent ~= nil and ST.scr_parent ~= hand_ent then
		cleanup_scr_ent()
	end
	if ST.scr_top ~= nil and not exists(ST.scr_top) then ST.scr_top = nil end
	if ST.scr_bot ~= nil and not exists(ST.scr_bot) then ST.scr_bot = nil end
	if ST.scr_top ~= nil and ST.scr_bot ~= nil then
		ncall("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.scr_top, true)
		ncall("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.scr_bot, true)
		return ST.scr_top, ST.scr_bot
	end

	if ST.scr_hash == nil then
		ST.scr_hash = "0x547bacfc5ec2c36f" -- prop_am_smartphone_01a_prologue (dedicated screen-only) -- vise-validate: model-hash
	end
	if ST.scr_valid ~= true then
		local ok, v = ncall("STREAMING::IS_MODEL_VALID", "u64->b", ST.scr_hash)
		ST.scr_valid = (ok and v == true)
		if not ST.scr_valid then
			if not ST.scr_warned then
				ST.scr_warned = true
				log("01a model INVALID! hash=" .. tostring(ST.scr_hash))
			end
			return nil, nil
		end
	end
	local okl, loaded = ncall("STREAMING::HAS_MODEL_LOADED", "u64->b", ST.scr_hash)
	if not (okl and loaded == true) then
		ncall("STREAMING::REQUEST_MODEL", "u64->", ST.scr_hash)
		return nil, nil
	end

	if ST.scr_req > 0 then
		local okr, state, obj = ncall("VISE::_CREATE_RESULT", "u32->i32,h", ST.scr_req)
		if not okr then cleanup_scr_req(); return nil, nil end
		if state == 1 then return nil, nil end
		local slot = ST.scr_req_slot
		cleanup_scr_req()
		if state == 2 and exists(obj) then
			local off = (slot == 1) and DUAL_TOP_OFF or DUAL_BOT_OFF
			ncall("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", obj, false, false, false)
			ncall("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", obj, ped, true)
			ncall("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", ped, obj, true)
			ncall("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->",
				obj, hand_ent, -1, off[1], off[2], off[3],
				0.0, 0.0, 0.0, false, false, false, false, 2)
			ncall("ENTITY::SET_ENTITY_VISIBLE", "h,b->", obj, true)
			ST.scr_parent = hand_ent
			if slot == 1 then ST.scr_top = obj else ST.scr_bot = obj end
		end
		return nil, nil
	end

	local need_slot = (ST.scr_top == nil) and 1 or ((ST.scr_bot == nil) and 2 or 0)
	if need_slot == 0 then return ST.scr_top, ST.scr_bot end

	local okc, px, py, pz = ncall("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
	if not okc or type(px) ~= "number" then return nil, nil end
	local okq, req = ncall("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", ST.scr_hash, px, py, pz + 0.5, false)
	if okq and type(req) == "number" and req > 0 then
		ST.scr_req = req
		ST.scr_req_slot = need_slot
	end
	return nil, nil
end

local function refresh_telemetry(ped, total_cash, dt, bank_bal, wallet_bal)
	ST.tel_t = ST.tel_t + dt
	if ST.tel_t < 0.15 then return end
	ST.tel_t = 0.0
	init_weather_labels()

	ST.cash = tonumber(total_cash) or ST.cash or 0
	if type(bank_bal) == "number" then ST.bank_cash = bank_bal end
	if type(wallet_bal) == "number" then ST.wallet_cash = wallet_bal end

	local okps, ps = ncall("ENTITY::GET_ENTITY_SPEED", "h->f32", ped)
	ST.ped_spd = (okps and type(ps) == "number") and math.max(0.0, ps) or 0.0
	local oksh, sh = ncall("PED::IS_PED_SHOOTING", "h->b", ped)
	ST.is_shooting = (oksh and sh == true)

	local okh, hp = ncall("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped)
	local okm, mh = ncall("ENTITY::GET_ENTITY_MAX_HEALTH", "h,b->i32", ped, false)
	if okh and type(hp) == "number" then
		local max_hp = (okm and type(mh) == "number" and mh > 0) and mh or 200
		local pct = (max_hp > 100 and hp >= 100) and ((hp - 100) * 100 / (max_hp - 100)) or ((max_hp > 0) and (hp * 100 / max_hp) or 0)
		ST.hp_pct = math.floor(math.max(0, math.min(100, pct)) + 0.5)
	end

	local oka, ar = ncall("PED::_GET_PED_TOTAL_ARMOUR", "h->i32", ped)
	if oka and type(ar) == "number" then
		ST.arm_pct = math.floor(math.max(0, math.min(100, ar)) + 0.5)
	end

	local okhr, hh = ncall("CLOCK::GET_CLOCK_HOURS", "->i32")
	if okhr and type(hh) == "number" then ST.hour = hh % 24 end
	local oknt, nt = ncall("CLOCK::_IS_NIGHT_TIME", "->b")
	ST.is_night = (oknt and nt == true)

	local okv, in_v = ncall("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
	ST.in_veh = (okv and in_v == true)
	ST.speed_kmh = 0
	if ST.in_veh then
		local okvh, v = ncall("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
		if okvh and exists(v) then
			local oks, spd = ncall("ENTITY::GET_ENTITY_SPEED", "h->f32", v)
			if oks and type(spd) == "number" then
				ST.speed_kmh = math.floor(math.max(0, spd * 3.6) + 0.5)
			end
		end
	end

	local okp, ph = ncall("MISC::GET_PREV_WEATHER_TYPE_HASH_NAME", "->u32")
	local okw, wh = ncall("MISC::GET_NEXT_WEATHER_TYPE_HASH_NAME", "->u32")
	if not ST.weather_logged and (okp or okw) then
		ST.weather_logged = true
		log(string.format("weather probe: prev=0x%08X (ok=%s) next=0x%08X (ok=%s) hour=%d",
			(type(ph) == "number") and ph or 0, tostring(okp),
			(type(wh) == "number") and wh or 0, tostring(okw), ST.hour))
	end
	if okp and type(ph) == "number" and WEATHER_LABELS[ph] ~= nil then
		ST.weather_lbl = WEATHER_LABELS[ph]
	elseif okw and type(wh) == "number" and WEATHER_LABELS[wh] ~= nil then
		ST.weather_lbl = WEATHER_LABELS[wh]
	end

	-- Match GTA VI's live Vice City diurnal temperature curve (16h->27, 17h->26, 18-20h->25, night->22-23)
	local h = ST.hour
	local base_t = 25
	if h >= 12 and h <= 16 then base_t = 27
	elseif h == 17 then base_t = 26
	elseif h >= 18 and h <= 20 then base_t = 25
	elseif h >= 9 and h <= 11 then base_t = 25
	elseif h >= 21 or h <= 5 then base_t = 22
	else base_t = 23 end

	local wl = ST.weather_lbl
	if wl == "SUNNY" then base_t = base_t + 1
	elseif wl == "OVERCAST" then base_t = base_t - 2
	elseif wl == "RAIN" or wl == "STORM" then base_t = base_t - 3
	elseif wl == "FOG" or wl == "HAZE" then base_t = base_t - 1
	elseif wl == "SNOW" then base_t = -2
	end
	ST.temp_c = base_t

	local target_bpm = ST.in_veh and (74.0 + math.min(48.0, ST.speed_kmh * 0.28)) or (70.0 + math.min(72.0, ST.ped_spd * 9.5))
	if ST.hp_pct < 45 then target_bpm = target_bpm + (45 - ST.hp_pct) * 0.95 end
	if ST.is_shooting then target_bpm = target_bpm + 22.0 end
	target_bpm = math.max(58.0, math.min(182.0, target_bpm))
	ST.bpm_smooth = ST.bpm_smooth + (target_bpm - ST.bpm_smooth) * 0.22
	ST.bpm = math.floor(ST.bpm_smooth + 0.5)
end

local function draw_oneui_dock(top_ent, bot_ent, hand_ent, style, duck_info, duck_draw_cb)
	ensure_pics()
	if not pics_ready() then return end

	if ST.rt_top_ent ~= top_ent then
		ST.rt_top = -1; ST.rt_top_linked = false; ST.rt_top_ent = top_ent; ST.rt_drawn = 0
	end
	if ST.rt_bot_ent ~= bot_ent then
		if ST.rt_bot >= 0 and ST.rt_bot ~= 35 then ncall("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", ST.rt_bot) end
		ST.rt_bot = -1; ST.rt_bot_linked = false; ST.rt_bot_ent = bot_ent; ST.rt_drawn = 0
	end

	if ST.rt_top < 0 then
		local okw, stock_id = ncall("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", hand_ent, 0)
		ST.rt_top = (okw and type(stock_id) == "number" and stock_id >= 0) and stock_id or 35
		log(string.format("DUAL RT: TOP -> stock OS RT id=%d", ST.rt_top))
	end
	if ST.rt_bot < 0 then
		local ok, id = ncall("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", TW, TH, 28, false)
		if not ok or type(id) ~= "number" or id < 0 then
			log("DUAL RT alloc BOT failed: " .. tostring(id))
			return
		end
		ST.rt_bot = id
		log(string.format("DUAL RT: BOT -> One UI 7 RT id=%d (%dx%d, y=%d..%d)", id, TW, TH, DOCK_Y0, TH))
	end

	local duck_active = (duck_info ~= nil and duck_info.active == true)
	if ST.was_duck and not duck_active then
		-- Restore normal dual-screen layout: TOP -> stock OS (RT 35), BOT -> One UI 7 / Pixel dock!
		ncall("ENTITY::SET_ENTITY_VISIBLE", "h,b->", bot_ent, true)
		ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
			top_ent, 0, ST.rt_top)
		ST.rt_top_linked = true
		ST.rt_bot_linked = false
		log("DUAL RT: TOP restored back to stock OS RT " .. tostring(ST.rt_top) .. " & BOT dock shown")
	elseif (not ST.was_duck) and duck_active then
		-- Keep BOTH screens at full native alignment (TOP=+0.0040 right under camera, BOT=-0.0232 full bottom edge)!
		-- Game draws 0..838, SINGLE distance bar draws 838..979, and 979..1226 is clean solid filler (ZERO duplicate!).
		ncall("ENTITY::SET_ENTITY_VISIBLE", "h,b->", bot_ent, true)
		ST.rt_top_linked = false
		ST.rt_bot_linked = false
		ST.rt_drawn = 0
	end
	ST.was_duck = duck_active

	local y0 = DOCK_Y0
	ncall("HUD::SET_TEXT_RENDER_ID", "i32->", ST.rt_bot)

	-- ── VISE DUCK TOP-BAR + SEAMLESS OCEAN LAYOUT (bar 78..184 | game 0..979 | solid seamless ocean 968..1226) ──
	if duck_active then
		local dk_bg   = lin({ 24,  10,  40  })
		local dk_card = lin({ 28,  12,  48  })
		local dk_pink = lin({ 255, 76,  156 })
		local dk_cyan = lin({ 52,  234, 246 })
		local dk_gold = lin({ 255, 224, 72  })
		local dk_grn  = lin({ 48,  228, 138 })
		local dk_mut  = lin({ 220, 204, 232 })
		local bar_y0  = 78 -- clears selfie punch-hole (~y=58); NEVER enters bot_ent duplicate band!

		-- Draw full 9:16 Vise Duck (0..1226) with 247px-periodic ocean + full-height palm trunks!
		r_rect(0, 0, TW, TH, { 15, 48, 86 }, 1)
		if type(duck_draw_cb) == "function" then
			pcall(duck_draw_cb, false)
		end

		-- Frosted-glass score bar at TOP (visible on ready / playing / gameover; unobstructed menu & records!)
		if duck_info.screen == "ready" or duck_info.screen == "playing" or duck_info.screen == "gameover" then
			local unit = duck_info.m_unit or ((duck_info.lang == "en") and "m" or "м")
			local best_lbl = duck_info.best_lbl or "BEST"
			local palms_lbl = duck_info.palms_lbl or "PALMS"
			local meters = math.floor(tonumber(duck_info.meters) or 0)
			local best = math.floor(tonumber(duck_info.best) or 0)
			local palms = math.floor(tonumber(duck_info.palms) or 0)

			local sx, sy, sw, sh = 24, bar_y0, TW - 48, 106
			r_rrect(sx - 2, sy - 2, sw + 4, sh + 4, 28, dk_pink, 0.85)
			r_rrect(sx, sy, sw, sh, 26, dk_card, 0.92)

			-- Left: VISE DUCK pill + live distance meters
			r_text(sx + 26, sy + 28, "VISE DUCK", "bold", 19, dk_pink, 1, "left")
			local m_str = tostring(meters) .. " " .. unit
			r_text(sx + 26, sy + 58, m_str, "semibold", 20, C.white, 0.95, "left")

			-- Center: HUGE live passed-trees (palms) counter!
			local p_str = tostring(palms)
			r_text(TW * 0.5, sy + 26, palms_lbl, "semibold", 14, dk_grn, 0.95, "center")
			r_text(TW * 0.5, sy + 56, p_str, "bold", r_fit_sz(p_str, "bold", 42, 220), dk_grn, 1, "center")

			-- Right: Best record
			r_text(sx + sw - 26, sy + 28, best_lbl, "semibold", 15, dk_mut, 1, "right")
			local b_str = tostring(best) .. " " .. unit
			r_text(sx + sw - 26, sy + 58, b_str, "bold", r_fit_sz(b_str, "bold", 25, 160), dk_cyan, 1, "right")

			-- Progress bar toward current best score
			local px, py, pw, ph = sx + 26, sy + sh - 26, sw - 52, 6
			r_rrect(px, py, pw, ph, 3, C.white, 0.16)
			local ratio = (best > 0) and math.min(1.0, meters / best) or ((meters > 0) and 1.0 or 0.0)
			if ratio > 0.01 then
				r_rrect(px, py, math.max(10, pw * ratio), ph, 3, (duck_info.new_record or (meters >= best and best > 0)) and dk_gold or dk_pink, 1)
			end

			-- Compact control hint line inside top frosted bar
			r_text(TW * 0.5, sy + sh - 10, duck_info.hint_bar or "SPACE / W · FLAP    |    CTRL · MENU", "semibold", 12, dk_mut, 0.88, "center")
		end
		ncall("HUD::SET_TEXT_RENDER_ID", "i32->", 0)

		ST.rt_drawn = ST.rt_drawn + 1
		if ST.rt_drawn >= 2 then
			if not ST.rt_top_linked then
				local ok1, r1 = ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
					top_ent, 0, ST.rt_bot)
				ST.rt_top_linked = true
				log(string.format("DUAL RT: TOP switched -> Vise Duck full-screen RT %d (ok=%s res=%s)", ST.rt_bot, tostring(ok1), tostring(r1)))
			end
			if not ST.rt_bot_linked then
				ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
					bot_ent, 0, ST.rt_bot)
				ST.rt_bot_linked = true
			end
		end
		return
	end

	-- Exact wallpaper continuation (pre-linearized PNG!) OR dark gray fallback (#1C1E24 -> lin) for custom wallpapers
	local wp_cfg = WP_EXT_LIST[ST.wp_ext_idx]
	local wp_pic = (wp_cfg ~= nil and wp_cfg.name ~= nil) and pics[wp_cfg.name] or nil
	r_rect(0, 0, TW, TH, C.fallbk, 1)
	if wp_pic ~= nil then
		r_spr(wp_pic, 0, y0, TW, DOCK_H, C.white, 1, 0, 0, 1, DOCK_H / 258.0)
	else
		r_rect(0, y0, TW, DOCK_H, C.fallbk, 1)
	end

	-- ── 3 Clean Passive Widgets (y0+26 .. y0+158, h=132 px) ──
	local wy, wh = y0 + 26, 132
	if style == "pixel" then
		-- Google Pixel Material You Expressive Widget Shapes!
		local wl = ST.weather_lbl

		-- 1. ICONIC PIXEL WEATHER TILTED PEBBLE (exact pale ice-aqua + teal + sun/cloud tucked lower-left!)
		local px_w, px_h = 186, 174
		local px1 = 36
		local py1 = y0 + 8
		if pics.px_pebble ~= nil then
			r_spr(pics.px_pebble, px1, py1, px_w, px_h, C.px_atg, 1, 0, 0, 1, 1)
		else
			r_rrect(px1, py1 + 12, px_w, px_h - 24, 62, C.px_atg, 1)
		end
		r_text(px1 + px_w * 0.54, py1 + 66, tostring(ST.temp_c) .. "°", "bold", 50, C.px_teal, 1, "center")
		-- Warm sun + soft cloud / moon / rain tucked bottom-left inside the pebble (just like Pixel!)
		local ix, iy = px1 + 64, py1 + 114
		if wl == "RAIN" or wl == "STORM" then
			r_circ(ix - 10, iy + 2, 13, C.white, 0.96)
			r_circ(ix + 2, iy - 6, 16, C.white, 1)
			r_circ(ix + 14, iy + 4, 11, C.white, 0.96)
			local doff = (ST.t * 28.0) % 10.0
			r_rrect(ix - 10, iy + 18 + doff * 0.4, 3.5, 9, 1.8, C.px_dot, 1)
			r_rrect(ix + 6,  iy + 21 + ((doff + 5) % 10) * 0.4, 3.5, 9, 1.8, C.px_dot, 1)
		elseif ST.is_night then
			r_circ(ix, iy, 19, C.px_teal, 0.85)
			r_circ(ix + 9, iy - 7, 15, C.px_atg, 1)
		else
			r_circ(ix - 2, iy - 4, 21, C.amber, 1)
			r_circ(ix + 12, iy + 11, 12, C.white, 0.96)
			r_circ(ix - 2,  iy + 12, 11, C.white, 0.95)
			r_rrect(ix - 10, iy + 12, 30, 10, 5, C.white, 0.96)
		end

		-- 2. ICONIC PIXEL 8-LOBE SCALLOPED COOKIE — Google Wallet
		local sw_s = 180
		local sx2 = 255
		local sy2 = y0 + 5
		if pics.px_scallop ~= nil then
			r_spr(pics.px_scallop, sx2, sy2, sw_s, sw_s, C.px_pill, 1, 0, 0, 1, 1)
		else
			r_rrect(sx2, sy2 + 12, sw_s, sw_s - 24, 68, C.px_pill, 1)
		end
		local b_val = (ST.bank_cash ~= nil) and ST.bank_cash or ST.cash
		local w_val = (ST.wallet_cash ~= nil) and ST.wallet_cash or 0
		local bank_str = fmt_money(b_val)
		local cash_str = fmt_money(w_val)
		r_text(sx2 + sw_s * 0.5, sy2 + 56, "Wallet", "semibold", 15, C.px_sub, 1, "center")
		r_text(sx2 + sw_s * 0.5, sy2 + 90, bank_str, "bold", r_fit_sz(bank_str, "bold", 29, 126), C.px_ink, 1, "center")
		local cw_w = r_twidth(cash_str, "semibold", 15)
		local cs_x = sx2 + sw_s * 0.5 - (cw_w + 12) * 0.5
		r_circ(cs_x + 4, sy2 + 122, 4.2, C.green, 1)
		r_text(cs_x + 12, sy2 + 122, cash_str, "semibold", r_fit_sz(cash_str, "semibold", 15, 114), C.px_sub, 1, "left")

		-- 3. ICONIC PIXEL 4-LOBE CLOVER PILLOW — Health / Pulse
		local cw_s = 180
		local cx3 = 472
		local cy3 = y0 + 5
		if pics.px_clover ~= nil then
			r_spr(pics.px_clover, cx3, cy3, cw_s, cw_s, C.px_mint, 1, 0, 0, 1, 1)
		else
			r_rrect(cx3, cy3 + 12, cw_s, cw_s - 24, 64, C.px_mint, 1)
		end
		local beat_w = 0.5 + 0.5 * math.sin(ST.t * (ST.bpm / 60.0) * math.pi * 2.0)
		local beat_p = beat_w ^ 4
		r_circ(cx3 + 52, cy3 + 60, 9.5 + 1.5 * beat_p, C.px_red, 1)
		r_text(cx3 + 68, cy3 + 60, tostring(ST.bpm) .. " bpm", "bold", 20, C.px_ink, 1, "left")
		r_text(cx3 + 42, cy3 + 94, "HP " .. tostring(ST.hp_pct) .. "%", "bold", 15, C.px_ink, 1, "left")
		r_rrect(cx3 + 42, cy3 + 109, 96, 7, 3.5, C.white, 0.72)
		r_rrect(cx3 + 42, cy3 + 109, math.max(7, 96 * ST.hp_pct / 100), 7, 3.5, C.green, 1)
		r_text(cx3 + 42, cy3 + 128, "ARM " .. tostring(ST.arm_pct) .. "%", "semibold", 14, C.px_sub, 1, "left")
		r_rrect(cx3 + 42, cy3 + 141, 96, 7, 3.5, C.white, 0.72)
		if ST.arm_pct > 0 then
			r_rrect(cx3 + 42, cy3 + 141, math.max(7, 96 * ST.arm_pct / 100), 7, 3.5, C.blue, 1)
		end
	else
	-- 1. WEATHER (soft blue rounded tile, zero border!)
	local wx1, ww1 = 20, 232
	local w_bg = ST.is_night and C.wblue_n or C.wblue
	r_rrect(wx1, wy, ww1, wh, 34, w_bg, 1)
	local wl = ST.weather_lbl
	r_text(wx1 + 20, wy + 40, tostring(ST.temp_c) .. "°", "bold", 48, C.white, 1, "left")
	r_text(wx1 + 22, wy + 84, wl, "bold", r_fit_sz(wl, "bold", 19, 128), C.white, 0.94, "left")
	r_text(wx1 + 22, wy + 107, "Vice City", "semibold", 16, C.white, 0.80, "left")
	local ix, iy = wx1 + ww1 - 56, wy + 60
	if wl == "RAIN" or wl == "STORM" then
		r_circ(ix - 14, iy + 2, 16, C.white, 0.96)
		r_circ(ix + 2,  iy - 10, 20, C.white, 1)
		r_circ(ix + 18, iy + 4, 14, C.white, 0.96)
		r_rrect(ix - 28, iy + 2, 56, 16, 8, C.white, 1)
		local doff = (ST.t * 28.0) % 10.0
		if wl == "STORM" then
			r_rrect(ix - 3, iy + 18, 7, 16, 2, C.amber, 1)
			r_rrect(ix + 2, iy + 28, 6, 14, 2, C.amber, 1)
		else
			r_rrect(ix - 16, iy + 22 + doff * 0.5, 4, 11, 2, C.cyan, 1)
			r_rrect(ix,      iy + 25 + ((doff + 5) % 10) * 0.5, 4, 11, 2, C.cyan, 1)
			r_rrect(ix + 16, iy + 22 + doff * 0.5, 4, 11, 2, C.cyan, 1)
		end
	elseif wl == "CLOUDY" or wl == "OVERCAST" or wl == "FOG" or wl == "HAZE" then
		if not ST.is_night then r_circ(ix + 10, iy - 12, 17, C.amber, 1) end
		r_circ(ix - 14, iy + 4, 16, C.white, 0.96)
		r_circ(ix + 2,  iy - 6, 20, C.white, 1)
		r_circ(ix + 18, iy + 6, 14, C.white, 0.96)
		r_rrect(ix - 28, iy + 4, 56, 16, 8, C.white, 1)
	elseif ST.is_night then
		r_circ(ix, iy - 2, 22, C.white, 0.96)
		r_circ(ix + 10, iy - 9, 18, w_bg, 1)
		r_circ(ix - 24, iy - 16, 3.0, C.white, 0.85)
		r_circ(ix + 24, iy + 12, 2.4, C.white, 0.72)
	else
		r_circ(ix - 2, iy - 12, 20, C.amber, 1)
		r_circ(ix - 16, iy + 8, 15, C.white, 0.98)
		r_circ(ix + 1,  iy - 1, 19, C.white, 1)
		r_circ(ix + 17, iy + 9, 14, C.white, 0.98)
		r_rrect(ix - 29, iy + 8, 58, 15, 7.5, C.white, 1)
	end

	-- 2. BANK / WALLET (ice-blue stadium pill!)
	local bx2, bw2 = 266, 206
	r_rrect(bx2, wy, bw2, wh, 66, C.pill, 1)
	local b_val = (ST.bank_cash ~= nil) and ST.bank_cash or ST.cash
	local w_val = (ST.wallet_cash ~= nil) and ST.wallet_cash or 0
	local bank_str = fmt_money(b_val)
	local cash_str = "Cash " .. fmt_money(w_val)
	r_text(bx2 + bw2 * 0.5, wy + 34, "Bank", "semibold", 16, C.muted, 1, "center")
	r_text(bx2 + bw2 * 0.5, wy + 66, bank_str, "bold", r_fit_sz(bank_str, "bold", 33, bw2 - 44), C.dark, 1, "center")
	local cw_w = r_twidth(cash_str, "semibold", 17)
	local cs_x = bx2 + bw2 * 0.5 - (cw_w + 14) * 0.5
	r_circ(cs_x + 4, wy + 99, 4.6, C.green, 1)
	r_text(cs_x + 14, wy + 99, cash_str, "semibold", r_fit_sz(cash_str, "semibold", 17, bw2 - 58), C.muted, 1, "left")

	-- 3. PULSE / HEALTH (ice-blue stadium pill with 3 concentric rings!)
	local px3, pw3 = 486, 184
	r_rrect(px3, wy, pw3, wh, 66, C.pill, 1)
	local beat_w = 0.5 + 0.5 * math.sin(ST.t * (ST.bpm / 60.0) * math.pi * 2.0)
	local beat_p = beat_w ^ 4
	local rx, ry = px3 + 52, wy + wh * 0.5
	local pr = 35 + 1.4 * beat_p
	r_circ(rx, ry, pr, C.pink, 1)
	r_circ(rx, ry, pr - 6.8, C.pill, 1)
	r_circ(rx, ry, 25.0, C.green, 1)
	r_circ(rx, ry, 18.4, C.pill, 1)
	r_circ(rx, ry, 15.2, C.blue, 1)
	r_circ(rx, ry, 8.8, C.pill, 1)
	local lx3 = px3 + 102
	r_circ(lx3, wy + 38, 5.4, C.pink, 1)
	r_text(lx3 + 12, wy + 38, tostring(ST.bpm), "bold", 20, C.dark, 1, "left")
	r_circ(lx3, wy + 66, 5.4, C.green, 1)
	r_text(lx3 + 12, wy + 66, tostring(ST.hp_pct) .. "%", "bold", 19, C.dark, 1, "left")
	r_circ(lx3, wy + 94, 5.4, C.blue, 1)
	r_text(lx3 + 12, wy + 94, tostring(ST.arm_pct) .. "%", "bold", 19, C.dark, 1, "left")
	end

	-- ── Clean Borderless Navigation Bar (One UI 7 3-button vs Pixel Material You gesture pill) ──
	local ny = TH - 34
	if style == "pixel" then
		r_rrect(TW * 0.5 - 118, ny - 4.5, 236, 9, 4.5, C.white, 0.90)
	else
		r_rrect(144, ny - 11, 4.0, 22, 2, C.white, 0.90)
		r_rrect(157, ny - 11, 4.0, 22, 2, C.white, 0.90)
		r_rrect(170, ny - 11, 4.0, 22, 2, C.white, 0.90)
		local cut_c = (wp_pic ~= nil) and C.navcut or C.fallbk
		r_rrect(TW * 0.5 - 12, ny - 12, 24, 24, 7, C.white, 0.92)
		r_rrect(TW * 0.5 - 8.5, ny - 8.5, 17, 17, 4.5, cut_c, 1)
		r_text(TW - 157, ny, "<", "bold", 30, C.white, 0.92, "center")
	end
	ncall("HUD::SET_TEXT_RENDER_ID", "i32->", 0)

	ST.rt_drawn = ST.rt_drawn + 1
	if ST.rt_drawn >= 3 then
		if not ST.rt_top_linked then
			local ok1, r1 = ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
				top_ent, 0, ST.rt_top)
			ST.rt_top_linked = true
			log(string.format("DUAL RT: TOP linked stock %d -> top_ent (ok=%s res=%s)", ST.rt_top, tostring(ok1), tostring(r1)))
		end
		if not ST.rt_bot_linked then
			local ok2, r2 = ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
				bot_ent, 0, ST.rt_bot)
			ST.rt_bot_linked = true
			log(string.format("DUAL RT: BOT linked dock %d -> bot_ent (ok=%s res=%s)", ST.rt_bot, tostring(ok2), tostring(r2)))
		end
	end
end

function M.get_shared_pics()
	ensure_pics()
	if not pics_ready() then return nil end
	return {
		px = pics.s23_deck_px,
		round = pics.s23_deck_round,
		glyphs = pics.s23_deck_glyphs,
	}
end

function M.get_top_ent()
	return ST.scr_top
end

function M.hides_stock_screen()
	return false -- never hide parent hand_ent (hides attached children)
end

function M.cleanup()
	detach_rt()
end

function M.update(ped, hand_ent, active, total_cash, dt, bank_bal, wallet_bal, style, duck_info, duck_draw_cb)
	ST.t = ST.t + dt
	load_wp_pref()
	if not active or hand_ent == nil or not exists(hand_ent) then
		if ST.rt_top >= 0 or ST.rt_bot >= 0 or ST.scr_top ~= nil or ST.scr_bot ~= nil or ST.scr_req > 0 then
			detach_rt()
		end
		ST.was_duck = false
		return
	end

	-- Only hotkey kept: Alt + W cycles matching bottom wallpaper continuation / dark-gray fallback
	local alt = key_down(0x12) or key_down(0xA4) or key_down(0xA5)
	if alt and key_pressed(0x57) and not (duck_info ~= nil and duck_info.active == true) then
		ST.wp_ext_idx = (ST.wp_ext_idx % #WP_EXT_LIST) + 1
		save_wp_pref()
		log("wallpaper continuation -> " .. WP_EXT_LIST[ST.wp_ext_idx].label)
	end

	refresh_telemetry(ped, total_cash, dt, bank_bal, wallet_bal)
	local top_ent, bot_ent = ensure_dual_ents(ped, hand_ent)
	if top_ent ~= nil and bot_ent ~= nil then
		draw_oneui_dock(top_ent, bot_ent, hand_ent, style or "oneui7", duck_info, duck_draw_cb)
	end
end

function M.draw_hud(_vw, _vh)
	-- Intentionally empty: zero extra touch dot, zero floating HUD dock!
end

return M
