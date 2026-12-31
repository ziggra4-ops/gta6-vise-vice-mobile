--!nonstrict
-- VISE DUCK — Vice City Flappy Bird Phone Mini-Game (v1.0.0)
-- Features:
--   • Registers a real launchable "Vise Duck" app tile on the GTA VI phone home screen
--     (plus silent fallback hotkey Alt+D while phone is open).
--   • Cartoon Vice City duck (3-frame wing flap + pitch tilt) flying through vibrant
--     colorful palm-tree obstacles over a pink sunset sky, striped retro sun, ocean
--     reflection, and dark silhouette parallax palms.
--   • Full menu: PLAY / RECORDS / EXIT, plus GAME OVER summary & TOP-5 Records screen.
--   • Persistent top-5 high scores saved via official VISE storage (survives restarts;
--     also mirrors formatted INI text snapshot under key "vise_duck_records_ini").
--   • Adaptive screen layout:
--       - Dual-screen phones (Galaxy S23 Ultra, Pixel 8 Pro): game fills the TOP main
--         screen (0..979), while the live meters/distance bar renders on the BOTTOM deck
--         via s23_deck.luau!
--       - Single-screen phone (iPhone 7 Plus): game + live distance bar together on the
--         single screen (0..1226)!

local Glyphs = require("ober_glyphs")

local M = {}

local SPRITE = "GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV"
local SIG    = "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->"

local TW, TH       = 690, 1226
local TOP_SPLIT_H  = 979   -- game fills 0..979; SINGLE floating glass bar sits at 846..974; 979..1226 seamlessly continues ocean (ZERO black bar, ZERO duplicate!)
local MAX_RECORDS  = 5

local STORAGE_KEY  = "vise_duck_records_v1"
local INI_KEY      = "vise_duck_records_ini"

-- Linearized colors (sRGB -> ^2.2 for DXGI format 28 UNORM render targets)
local function lin(c)
	return {
		math.floor(((c[1] / 255.0) ^ 2.2) * 255.0 + 0.5),
		math.floor(((c[2] / 255.0) ^ 2.2) * 255.0 + 0.5),
		math.floor(((c[3] / 255.0) ^ 2.2) * 255.0 + 0.5),
	}
end

local C = {
	white   = { 255, 255, 255 },
	ink     = lin({ 20,  10,  34  }),
	panel   = lin({ 26,  12,  44  }),
	pink    = lin({ 255, 76,  156 }),
	coral   = lin({ 255, 134, 118 }),
	cyan    = lin({ 52,  234, 246 }),
	gold    = lin({ 255, 224, 72  }),
	green   = lin({ 48,  228, 138 }),
	muted   = lin({ 214, 198, 228 }),
	sel_bg  = lin({ 255, 72,  152 }),
	red     = lin({ 255, 82,  102 }),
}

local I18N = {
	en = {
		title      = "VISE DUCK",
		subtitle   = "VICE CITY ARCADE",
		play       = "PLAY",
		records    = "RECORDS",
		exit       = "EXIT",
		back       = "BACK",
		retry      = "PLAY AGAIN",
		menu       = "MENU",
		game_over  = "GAME OVER",
		new_record = "NEW RECORD!",
		distance   = "DISTANCE",
		palms      = "PALMS",
		best       = "BEST",
		empty_rec  = "No records yet. Fly!",
		hint_menu  = "W/S MOVE  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  FLAP",
		hint_over  = "ENTER RETRY  ·  CTRL MENU",
		hint_rec   = "ENTER / CTRL  BACK",
		hint_bar   = "SPACE / W · FLAP    |    CTRL · MENU",
		tap_start  = "TAP SPACE TO FLY!",
		m_unit     = "m",
	},
	uk = {
		title      = "VISE DUCK",
		subtitle   = "ВАЙС-СІТІ АРКАДА",
		play       = "ГРАТИ",
		records    = "РЕКОРДИ",
		exit       = "ВИХІД",
		back       = "НАЗАД",
		retry      = "ЩЕ РАЗ",
		menu       = "МЕНЮ",
		game_over  = "КІНЕЦЬ ГРИ",
		new_record = "НОВИЙ РЕКОРД!",
		distance   = "ДИСТАНЦІЯ",
		palms      = "ПАЛЬМИ",
		best       = "РЕКОРД",
		empty_rec  = "Поки без рекордів!",
		hint_menu  = "W/S ВИБІР  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  ЗМАХ",
		hint_over  = "ENTER ЩЕ РАЗ · CTRL МЕНЮ",
		hint_rec   = "ENTER / CTRL  НАЗАД",
		hint_bar   = "SPACE / W · ЗМАХ    |    CTRL · МЕНЮ",
		tap_start  = "ТИСНИ SPACE ЩОБ ЛЕТІТИ!",
		m_unit     = "м",
	},
	ru = {
		title      = "VISE DUCK",
		subtitle   = "ВАЙС-СИТИ АРКАДА",
		play       = "ИГРАТЬ",
		records    = "РЕКОРДЫ",
		exit       = "ВЫХОД",
		back       = "НАЗАД",
		retry      = "ЕЩЁ РАЗ",
		menu       = "МЕНЮ",
		game_over  = "КОНЕЦ ИГРЫ",
		new_record = "НОВЫЙ РЕКОРД!",
		distance   = "ДИСТАНЦИЯ",
		palms      = "ПАЛЬМЫ",
		best       = "РЕКОРД",
		empty_rec  = "Пока нет рекордов!",
		hint_menu  = "W/S ВЫБОР  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  ВЗМАХ",
		hint_over  = "ENTER ЗАНОВО · CTRL МЕНЮ",
		hint_rec   = "ENTER / CTRL  НАЗАД",
		hint_bar   = "SPACE / W · ВЗМАХ    |    CTRL · МЕНЮ",
		tap_start  = "ЖМИ SPACE ЧТОБЫ ЛЕТЕТЬ!",
		m_unit     = "м",
	},
	fr = {
		title      = "VISE DUCK",
		subtitle   = "ARCADE VICE CITY",
		play       = "JOUER",
		records    = "RECORDS",
		exit       = "QUITTER",
		back       = "RETOUR",
		retry      = "REJOUER",
		menu       = "MENU",
		game_over  = "PERDU",
		new_record = "NOUVEAU RECORD!",
		distance   = "DISTANCE",
		palms      = "PALMIERS",
		best       = "RECORD",
		empty_rec  = "Aucun record. Vole!",
		hint_menu  = "W/S CHOIX  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  VOLER",
		hint_over  = "ENTER REJOUER · CTRL MENU",
		hint_rec   = "ENTER / CTRL  RETOUR",
		hint_bar   = "SPACE / W · VOLER    |    CTRL · MENU",
		tap_start  = "APPUIE SPACE POUR VOLER!",
		m_unit     = "m",
	},
	de = {
		title      = "VISE DUCK",
		subtitle   = "VICE CITY ARCADE",
		play       = "SPIELEN",
		records    = "REKORDE",
		exit       = "BEENDEN",
		back       = "ZURÜCK",
		retry      = "NOCHMAL",
		menu       = "MENÜ",
		game_over  = "GAME OVER",
		new_record = "NEUER REKORD!",
		distance   = "DISTANZ",
		palms      = "PALMEN",
		best       = "REKORD",
		empty_rec  = "Noch keine Rekorde!",
		hint_menu  = "W/S WAHL  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  FLIEGEN",
		hint_over  = "ENTER NOCHMAL · CTRL MENÜ",
		hint_rec   = "ENTER / CTRL  ZURÜCK",
		hint_bar   = "SPACE / W · FLIEGEN    |    CTRL · MENÜ",
		tap_start  = "SPACE ZUM FLIEGEN!",
		m_unit     = "m",
	},
	it = {
		title      = "VISE DUCK",
		subtitle   = "ARCADE VICE CITY",
		play       = "GIOCA",
		records    = "RECORD",
		exit       = "ESCI",
		back       = "INDIETRO",
		retry      = "RIPROVA",
		menu       = "MENU",
		game_over  = "FINE PARTITA",
		new_record = "NUOVO RECORD!",
		distance   = "DISTANZA",
		palms      = "PALME",
		best       = "RECORD",
		empty_rec  = "Nessun record!",
		hint_menu  = "W/S SCELTA  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  VOLA",
		hint_over  = "ENTER RIPROVA · CTRL MENU",
		hint_rec   = "ENTER / CTRL  INDIETRO",
		hint_bar   = "SPACE / W · VOLA    |    CTRL · MENU",
		tap_start  = "PREMI SPACE PER VOLARE!",
		m_unit     = "m",
	},
	es = {
		title      = "VISE DUCK",
		subtitle   = "ARCADE VICE CITY",
		play       = "JUGAR",
		records    = "RÉCORDS",
		exit       = "SALIR",
		back       = "ATRÁS",
		retry      = "OTRA VEZ",
		menu       = "MENÚ",
		game_over  = "FIN DEL JUEGO",
		new_record = "¡NUEVO RÉCORD!",
		distance   = "DISTANCIA",
		palms      = "PALMERAS",
		best       = "RÉCORD",
		empty_rec  = "¡Sin récords aún!",
		hint_menu  = "W/S ELEGIR  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  VOLAR",
		hint_over  = "ENTER REINTENTAR · CTRL MENÚ",
		hint_rec   = "ENTER / CTRL  ATRÁS",
		hint_bar   = "SPACE / W · VOLAR    |    CTRL · MENÚ",
		tap_start  = "¡PULSA SPACE PARA VOLAR!",
		m_unit     = "m",
	},
	pt = {
		title      = "VISE DUCK",
		subtitle   = "ARCADE VICE CITY",
		play       = "JOGAR",
		records    = "RECORDES",
		exit       = "SAIR",
		back       = "VOLTAR",
		retry      = "DE NOVO",
		menu       = "MENU",
		game_over  = "FIM DE JOGO",
		new_record = "NOVO RECORDE!",
		distance   = "DISTÂNCIA",
		palms      = "PALMEIRAS",
		best       = "RECORDE",
		empty_rec  = "Sem recordes ainda!",
		hint_menu  = "W/S MOVER  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  VOAR",
		hint_over  = "ENTER DE NOVO · CTRL MENU",
		hint_rec   = "ENTER / CTRL  VOLTAR",
		hint_bar   = "SPACE / W · VOAR    |    CTRL · MENU",
		tap_start  = "APERTE SPACE PARA VOAR!",
		m_unit     = "m",
	},
	pl = {
		title      = "VISE DUCK",
		subtitle   = "VICE CITY ARCADE",
		play       = "GRAJ",
		records    = "REKORDY",
		exit       = "WYJŚCIE",
		back       = "WRÓĆ",
		retry      = "JESZCZE RAZ",
		menu       = "MENU",
		game_over  = "KONIEC GRY",
		new_record = "NOWY REKORD!",
		distance   = "DYSTANS",
		palms      = "PALMY",
		best       = "REKORD",
		empty_rec  = "Brak rekordów!",
		hint_menu  = "W/S WYBÓR  ·  ENTER OK",
		hint_play  = "SPACE / W / LMB  LOT",
		hint_over  = "ENTER PONÓW · CTRL MENU",
		hint_rec   = "ENTER / CTRL  WRÓĆ",
		hint_bar   = "SPACE / W · LOT    |    CTRL · MENU",
		tap_start  = "NACIŚNIJ SPACE ABY LECIEĆ!",
		m_unit     = "m",
	},
}

local function tr(lang, key)
	local tbl = I18N[lang] or I18N.en
	return tbl[key] or I18N.en[key] or key
end

local FACES = Glyphs.faces
local pics = {}
local pics_tried = false

local ST = {
	-- App tile registration
	app_id = nil,
	app_icon_key = nil,
	app_retry_t = 0.0,
	app_ready_logged = false,

	-- Game lifecycle
	active = false,
	screen = "menu",     -- "menu" | "ready" | "playing" | "gameover" | "records"
	menu_idx = 1,        -- 1=PLAY, 2=RECORDS, 3=EXIT
	lang = "en",
	split_deck = false,
	t = 0.0,

	-- Render target management
	rt_game = -1,
	bound_ent = nil,
	orig_rt = -1,
	warm_frames = 0,
	linked = false,

	-- Controls lock state
	ctrl_locked = false,
	locked_pid = 0,
	locked_ped = nil,
	exit_debounce_t = 0.0,

	-- Input edge tracking
	prev_vk = {},

	-- Gameplay physics & entities
	duck_x = 175.0,
	duck_y = 400.0,
	duck_vy = 0.0,
	duck_angle = 0.0,
	wing_t = 0.0,
	flap_boost_t = 0.0,

	bg_scroll = 0.0,
	sil_scroll = 0.0,
	speed = 225.0,

	pipes = {},          -- { x, gap_y, gap_h, scored }
	spawn_dist = 0.0,

	distance_px = 0.0,
	meters = 0,
	palms = 0,
	new_record = false,
	best_meters = 0,
	flash_t = 0.0,
	shake_t = 0.0,

	-- Audio (8-bit Vice City chiptune BGM + retro SFX)
	bgm_handle = nil,
	bgm_timer = 0.0,
	muted = false,

	-- Records persistence
	records = {},        -- { { meters=int, palms=int, stamp=str }, ... }
	records_loaded = false,
}

local function log(msg)
	if type(vise.log) == "function" then
		pcall(vise.log, "[vise_duck] " .. msg)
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

local function pad_pressed(btn)
	if not vise.input or type(vise.input.pad_just_pressed) ~= "function" then return false end
	local ok, p = pcall(vise.input.pad_just_pressed, btn)
	return ok and p == true
end

local function stop_bgm()
	if type(vise.audio) == "table" and type(vise.audio.stop) == "function" then
		if ST.bgm_handle ~= nil and type(ST.bgm_handle) ~= "boolean" then
			local ok = pcall(vise.audio.stop, ST.bgm_handle)
			if not ok then pcall(vise.audio.stop) end
		else
			pcall(vise.audio.stop)
		end
	end
	ST.bgm_handle = nil
	ST.bgm_timer = 0.0
end

local function start_bgm(ped)
	if ST.muted then return end
	if type(vise.audio) ~= "table" then return end
	stop_bgm()
	local ok, h = false, nil
	-- Prefer play_at (verified handle-based API in the_big_w.luau!) so stop() cleanly halts it on exit!
	if type(vise.audio.play_at) == "function" and ped ~= nil and exists(ped) then
		local okc, px, py, pz = ncall("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
		if okc and type(px) == "number" then
			ok, h = pcall(vise.audio.play_at, "media/vise_duck_theme.wav", px, py, pz + 0.6,
				{ near = 12.0, far = 30.0, volume = 0.32 })
		end
	end
	if (not ok or h == nil) and type(vise.audio.play) == "function" then
		ok, h = pcall(vise.audio.play, "media/vise_duck_theme.wav")
	end
	ST.bgm_handle = (ok and h ~= nil) and h or nil
	-- Strict full-track duration timer (16.00s): NEVER restarts every 0.8s!
	ST.bgm_timer = 16.05
	log(string.format("BGM start: ok=%s type=%s val=%s", tostring(ok), type(h), tostring(h)))
end

local function tick_bgm(dt, ped)
	if not ST.active or ST.muted then return end
	if type(vise.audio) ~= "table" then return end
	ST.bgm_timer = ST.bgm_timer - dt
	if ST.bgm_timer <= 0.0 then
		start_bgm(ped)
	end
end

local function play_sfx(kind, ped)
	if ST.muted then return end
	if type(vise.audio) ~= "table" then return end
	local map = {
		flap  = { "media/vise_duck_flap.wav",  0.34 },
		score = { "media/vise_duck_score.wav", 0.44 },
		over  = { "media/vise_duck_hit.wav",   0.50 },
	}
	local s = map[kind]
	if s ~= nil and type(vise.audio.play_at) == "function" and ped ~= nil and exists(ped) then
		local okc, px, py, pz = ncall("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
		if okc and type(px) == "number" then
			pcall(vise.audio.play_at, s[1], px, py, pz + 0.6, { near = 12.0, far = 28.0, volume = s[2] })
		end
	end
end

-- ---------- Persistent High Scores (VISE storage + INI snapshot) ----------
local function format_stamp()
	if vise.time and type(vise.time.date) == "function" then
		local ok, s = pcall(vise.time.date, "%Y-%m-%d %H:%M")
		if ok and type(s) == "string" and #s > 0 then return s end
	end
	if vise.time and type(vise.time.clock) == "function" then
		local ok, c = pcall(vise.time.clock)
		if ok and type(c) == "number" then
			return string.format("T+%.0fs", c)
		end
	end
	return "Vice City"
end

local function build_ini_text()
	local lines = {
		"[ViseDuck]",
		"best_meters=" .. tostring(ST.best_meters),
		"count=" .. tostring(#ST.records),
	}
	for i, r in ipairs(ST.records) do
		table.insert(lines, string.format("record_%d=%d|%d|%s", i, r.meters or 0, r.palms or 0, r.stamp or ""))
	end
	return table.concat(lines, "\n") .. "\n"
end

local function save_records()
	if not (vise.storage and type(vise.storage.set) == "function") then return end
	pcall(vise.storage.set, STORAGE_KEY, ST.records)
	pcall(vise.storage.set, INI_KEY, build_ini_text())
end

local function load_records()
	if ST.records_loaded then return end
	ST.records_loaded = true
	ST.records = {}
	ST.best_meters = 0
	if vise.storage and type(vise.storage.get) == "function" then
		local ok, saved = pcall(vise.storage.get, STORAGE_KEY)
		if ok and type(saved) == "table" then
			for _, r in ipairs(saved) do
				if type(r) == "table" and type(r.meters) == "number" then
					table.insert(ST.records, {
						meters = math.floor(r.meters),
						palms = math.floor(tonumber(r.palms) or 0),
						stamp = tostring(r.stamp or ""),
					})
				end
			end
		end
	end
	table.sort(ST.records, function(a, b)
		if a.meters ~= b.meters then return a.meters > b.meters end
		return a.palms > b.palms
	end)
	while #ST.records > MAX_RECORDS do table.remove(ST.records) end
	if ST.records[1] ~= nil then ST.best_meters = ST.records[1].meters end
end

local function submit_score(meters, palms)
	if meters <= 0 and palms <= 0 then return false end
	local is_new = (meters > ST.best_meters)
	table.insert(ST.records, {
		meters = meters,
		palms = palms,
		stamp = format_stamp(),
	})
	table.sort(ST.records, function(a, b)
		if a.meters ~= b.meters then return a.meters > b.meters end
		return a.palms > b.palms
	end)
	while #ST.records > MAX_RECORDS do table.remove(ST.records) end
	if ST.records[1] ~= nil then ST.best_meters = ST.records[1].meters end
	save_records()
	log(string.format("score saved: %dm (%d palms) | best=%dm | new=%s",
		meters, palms, ST.best_meters, tostring(is_new)))
	return is_new
end

-- ---------- Sprites & Drawing Helpers ----------
local function load_pic(path, name, w, h)
	local g = vise.gameui
	if g == nil or g.picture_load == nil then return end
	local ok, key, err = pcall(g.picture_load, path, name)
	if ok and key then
		pics[name] = { key = tostring(key), hash = vise.joaat(name), w = w, h = h }
	else
		log(string.format("sprite %s failed: %s", name, tostring(ok and err or key)))
	end
end

local function ensure_pics(shared_pics)
	-- Reuse s23_deck's already-loaded ober_px/ober_round/ober_glyphs (avoids invalid_arg duplicate-path error!)
	if type(shared_pics) == "table" then
		if pics.vd_px == nil and shared_pics.px ~= nil then pics.vd_px = shared_pics.px end
		if pics.vd_round == nil and shared_pics.round ~= nil then pics.vd_round = shared_pics.round end
		if pics.vd_glyphs == nil and shared_pics.glyphs ~= nil then pics.vd_glyphs = shared_pics.glyphs end
	end
	if pics_tried then return end
	pics_tried = true
	if pics.vd_px == nil then load_pic("media/ober_px.png", "s23_deck_px", 8, 8) end
	if pics.vd_round == nil then load_pic("media/ober_round.png", "s23_deck_round", 256, 256) end
	if pics.vd_glyphs == nil then load_pic("media/ober_glyphs.png", "s23_deck_glyphs", Glyphs.width, Glyphs.height) end
	load_pic("media/vise_duck_bg.png", "vd_bg", 690, 1226)
	load_pic("media/vise_duck_ocean_ext.png", "vd_ocean", 690, 247)
	load_pic("media/vise_duck_trunk_ext.png", "vd_trunk", 192, 247)
	load_pic("media/vise_duck_palm_sil.png", "vd_sil", 690, 420)
	load_pic("media/vise_duck_palm_col_top.png", "vd_palm_top", 192, 720)
	load_pic("media/vise_duck_palm_col_bot.png", "vd_palm_bot", 192, 720)
	for _, pname in ipairs({ "up", "lvl", "dn" }) do
		for widx = 0, 2 do
			local nm = "vd_b_" .. pname .. "_" .. tostring(widx)
			load_pic("media/vise_duck_b_" .. pname .. "_" .. tostring(widx) .. ".png", nm, 220, 200)
		end
	end
end

local function pics_ready()
	return pics.vd_px ~= nil and pics.vd_round ~= nil and pics.vd_glyphs ~= nil and pics.vd_bg ~= nil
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

local function r_spr(p, x, y, w, h, c, a, u1, v1, u2, v2, _rot_deg)
	if p == nil then return end
	-- Always pass rot=0 (rot arg in GTA VI 1.0.2.1 causes spin/squash distortion; duck tilt is pre-baked cleanly!)
	ncall(SPRITE, SIG, p.key, p.hash, (x + w * 0.5) / TW, (y + h * 0.5) / TH, w / TW, h / TH,
		0,
		c[1], c[2], c[3], math.floor((a or 1) * 255 + 0.5), u1, v1, u2, v2)
end

local function r_rect(x, y, w, h, c, a)
	r_spr(pics.vd_px, x, y, w, h, c, a or 1, 0.25, 0.25, 0.75, 0.75, 0)
end

local function r_rrect(x, y, w, h, rad, c, a)
	rad = math.min(rad, w * 0.5, h * 0.5)
	local p = pics.vd_round
	r_spr(p, x, y, rad, rad, c, a, 0, 0, 0.5, 0.5, 0)
	r_spr(p, x + w - rad, y, rad, rad, c, a, 0.5, 0, 1, 0.5, 0)
	r_spr(p, x, y + h - rad, rad, rad, c, a, 0, 0.5, 0.5, 1, 0)
	r_spr(p, x + w - rad, y + h - rad, rad, rad, c, a, 0.5, 0.5, 1, 1, 0)
	if w > rad * 2 then r_rect(x + rad, y, w - rad * 2, h, c, a) end
	if h > rad * 2 then
		r_rect(x, y + rad, rad, h - rad * 2, c, a)
		r_rect(x + w - rad, y + rad, rad, h - rad * 2, c, a)
	end
end

local function r_text(x, y_mid, s, weight, sz, c, a, align)
	local f = FACES[weight] or FACES.bold
	local gp = pics.vd_glyphs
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
					g[1] / aw, g[2] / ah, (g[1] + g[3]) / aw, (g[2] + g[4]) / ah, 0)
			end
			pen = pen + g[7] * sc
		end
	end
end

local function r_text_shadow(x, y_mid, s, weight, sz, c, a, align, off)
	off = off or 3
	r_text(x + off, y_mid + off, s, weight, sz, C.ink, (a or 1) * 0.85, align)
	r_text(x, y_mid, s, weight, sz, c, a or 1, align)
end

-- ---------- App Tile Registration on Phone Home Screen ----------
local function register_app_tile(dt)
	if ST.app_id ~= nil then return end
	ST.app_retry_t = ST.app_retry_t - dt
	if ST.app_retry_t > 0.0 then return end
	ST.app_retry_t = 3.0

	local g = vise.gameui
	if type(g) ~= "table" or type(g.available) ~= "function" then return end
	local ok_a, avail = pcall(g.available)
	if not (ok_a and avail == true) then return end
	if type(g.phone) ~= "table" or type(g.phone.app_add) ~= "function" then return end

	if ST.app_icon_key == nil and type(g.picture_load) == "function" then
		local ok_p, key = pcall(g.picture_load, "media/vise_duck_icon.png", "vise_duck_icon")
		if ok_p and key then ST.app_icon_key = key end
	end
	if ST.app_icon_key == nil then return end

	local ok_add, id, err = pcall(g.phone.app_add, "vise_duck", "Vise Duck", ST.app_icon_key)
	if ok_add and type(id) == "number" and id ~= 0 then
		ST.app_id = id
		if not ST.app_ready_logged then
			ST.app_ready_logged = true
			log("phone app tile registered id=" .. tostring(id) .. " ('Vise Duck')")
		end
	else
		ST.app_retry_t = 6.0
	end
end

local function poll_app_launch()
	local g = vise.gameui
	if ST.app_id == nil or type(g) ~= "table" or type(g.phone) ~= "table" or type(g.phone.app_poll) ~= "function" then
		return false
	end
	local launched = false
	for _ = 1, 6 do
		local ok, got = pcall(g.phone.app_poll, ST.app_id)
		if not (ok and got == ST.app_id) then break end
		launched = true
	end
	return launched
end

local function is_phone_open()
	local g = vise.gameui
	if type(g) == "table" and type(g.phone) == "table" and type(g.phone.is_open) == "function" then
		local ok, open = pcall(g.phone.is_open)
		if ok then return open == true end
	end
	return false
end

-- ---------- Render Target Lifecycle (Safe Bind & Restore) ----------
local function restore_bound_ent()
	if ST.bound_ent ~= nil and exists(ST.bound_ent) and ST.orig_rt >= 0 then
		ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
			ST.bound_ent, 0, ST.orig_rt)
	end
	ST.bound_ent = nil
	ST.orig_rt = -1
	ST.linked = false
	ST.warm_frames = 0
end

local function release_rt()
	restore_bound_ent()
	if ST.rt_game >= 1000 then
		ncall("GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", ST.rt_game)
	end
	ST.rt_game = -1
end

local function ensure_rt_bound(target_ent, hand_ent_for_orig)
	if target_ent == nil or not exists(target_ent) then return false end
	if ST.rt_game < 0 then
		local ok, id = ncall("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", TW, TH, 28, false)
		if not ok or type(id) ~= "number" or id < 0 then
			log("alloc RT failed: " .. tostring(id))
			return false
		end
		ST.rt_game = id
		log("allocated Vise Duck RT id=" .. tostring(id))
	end
	if ST.bound_ent ~= target_ent then
		if ST.bound_ent ~= nil then restore_bound_ent() end
		local src_ent = hand_ent_for_orig or target_ent
		local okw, stock_id = ncall("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", src_ent, 0)
		ST.orig_rt = (okw and type(stock_id) == "number" and stock_id >= 0) and stock_id or 35
		ST.bound_ent = target_ent
		ST.linked = false
		ST.warm_frames = 0
	end
	return true
end

-- ---------- Gameplay Reset & Physics ----------
local function view_h()
	return TOP_SPLIT_H
end

local function reset_run(start_ready)
	local vh = view_h()
	ST.duck_x = 185.0
	ST.duck_y = vh * 0.44
	ST.duck_vy = 0.0
	ST.duck_angle = 0.0
	ST.wing_t = 0.0
	ST.flap_boost_t = 0.0
	ST.speed = 228.0
	ST.pipes = {}
	ST.spawn_dist = 180.0
	ST.distance_px = 0.0
	ST.meters = 0
	ST.palms = 0
	ST.new_record = false
	ST.flash_t = 0.0
	ST.shake_t = 0.0
	ST.screen = start_ready and "ready" or "playing"
end

local function spawn_pipe()
	local vh = view_h()
	local gap_h = math.max(218, 268 - math.min(50, ST.palms * 2))
	local top_min = ST.split_deck and 130 or 185
	local bot_margin = 165
	local max_center = vh - bot_margin - gap_h * 0.5
	local min_center = top_min + gap_h * 0.5
	local gap_y = min_center + math.random() * math.max(20, max_center - min_center)
	table.insert(ST.pipes, {
		x = TW + 100.0,
		gap_y = gap_y,
		gap_h = gap_h,
		scored = false,
	})
end

-- Verified GTA VI 1.0.2.1 control hashes (movement, combat, phone toggle & UI navigation)
local BLOCK_HASHES = {
	0x4CF871D0, -- phone toggle
	0xF6BB7378, 0x424BD2D2, 0xB73BCA77, 0xF19BE385, 0x7DCA9C75,
	0xD9D0E1C0, 0x8FFC75D6, 0xCEFD9220, 0x07CE1E61, 0xF84FA74F,
	0xB2F377E8, 0xE30CD707, 0xDE794E3E, 0xDB096B85, 0x9469BE68,
	0xD0842EDF, 0xF78D7337, 0x4D8FB4C1, 0xFDA83190,
	-- Menu / phone navigation hashes (from phone_shop & swipe_app)
	0x911CB09E, 0x0DC15ADD, 0x6319DB71,
	0x4403F97F, 0xB1DA5574, 0x05CA7C52,
	0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4,
	0x65F9EC5B, 0x82A9B758, 0xDEB34313,
	0x43DBF61F, 0x37933367, 0xC7B5340A,
	0x308588E6, 0x22A3B800, 0x156F7119,
	0xFBD7B3E6, 0xA4DB0458, 0x6DB8C62F,
	0xCBD5B26E, 0xE624C062, 0xE885EF16,
	0x110AD1D2, 0x91E9231C, 0x17BEC168,
}
for _, nm in ipairs({
	"INPUT_FRONTEND_NAV_UP", "INPUT_FRONTEND_NAV_DOWN", "INPUT_FRONTEND_NAV_LEFT", "INPUT_FRONTEND_NAV_RIGHT",
	"INPUT_FRONTEND_UP", "INPUT_FRONTEND_DOWN", "INPUT_FRONTEND_LEFT", "INPUT_FRONTEND_RIGHT",
	"INPUT_FRONTEND_ACCEPT", "INPUT_FRONTEND_CANCEL",
	"INPUT_GAME_MENU_UP", "INPUT_GAME_MENU_DOWN", "INPUT_GAME_MENU_LEFT", "INPUT_GAME_MENU_RIGHT",
	"INPUT_GAME_MENU_ACCEPT", "INPUT_GAME_MENU_CANCEL",
	"INPUT_CELLPHONE_UP", "INPUT_CELLPHONE_DOWN", "INPUT_CELLPHONE_LEFT", "INPUT_CELLPHONE_RIGHT",
	"INPUT_CELLPHONE_SELECT", "INPUT_CELLPHONE_CANCEL", "INPUT_CELLPHONE_OPTION", "INPUT_CELLPHONE_EXTRA_OPTION",
	"INPUT_CELLPHONE_SCROLL_FORWARD", "INPUT_CELLPHONE_SCROLL_BACKWARD",
	"INPUT_MOVE_UP_ONLY", "INPUT_MOVE_DOWN_ONLY", "INPUT_MOVE_LEFT_ONLY", "INPUT_MOVE_RIGHT_ONLY",
	"INPUT_MOVE_LR", "INPUT_MOVE_UD", "INPUT_SPRINT", "INPUT_JUMP", "INPUT_ATTACK", "INPUT_AIM",
	"INPUT_MELEE_ATTACK_LIGHT", "INPUT_MELEE_ATTACK_HEAVY", "INPUT_RELOAD", "INPUT_ENTER", "INPUT_CONTEXT",
	"INPUT_LOOK_LR", "INPUT_LOOK_UD", "INPUT_VEH_EXIT", "INPUT_PAUSE_MENU_ACTIVATE",
}) do
	if type(vise.joaat) == "function" then
		local ok, h = pcall(vise.joaat, nm)
		if ok and type(h) == "number" and h ~= 0 then
			table.insert(BLOCK_HASHES, h)
		end
	end
end

local function get_pid()
	local ok, p = ncall("PLAYER::PLAYER_ID", "->i32")
	if ok and type(p) == "number" and p >= 0 and p <= 63 then return math.floor(p) end
	return 0
end

local function set_controls_locked(lock, ped)
	if lock then
		-- Every frame: suppress ALL movement, combat, look, pause & phone navigation actions (u32 hashes!)
		for _, h in ipairs(BLOCK_HASHES) do
			ncall("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, true)
			ncall("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 2, h, true)
		end
		ncall("HUD::_DISABLE_PENDING_ITEMS_THIS_FRAME", "->")
		if not ST.ctrl_locked then
			local pid = get_pid()
			ST.locked_pid = pid
			ST.locked_ped = ped
			ST.ctrl_locked = true
			ncall("PLAYER::SET_PLAYER_CONTROL", "i32,b,i32->", pid, false, 0)
			if ped ~= nil and exists(ped) then
				ncall("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
			end
			log("player controls LOCKED & ped frozen for Vise Duck (pid=" .. tostring(pid) .. ")")
		end
	else
		if ST.ctrl_locked then
			ST.ctrl_locked = false
			local tp = ST.locked_ped or ped
			if tp ~= nil and exists(tp) then
				ncall("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", tp, false)
			end
			ST.locked_ped = nil
			ncall("PLAYER::SET_PLAYER_CONTROL", "i32,b,i32->", ST.locked_pid or 0, true, 0)
			-- Briefly debounce cancel/accept so exiting Vise Duck doesn't also dismiss the phone
			ST.exit_debounce_t = 0.25
			log("player controls RESTORED after Vise Duck (pid=" .. tostring(ST.locked_pid or 0) .. ")")
		end
	end
end

local function open_game(ped)
	load_records()
	ST.active = true
	ST.screen = "menu"
	ST.menu_idx = 1
	ST.prev_vk = {}
	reset_run(true)
	ST.screen = "menu"
	set_controls_locked(true, ped)
	start_bgm(ped)
	log("OPENED Vise Duck (split_deck=" .. tostring(ST.split_deck) .. " lang=" .. ST.lang .. ")")
end

local function close_game(ped)
	if not ST.active and not ST.ctrl_locked then return end
	ST.active = false
	ST.screen = "menu"
	stop_bgm()
	set_controls_locked(false, ped)
	restore_bound_ent()
	play_sfx("back")
	log("CLOSED Vise Duck")
end

local function block_gameplay_controls(ped)
	set_controls_locked(true, ped)
end

local function handle_input(dt, ped)
	if not ST.active then return end
	block_gameplay_controls(ped)

	-- [M] toggle 8-bit chiptune music & SFX
	if key_pressed(0x4D) then
		ST.muted = not ST.muted
		if ST.muted then stop_bgm() else start_bgm(ped) end
	end

	local up    = key_pressed(0x57) or key_pressed(0x26) or pad_pressed("DPAD_UP")
	local down  = key_pressed(0x53) or key_pressed(0x28) or pad_pressed("DPAD_DOWN")
	local ok    = key_pressed(0x0D) or key_pressed(0x20) or pad_pressed("A")
	local back  = key_pressed(0x11) or key_pressed(0xA2) or key_pressed(0xA3) or pad_pressed("B")
	local flap  = key_pressed(0x20) or key_pressed(0x57) or key_pressed(0x26) or key_pressed(0x01) or pad_pressed("A")

	if ST.screen == "menu" then
		if up then
			ST.menu_idx = ((ST.menu_idx - 2) % 3) + 1
			play_sfx("nav")
		elseif down then
			ST.menu_idx = (ST.menu_idx % 3) + 1
			play_sfx("nav")
		elseif ok then
			if ST.menu_idx == 1 then
				reset_run(true)
				play_sfx("select")
			elseif ST.menu_idx == 2 then
				ST.screen = "records"
				play_sfx("select")
			else
				close_game(ped)
			end
		elseif back then
			close_game(ped)
		end
		return
	end

	if ST.screen == "records" then
		if ok or back then
			ST.screen = "menu"
			play_sfx("back")
		end
		return
	end

	if ST.screen == "ready" then
		if back then
			ST.screen = "menu"
			play_sfx("back")
		elseif flap or ok then
			ST.screen = "playing"
			ST.duck_vy = -515.0
			ST.flap_boost_t = 0.22
			play_sfx("flap", ped)
		end
		return
	end

	if ST.screen == "playing" then
		if back then
			ST.screen = "menu"
			play_sfx("back")
		elseif flap then
			ST.duck_vy = -515.0
			ST.flap_boost_t = 0.22
			play_sfx("flap", ped)
		end
		return
	end

	if ST.screen == "gameover" then
		if ok then
			reset_run(false)
			ST.duck_vy = -480.0
			ST.flap_boost_t = 0.20
			play_sfx("select")
		elseif back or up or down then
			ST.screen = "menu"
			play_sfx("back")
		end
	end
end

local function step_simulation(dt, ped)
	if not ST.active then return end
	local s = math.min(dt, 0.05)
	ST.t = ST.t + s
	if ST.flash_t > 0 then ST.flash_t = math.max(0, ST.flash_t - s * 3.0) end
	if ST.shake_t > 0 then ST.shake_t = math.max(0, ST.shake_t - s * 4.0) end

	local vh = view_h()

	if ST.screen == "menu" or ST.screen == "records" or ST.screen == "ready" then
		ST.bg_scroll = (ST.bg_scroll + 26.0 * s) % TW
		ST.sil_scroll = (ST.sil_scroll + 52.0 * s) % TW
		ST.wing_t = ST.wing_t + s * 6.0
		ST.duck_y = vh * 0.44 + math.sin(ST.t * 3.6) * 16.0
		ST.duck_angle = math.sin(ST.t * 3.6) * 8.0
		return
	end

	if ST.screen == "gameover" then
		-- Duck gently settles down after bonk
		ST.wing_t = ST.wing_t + s * 1.5
		return
	end

	-- PLAYING
	ST.speed = math.min(345.0, 228.0 + ST.palms * 4.5)
	ST.bg_scroll = (ST.bg_scroll + ST.speed * 0.18 * s) % TW
	ST.sil_scroll = (ST.sil_scroll + ST.speed * 0.36 * s) % TW

	if ST.flap_boost_t > 0 then
		ST.flap_boost_t = math.max(0, ST.flap_boost_t - s)
		ST.wing_t = ST.wing_t + s * 18.0
	else
		ST.wing_t = ST.wing_t + s * 8.5
	end

	-- Gravity & velocity
	ST.duck_vy = math.min(820.0, ST.duck_vy + 1480.0 * s)
	ST.duck_y = ST.duck_y + ST.duck_vy * s
	local target_ang = math.max(-28.0, math.min(62.0, ST.duck_vy * 0.085))
	ST.duck_angle = ST.duck_angle + (target_ang - ST.duck_angle) * math.min(1.0, s * 12.0)

	-- Distance in meters (feels snappy and rewarding!)
	ST.distance_px = ST.distance_px + ST.speed * s
	ST.meters = math.floor(ST.distance_px / 32.0)

	-- Spawn & scroll colorful palm pipes
	ST.spawn_dist = ST.spawn_dist - ST.speed * s
	if ST.spawn_dist <= 0 then
		spawn_pipe()
		ST.spawn_dist = math.max(305.0, 365.0 - ST.palms * 2.5)
	end

	local duck_l = ST.duck_x - 32
	local duck_r = ST.duck_x + 30
	local duck_t = ST.duck_y - 24
	local duck_b = ST.duck_y + 24

	local hit = false
	for i = #ST.pipes, 1, -1 do
		local p = ST.pipes[i]
		p.x = p.x - ST.speed * s

		if not p.scored and p.x < ST.duck_x - 24 then
			p.scored = true
			ST.palms = ST.palms + 1
			play_sfx("score", ped)
		end

		-- Generous trunk hitbox + crown rim around gap edge
		local pipe_hw = 34
		if duck_r > p.x - pipe_hw and duck_l < p.x + pipe_hw then
			local gap_top = p.gap_y - p.gap_h * 0.5
			local gap_bot = p.gap_y + p.gap_h * 0.5
			if duck_t < gap_top or duck_b > gap_bot then
				hit = true
			end
		end

		if p.x < -140 then table.remove(ST.pipes, i) end
	end

	-- Floor / ceiling collision (safe zone between top frosted bar y=78..184 and bottom seamless ocean y=979..1226)
	local top_lim = 196
	local bot_lim = 900
	if duck_t < top_lim or duck_b > bot_lim then
		hit = true
		ST.duck_y = math.max(top_lim + 24, math.min(bot_lim - 24, ST.duck_y))
	end

	if hit then
		ST.screen = "gameover"
		ST.flash_t = 1.0
		ST.shake_t = 1.0
		ST.new_record = submit_score(ST.meters, ST.palms)
		play_sfx("over", ped)
	end
end

-- ---------- Rendering Inside the Real 3D Phone Screen ----------
local function draw_scene(is_split)
	if not ST.active or not pics_ready() then return end

	local vh = is_split and TOP_SPLIT_H or TH
	local sh_x = (ST.shake_t > 0) and (math.sin(ST.t * 80.0) * 10.0 * ST.shake_t) or 0
	local sh_y = (ST.shake_t > 0) and (math.cos(ST.t * 95.0) * 8.0 * ST.shake_t) or 0

	-- 1. Full 9:16 (690x1226) backdrop: sky + retro sun + skyline + 247px-periodic seamless ocean!
	r_spr(pics.vd_bg, sh_x, sh_y, TW, TH, C.white, 1, 0, 0, 1, 1, 0)

	-- 2. Dark silhouette palm layer anchored strictly to horizon y=626 (slow parallax)
	if pics.vd_sil ~= nil then
		local sil_h = 420
		local sil_y = 626 - sil_h + 60 + sh_y
		local sx = -ST.sil_scroll + sh_x
		r_spr(pics.vd_sil, sx, sil_y, TW, sil_h, C.white, 1, 0, 0, 1, 1, 0)
		r_spr(pics.vd_sil, sx + TW, sil_y, TW, sil_h, C.white, 1, 0, 0, 1, 1, 0)
	end

	-- 3. Colorful palm-tree obstacles (trunks extend all the way to bottom edge y=1226!)
	local p_w, p_h = 192, 720
	for _, p in ipairs(ST.pipes) do
		local gap_top = p.gap_y - p.gap_h * 0.5
		local gap_bot = p.gap_y + p.gap_h * 0.5
		local draw_x = p.x - p_w * 0.5 + sh_x
		-- Top palm upside down: crown ends ~42 px inside bottom edge of sprite
		r_spr(pics.vd_palm_top, draw_x, gap_top - p_h + 44 + sh_y, p_w, p_h, C.white, 1, 0, 0, 1, 1, 0)
		-- Bottom palm upright: crown starts ~42 px from top edge of sprite
		local by = gap_bot - 44 + sh_y
		r_spr(pics.vd_palm_bot, draw_x, by, p_w, p_h, C.white, 1, 0, 0, 1, 1, 0)
		-- Extend straight trunk down past y=1226 if a tall gap pushes bot_end above the bottom bezel
		if pics.vd_trunk ~= nil then
			local ty = by + p_h - 4
			while ty < TH do
				r_spr(pics.vd_trunk, draw_x, ty, p_w, 247, C.white, 1, 0, 0, 1, 1, 0)
				ty = ty + 247
			end
		end
	end

	-- 4. Animated cartoon duck (pre-rotated clean pitch + smooth 3-frame wing flap, ZERO runtime rotation glitch!)
	local wf_seq = { 0, 1, 2, 1 }
	local wf_idx = wf_seq[(math.floor(ST.wing_t) % 4) + 1]
	local pitch = "lvl"
	if ST.screen == "gameover" then
		pitch = "dn"
	elseif ST.screen == "playing" then
		if ST.flap_boost_t > 0 or ST.duck_vy < -105.0 then
			pitch = "up"
		elseif ST.duck_vy > 135.0 then
			pitch = "dn"
		else
			pitch = "lvl"
		end
	elseif ST.screen == "ready" then
		pitch = (math.sin(ST.t * 3.6) > 0.25) and "up" or ((math.sin(ST.t * 3.6) < -0.25) and "dn" or "lvl")
	end
	local b_pic = pics["vd_b_" .. pitch .. "_" .. tostring(wf_idx)] or pics.vd_b_lvl_1
	local dw, dh = 142, 129
	local dx_draw = (ST.screen == "menu") and (TW * 0.5) or ST.duck_x
	local dy_draw = (ST.screen == "menu") and 325 or ST.duck_y
	if ST.screen ~= "records" then
		r_spr(b_pic, dx_draw - dw * 0.5 + sh_x, dy_draw - dh * 0.5 + sh_y, dw, dh, C.white, 1, 0, 0, 1, 1, 0)
	end

	-- 5. Single-screen frosted-glass TOP bar (iPhone 7 Plus matches dual-screen S23/Pixel layout!)
	if not ST.split_deck and (ST.screen == "playing" or ST.screen == "ready" or ST.screen == "gameover") then
		local sx, sy, sw, sh = 24, 78, TW - 48, 106
		r_rrect(sx - 2, sy - 2, sw + 4, sh + 4, 28, C.pink, 0.85)
		r_rrect(sx, sy, sw, sh, 26, C.panel, 0.92)
		r_text(sx + 26, sy + 28, tr(ST.lang, "title"), "bold", 19, C.pink, 1, "left")
		r_text(sx + 26, sy + 58, tostring(ST.meters) .. " " .. tr(ST.lang, "m_unit"), "semibold", 20, C.white, 0.95, "left")
		r_text(TW * 0.5, sy + 26, tr(ST.lang, "palms"), "semibold", 14, C.green, 0.95, "center")
		r_text(TW * 0.5, sy + 56, tostring(ST.palms), "bold", 42, C.green, 1, "center")
		r_text(sx + sw - 26, sy + 28, tr(ST.lang, "best"), "semibold", 15, C.muted, 1, "right")
		r_text(sx + sw - 26, sy + 58, tostring(ST.best_meters) .. " " .. tr(ST.lang, "m_unit"), "bold", 25, C.cyan, 1, "right")
		local px, py, pw, ph = sx + 26, sy + sh - 26, sw - 52, 6
		r_rrect(px, py, pw, ph, 3, C.white, 0.16)
		local ratio = (ST.best_meters > 0) and math.min(1.0, ST.meters / ST.best_meters) or ((ST.meters > 0) and 1.0 or 0.0)
		if ratio > 0.01 then
			r_rrect(px, py, math.max(10, pw * ratio), ph, 3, (ST.new_record or (ST.meters >= ST.best_meters and ST.best_meters > 0)) and C.gold or C.pink, 1)
		end
		r_text(TW * 0.5, sy + sh - 10, tr(ST.lang, "hint_bar"), "semibold", 12, C.muted, 0.88, "center")
	end

	-- 6. Screen Overlays
	local hint_y = 948
	if ST.screen == "menu" then
		local m_y0 = is_split and 138 or 165
		r_text_shadow(TW * 0.5, m_y0, tr(ST.lang, "title"), "bold", 76, C.gold, 1, "center", 5)
		r_text_shadow(TW * 0.5, m_y0 + 58, tr(ST.lang, "subtitle"), "semibold", 24, C.cyan, 1, "center", 3)

		-- Clean 3-button glass menu: PLAY / RECORDS / EXIT
		local labels = { tr(ST.lang, "play"), tr(ST.lang, "records"), tr(ST.lang, "exit") }
		local bx, bw, bh = TW * 0.5 - 195, 390, 70
		local by0 = is_split and 406 or 468
		local step_y = is_split and 86 or 94
		for i, lbl in ipairs(labels) do
			local by = by0 + (i - 1) * step_y
			local sel = (ST.menu_idx == i)
			if sel then
				r_rrect(bx - 6, by - 6, bw + 12, bh + 12, 26, C.cyan, 0.90)
				r_rrect(bx, by, bw, bh, 22, C.sel_bg, 0.96)
				r_text_shadow(TW * 0.5, by + bh * 0.5, lbl, "bold", 30, C.white, 1, "center", 2)
			else
				r_rrect(bx, by, bw, bh, 22, C.panel, 0.84)
				r_text(TW * 0.5, by + bh * 0.5, lbl, "semibold", 27, C.white, 0.92, "center")
			end
		end

		-- Best score pill + controls hint
		local bp_y = by0 + 3 * step_y + 12
		r_rrect(TW * 0.5 - 150, bp_y, 300, 44, 18, C.panel, 0.78)
		r_text(TW * 0.5, bp_y + 22,
			tr(ST.lang, "best") .. ": " .. tostring(ST.best_meters) .. " " .. tr(ST.lang, "m_unit"),
			"bold", 22, C.gold, 1, "center")
		r_text_shadow(TW * 0.5, hint_y, tr(ST.lang, "hint_menu"), "semibold", 18, C.white, 0.92, "center", 2)

	elseif ST.screen == "ready" then
		r_rrect(TW * 0.5 - 230, vh * 0.62, 460, 70, 24, C.panel, 0.84)
		r_text_shadow(TW * 0.5, vh * 0.62 + 35, tr(ST.lang, "tap_start"), "bold", 26, C.gold, 1, "center", 2)
		r_text_shadow(TW * 0.5, hint_y, tr(ST.lang, "hint_play"), "semibold", 18, C.white, 0.92, "center", 2)

	elseif ST.screen == "records" then
		local r_ty = is_split and 88 or 130
		r_text_shadow(TW * 0.5, r_ty, tr(ST.lang, "records"), "bold", is_split and 48 or 54, C.gold, 1, "center", 4)
		local cx, cy, cw, ch = 58, is_split and 142 or 198, TW - 116, is_split and 496 or 510
		local row_step = is_split and 82 or 86
		r_rrect(cx - 4, cy - 4, cw + 8, ch + 8, 30, C.pink, 0.85)
		r_rrect(cx, cy, cw, ch, 26, C.panel, 0.92)

		if #ST.records == 0 then
			r_text(TW * 0.5, cy + ch * 0.45, tr(ST.lang, "empty_rec"), "semibold", 26, C.muted, 1, "center")
		else
			for i, rec in ipairs(ST.records) do
				local ry = cy + 44 + (i - 1) * row_step
				local row_c = (i == 1) and C.gold or C.white
				r_rrect(cx + 24, ry - 26, cw - 48, 64, 16, C.ink, 0.58)
				r_text(cx + 50, ry + 6, "#" .. tostring(i), "bold", 28, (i == 1) and C.gold or C.cyan, 1, "left")
				r_text(cx + 128, ry + 6,
					tostring(rec.meters) .. " " .. tr(ST.lang, "m_unit"),
					"bold", 30, row_c, 1, "left")
				r_text(cx + cw - 46, ry - 5,
					tostring(rec.palms) .. " " .. tr(ST.lang, "palms"),
					"semibold", 17, C.green, 1, "right")
				r_text(cx + cw - 46, ry + 18, rec.stamp or "", "semibold", 15, C.muted, 0.9, "right")
			end
		end

		local by = cy + ch + (is_split and 28 or 38)
		r_rrect(TW * 0.5 - 150, by, 300, 62, 22, C.sel_bg, 0.96)
		r_text_shadow(TW * 0.5, by + 31, tr(ST.lang, "back"), "bold", 27, C.white, 1, "center", 2)
		r_text_shadow(TW * 0.5, hint_y, tr(ST.lang, "hint_rec"), "semibold", 18, C.white, 0.92, "center", 2)

	elseif ST.screen == "gameover" then
		local cx, cy, cw, ch = 84, 248, TW - 168, 392
		r_rrect(cx - 5, cy - 5, cw + 10, ch + 10, 32, ST.new_record and C.gold or C.pink, 0.92)
		r_rrect(cx, cy, cw, ch, 28, C.panel, 0.92)

		r_text_shadow(TW * 0.5, cy + 56, tr(ST.lang, "game_over"), "bold", 44, C.red, 1, "center", 3)
		if ST.new_record then
			r_rrect(TW * 0.5 - 138, cy + 92, 276, 38, 16, C.gold, 0.96)
			r_text(TW * 0.5, cy + 111, tr(ST.lang, "new_record"), "bold", 20, C.ink, 1, "center")
		end

		local sy = cy + (ST.new_record and 168 or 146)
		r_text(cx + 46, sy, tr(ST.lang, "distance"), "semibold", 22, C.muted, 1, "left")
		r_text(cx + cw - 46, sy, tostring(ST.meters) .. " " .. tr(ST.lang, "m_unit"), "bold", 34, C.gold, 1, "right")

		r_text(cx + 46, sy + 56, tr(ST.lang, "palms"), "semibold", 22, C.muted, 1, "left")
		r_text(cx + cw - 46, sy + 56, tostring(ST.palms), "bold", 28, C.green, 1, "right")

		r_text(cx + 46, sy + 112, tr(ST.lang, "best"), "semibold", 22, C.muted, 1, "left")
		r_text(cx + cw - 46, sy + 112, tostring(ST.best_meters) .. " " .. tr(ST.lang, "m_unit"), "bold", 28, C.cyan, 1, "right")

		r_rrect(TW * 0.5 - 155, cy + ch - 76, 310, 56, 20, C.sel_bg, 0.96)
		r_text_shadow(TW * 0.5, cy + ch - 48, tr(ST.lang, "retry"), "bold", 24, C.white, 1, "center", 2)
		r_text_shadow(TW * 0.5, hint_y, tr(ST.lang, "hint_over"), "semibold", 18, C.white, 0.92, "center", 2)
	end

	-- 7. Impact flash on collision (full 9:16 screen!)
	if ST.flash_t > 0 then
		r_rect(0, 0, TW, TH, C.white, ST.flash_t * 0.72)
	end
end

local function draw_frame_single_rt()
	if not ST.active or ST.rt_game < 0 or not pics_ready() then return end
	ncall("HUD::SET_TEXT_RENDER_ID", "i32->", ST.rt_game)
	draw_scene(false)
	ncall("HUD::SET_TEXT_RENDER_ID", "i32->", 0)

	ST.warm_frames = ST.warm_frames + 1
	if ST.warm_frames >= 2 and not ST.linked and ST.bound_ent ~= nil and exists(ST.bound_ent) then
		ncall("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", -- vise-validate: ignore
			ST.bound_ent, 0, ST.rt_game)
		ST.linked = true
		log("linked Vise Duck RT -> single phone screen (iPhone 7 Plus)")
	end
end

-- Called directly by s23_deck.luau inside its already-active RT 32767 draw pass!
function M.draw_to_current_rt(is_split)
	draw_scene(is_split == true)
end

-- ---------- Public API ----------
function M.is_active()
	return ST.active
end

function M.get_deck_info()
	if not ST.active then return nil end
	return {
		active = true,
		screen = ST.screen,
		meters = ST.meters,
		palms = ST.palms,
		best = ST.best_meters,
		new_record = ST.new_record,
		lang = ST.lang,
		m_unit = tr(ST.lang, "m_unit"),
		best_lbl = tr(ST.lang, "best"),
		palms_lbl = tr(ST.lang, "palms"),
		hint_bar = tr(ST.lang, "hint_bar"),
	}
end

function M.update(ped, hand_ent, _top_ent, split_deck, lang, dt, shared_pics)
	ST.lang = (I18N[lang] ~= nil) and lang or "en"
	ST.split_deck = (split_deck == true)
	load_records()
	register_app_tile(dt)

	local phone_open = is_phone_open()

	-- Also suppress cancel/accept for 0.25s after exiting so phone doesn't close automatically
	if ST.exit_debounce_t > 0 then
		ST.exit_debounce_t = math.max(0, ST.exit_debounce_t - dt)
		for _, h in ipairs({ 0x308588E6, 0x22A3B800, 0x156F7119, 0x43DBF61F, 0x37933367, 0xC7B5340A }) do
			ncall("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, true)
			ncall("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 2, h, true)
		end
	end

	-- Launch via real phone home screen app icon OR quiet Alt+D fallback while phone is open
	local launched = poll_app_launch()
	local alt = key_down(0x12) or key_down(0xA4) or key_down(0xA5)
	if not ST.active and (launched or (phone_open and alt and key_pressed(0x44))) then
		open_game(ped)
	end

	if not ST.active then
		if ST.bound_ent ~= nil then restore_bound_ent() end
		return
	end

	-- Auto-close cleanly if player puts the phone away
	if not phone_open and (hand_ent == nil or not exists(hand_ent)) then
		close_game(ped)
		return
	end

	ensure_pics(shared_pics)
	handle_input(dt, ped)
	if not ST.active then return end
	tick_bgm(dt, ped)
	step_simulation(dt, ped)

	if ST.split_deck then
		-- Dual-screen phones (S23 Ultra, Pixel 8 Pro): s23_deck owns RT 32767 and calls M.draw_to_current_rt(true)!
		if ST.bound_ent ~= nil then restore_bound_ent() end
	else
		-- Single-screen phone (iPhone 7 Plus): ViseDuck allocates & binds RT 32767 directly onto hand_ent!
		if hand_ent ~= nil and exists(hand_ent) and ensure_rt_bound(hand_ent, hand_ent) then
			draw_frame_single_rt()
		end
	end
end

function M.cleanup()
	ST.active = false
	stop_bgm()
	set_controls_locked(false)
	release_rt()
	if ST.app_id ~= nil then
		local g = vise.gameui
		if type(g) == "table" and type(g.phone) == "table" and type(g.phone.app_remove) == "function" then
			pcall(g.phone.app_remove, ST.app_id)
		end
		ST.app_id = nil
	end
end

return M
