--!nonstrict
-- VICE MOBILE — Isolated First-Person 3D Smartphone Storefront Simulation (GTA VI 1.0.2.1 / VISE v1.2.1)
-- Triggered ONLY by holding native [R] circular ring prompt (0x0CEBE815) -> СМАРТФОНИ
-- in all 6 electronics & pawn shops (+ custom Shift+I spots).
--
-- Pure simulation (NO real playable phone opened -> ZERO stock "НАПОМИНАНИЯ R / ВЫБРАТЬ / ВЫХОД" leaks!):
--   • Dedicated first-person inspection camera right inside the shop (smooth 320 ms ease-in/out).
--   • Bulletproof 3D smartphone held dead-center in front of the camera (zero orphaned floating phones!).
--   • [← / →] or [D-PAD]  = switch smartphone model live (Stock ↔ S23 Ultra ↔ Pixel 8 Pro + slots)
--   • [E] or [X]          = flip smoothly 180° (front Gorilla Glass & bezels ↔ rear cameras & logo)
--   • [A / D] or [LB/RB]  = rotate 360° freely
--   • [W / S]             = tilt up / down to catch reflections & inspect ports/lenses
--   • [- / =] or [Q / Z]  = zoom in / out
--   • [T]                 = toggle auto-spin
--   • [ENTER] or [A]      = buy / equip permanently (instant hot-swap when leaving shop!)
--   • [ESC] or [B]        = exit simulation cleanly

local WorldNav      = require("world_nav")
local ViseHelpers   = require("vise_helpers")
local PhoneCatalog  = require("phone_catalog")
local PhonePreview  = require("phone_preview")
local PhoneShopI18n = require("phone_shop_i18n")
local ok_gui, GameUI = pcall(require, "game_ui")
if not ok_gui then GameUI = nil end
local ok_deck, S23Deck = pcall(require, "s23_deck")
if not ok_deck then S23Deck = nil end
local ok_duck, ViseDuck = pcall(require, "vise_duck")
if not ok_duck then ViseDuck = nil end

local CFG = {
	interact_radius = 12.0,
	show_map_blips = true,
	blip_color = WorldNav.COLORS.YELLOW,
	blip_scale = 0.85,

	-- Native circular hold-to-fill ring prompt definition (from WorldOutfits_places.txt)
	HOLD_PROMPT_DEF = 0x0CEBE815,
	NO_ENTITY = string.rep("\0", 16),

	-- Verified GTA VI 1.0.2.1 phone toggle control hash (BLOCKED inside simulation!)
	PHONE_CTRL_HASH = 0x4CF871D0,

	MENU_READ = {
		up        = { 0x911CB09E, 0x0DC15ADD, 0x6319DB71 },
		down      = { 0x4403F97F, 0xB1DA5574, 0x05CA7C52 },
		left      = { 0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4 },
		right     = { 0x65F9EC5B, 0x82A9B758, 0xDEB34313 },
		accept    = { 0x43DBF61F, 0x37933367, 0xC7B5340A },
		back      = { 0x308588E6, 0x22A3B800, 0x156F7119 },
		alt       = { 0xFBD7B3E6, 0xA4DB0458, 0x6DB8C62F },
		tab_left  = { 0xCBD5B26E, 0xE624C062, 0xE885EF16 },
		tab_right = { 0x110AD1D2, 0x91E9231C, 0x17BEC168 },
	},

	-- Suppress movement, combat, AND real usable phone toggle while inside simulation
	BLOCK_HASHES = {
		0x4CF871D0, -- real usable phone toggle (prevents stock UI leaks!)
		0xF6BB7378, 0x424BD2D2, 0xB73BCA77, 0xF19BE385, 0x7DCA9C75,
		0xD9D0E1C0, 0x8FFC75D6, 0xCEFD9220, 0x07CE1E61, 0xF84FA74F,
		0xB2F377E8, 0xE30CD707, 0xDE794E3E, 0xDB096B85, 0x9469BE68,
		0xD0842EDF, 0xF78D7337, 0x4D8FB4C1, 0xFDA83190,
	},

	VK_A     = 0x41,
	VK_D     = 0x44,
	VK_E     = 0x45,
	VK_Q     = 0x51,
	VK_S     = 0x53,
	VK_T     = 0x54,
	VK_W     = 0x57,
	VK_Z     = 0x5A,
	VK_MINUS = 0xBD,
	VK_PLUS  = 0xBB,
	VK_LEFT  = 0x25,
	VK_UP    = 0x26,
	VK_RIGHT = 0x27,
	VK_DOWN  = 0x28,
	VK_ENTER = 0x0D,
	VK_SPACE = 0x20,
	VK_ESC   = 0x1B,
	VK_BACK  = 0x08,
	VK_I     = 0x49, -- Shift+I: pin exact counter coord
	VK_M     = 0x4D, -- Shift+M: probe coords & phone model
	VK_SHIFT = 0x10,

	font_candidates = {
		"C:/Windows/Fonts/bahnschrift.ttf",
		"C:/Windows/Fonts/segoeuib.ttf",
		"C:/Windows/Fonts/arialbd.ttf",
		"fonts/chalet.ttf",
	},
}

local COL = {
	white     = { 0.98, 0.98, 0.99, 0.98 },
	dim       = { 0.80, 0.83, 0.88, 0.88 },
	muted     = { 0.68, 0.72, 0.78, 0.82 },
	green     = { 0.24, 0.90, 0.48, 0.98 },
	red       = { 0.96, 0.34, 0.36, 0.98 },
	cyan      = { 0.42, 0.86, 1.00, 0.96 },
	purple    = { 0.66, 0.46, 0.98, 0.98 },
	shadow    = { 0.00, 0.00, 0.00, 0.78 },
	pill_bg   = { 0.07, 0.08, 0.11, 0.78 },
	key_bg    = { 0.96, 0.96, 0.98, 0.96 },
	key_ink   = { 0.08, 0.09, 0.11, 1.00 },
	border_on = { 1.00, 1.00, 1.00, 0.98 },
	border_of = { 1.00, 1.00, 1.00, 0.28 },
}

local FONT = { hero = nil, title = nil, body = nil, small = nil }
local FONT_LOG = "none"
if vise.ui and type(vise.ui.load_font) == "function" then
	for _, fpath in ipairs(CFG.font_candidates) do
		local ok_h, hh = pcall(vise.ui.load_font, fpath, 38)
		if ok_h and hh ~= nil and hh ~= 0 and hh ~= false then
			FONT.hero = hh
			FONT_LOG = fpath .. " (h=" .. tostring(hh) .. ")"
			local ok_t, ht = pcall(vise.ui.load_font, fpath, 26)
			if ok_t and ht ~= nil and ht ~= 0 and ht ~= false then FONT.title = ht end
			local ok_b, hb = pcall(vise.ui.load_font, fpath, 19)
			if ok_b and hb ~= nil and hb ~= 0 and hb ~= false then FONT.body = hb end
			local ok_s, hs = pcall(vise.ui.load_font, fpath, 15)
			if ok_s and hs ~= nil and hs ~= 0 and hs ~= false then FONT.small = hs end
			break
		end
	end
end

local WALLET_HASH = 0x96F2DE61
local BANK_HASH   = 0x545AA73A

local ST = {
	tracker = nil,
	all_shops = {},
	custom_shops = {},
	shop_overrides = {},
	show_map_blips = true,
	blips_ready = false,
	map_sprite = nil,
	map_style = nil,
	map_row = nil,
	map_style_tried = false,
	map_blip_ids = {},
	map_blip_meta = {},
	map_blips_lang = nil,

	owned = { stock = true },
	equipped_id = "stock",
	equipped_case_id = "none",
	shop_tab = "phones", -- "phones" | "cases"
	case_sel = 1,
	case_scroll = 1,
	lang = "en",
	lang_id = -1,
	hold_prompt_lang = nil,
	model_hashes = {},
	model_valid = {},
	labels_boot_applied = false,
	labels_boot_wait = 1.2,
	applied_label_profile = nil,

	-- "closed" | "phones"
	mode = "closed",
	sim_grace_t = 0.0,
	sel = 1,
	near_shop = nil,
	prev_near_shop_id = nil,
	near_dist = 9999.0,
	cash = nil,

	-- Dedicated first-person inspection camera
	cam_handle = nil,
	cam_basis = nil,
	cam_diag_logged = false,
	cam_age_t = 0.0,
	sim_cam_live = false,
	sim_cam_was_live = false,
	player_locked = false,
	locked_ped = nil,
	locked_pid = 0,
	saved_ped_pos = nil,
	phone_close_pulse = 0.0,

	-- Native [R] hold prompt state
	hold_prompt_id = 0,
	hold_prompt_shop = nil,
	hold_prompt_was = false,
	hold_prompt_retry = 0.0,

	-- Native menu action state
	nat_prev = {},
	nat_held = {},
	nat_rep  = {},
	last_dev = "kb",

	toast = "",
	toast_col = COL.white,
	toast_until = 0,

	prev_vk = {},
	has_kd = (vise.input ~= nil and type(vise.input.is_key_down) == "function"),
	check_t = 0.0,
	pulse_t = 0.0,

	-- Normal gameplay in-hand phone swap state (only active when ST.mode == "closed")
	stock_ent = nil,
	hidden_stock = nil,
	spawn_req = 0,
	spawn_hash = nil,
	spawn_phone_id = nil,
	custom_ent = nil,
	custom_phone_id = nil,
	custom_stock_ent = nil,
	loaded_hash = nil,
	-- Silicone case attachment state (EXCLUSIVELY for iPhone 7 Plus / "stock" phone!)
	case_ent = nil,
	case_model = nil,
	case_stock_ent = nil,
	case_spawn_req = 0,
	case_spawn_model = nil,
	case_loaded_hash = nil,
	case_hashes = {},
	case_valid = {},
	case_warned = {},
	last_case_probe = "",
	warned_missing = {},
	pending_trash_reqs = {},
	trash_ents = {},
	cam_hide_t = 0.0,
}

local FN = {}

function FN.log(msg)
	if type(vise.log) == "function" then pcall(vise.log, "[phone_shop] " .. msg) end
end

function FN.now_ms()
	if vise.perf and type(vise.perf.now_ms) == "function" then return vise.perf.now_ms() end
	return ST.pulse_t * 1000.0
end

function FN.toast(msg, col, ms)
	ST.toast = msg; ST.toast_col = col or COL.white; ST.toast_until = FN.now_ms() + (ms or 2400)
end

function FN.val(name, sig, ...)
	local ok, res = pcall(vise.native.call, name, sig, ...)
	if ok then return res end
	return nil
end

function FN.exists(h)
	if h == nil or not vise.native.handle_valid(h) then return false end
	return FN.val("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end

function FN.key_down(vk)
	if not ST.has_kd or vk == 0 then return false end
	local ok, d = pcall(vise.input.is_key_down, vk)
	return ok and d == true
end

function FN.key_pressed(vk)
	if not ST.has_kd or vk == 0 then return false end
	local ok, d = pcall(vise.input.is_key_down, vk)
	local is_d = (ok and d == true)
	local was_d = (ST.prev_vk[vk] == true)
	ST.prev_vk[vk] = is_d
	return is_d and not was_d
end

function FN.native_action_held(action)
	local list = CFG.MENU_READ[action]
	if list == nil then return false end
	for _, h in ipairs(list) do
		local ok, down = pcall(vise.native.call, "PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, h)
		if ok and down == true then return true end
	end
	return false
end

function FN.native_action_pressed(action, dt, can_repeat)
	local is_d = FN.native_action_held(action)
	local was_d = (ST.nat_prev[action] == true)
	ST.nat_prev[action] = is_d
	if is_d then
		ST.last_dev = "pad"
		if not was_d then
			ST.nat_held[action] = 0.0; ST.nat_rep[action] = 0.36
			return true
		elseif can_repeat then
			ST.nat_held[action] = (ST.nat_held[action] or 0.0) + dt
			if ST.nat_held[action] >= (ST.nat_rep[action] or 0.36) then
				ST.nat_rep[action] = ST.nat_held[action] + 0.14
				return true
			end
		end
	else
		ST.nat_held[action] = nil; ST.nat_rep[action] = nil
	end
	return false
end

function FN.tr(key)
	return PhoneShopI18n.t(ST.lang, key)
end

function FN.sync_language()
	local new_lang, raw_id = PhoneShopI18n.detect_language()
	if new_lang ~= ST.lang or raw_id ~= ST.lang_id then
		ST.lang = new_lang
		ST.lang_id = raw_id
		local raw_u = (type(raw_id) == "number") and (raw_id % 4294967296) or 0
		FN.log(string.format("language detected -> '%s' (hash=0x%08X)", ST.lang, raw_u))
	end
end

function FN.native_action_pressed(action, dt, can_repeat)
	local is_d = FN.native_action_held(action)
	local was_d = (ST.nat_prev[action] == true)
	ST.nat_prev[action] = is_d
	if is_d then
		-- Do NOT force ST.last_dev = "pad" here! Keyboard arrows trigger GAME_MENU_* hashes too.
		if not was_d then
			ST.nat_held[action] = 0.0; ST.nat_rep[action] = 0.36
			return true
		elseif can_repeat then
			ST.nat_held[action] = (ST.nat_held[action] or 0.0) + dt
			if ST.nat_held[action] >= (ST.nat_rep[action] or 0.36) then
				ST.nat_rep[action] = ST.nat_held[action] + 0.14
				return true
			end
		end
	else
		ST.nat_held[action] = nil; ST.nat_rep[action] = nil
	end
	return false
end

function FN.read_mouse_delta()
	local inp = vise.input
	if inp ~= nil then
		if type(inp.mouse_delta) == "function" then
			local ok, dx, dy = pcall(inp.mouse_delta)
			if ok and type(dx) == "number" and type(dy) == "number" then
				return dx, dy
			end
		end
		if type(inp.get_mouse_delta) == "function" then
			local ok, dx, dy = pcall(inp.get_mouse_delta)
			if ok and type(dx) == "number" and type(dy) == "number" then
				return dx, dy
			end
		end
	end
	-- Standard RAGE unbound look axes (works even when gameplay controls are locked!)
	local ok_x, dx = pcall(vise.native.call, "PAD::GET_CONTROL_UNBOUND_NORMAL", "i32,u32->f32", 0, 0xA987235F)
	local ok_y, dy = pcall(vise.native.call, "PAD::GET_CONTROL_UNBOUND_NORMAL", "i32,u32->f32", 0, 0xD2047988)
	local mx = (ok_x and type(dx) == "number") and dx or 0.0
	local my = (ok_y and type(dy) == "number") and dy or 0.0
	if math.abs(mx) > 0.001 or math.abs(my) > 0.001 then
		return mx * 18.0, my * 18.0
	end
	-- Also check bound normal as fallback
	local ok_bx, bdx = pcall(vise.native.call, "PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, 0xA987235F)
	local ok_by, bdy = pcall(vise.native.call, "PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, 0xD2047988)
	mx = (ok_bx and type(bdx) == "number") and bdx or 0.0
	my = (ok_by and type(bdy) == "number") and bdy or 0.0
	return mx * 18.0, my * 18.0
end

function FN.settle_native_actions()
	for action in pairs(CFG.MENU_READ) do
		ST.nat_prev[action] = FN.native_action_held(action)
		ST.nat_held[action] = nil; ST.nat_rep[action] = nil
	end
	for _, vk in ipairs({ CFG.VK_W, CFG.VK_S, CFG.VK_UP, CFG.VK_DOWN, CFG.VK_LEFT, CFG.VK_RIGHT, CFG.VK_E, CFG.VK_T, CFG.VK_ENTER, CFG.VK_SPACE, CFG.VK_ESC, CFG.VK_BACK }) do
		ST.prev_vk[vk] = FN.key_down(vk)
	end
end

function FN.resolve_model_hash64(model)
	if model == nil or model == "" then return nil end
	if type(model) == "string" then
		local low = string.lower(model)
		if string.sub(low, 1, 2) == "0x" then return low end
		if type(vise.mm3_64) == "function" then
			local ok, h = pcall(vise.mm3_64, model)
			if ok and h ~= nil then return h end
		end
		if type(vise.joaat) == "function" then
			local ok, h = pcall(vise.joaat, model)
			if ok and h ~= nil then return h end
		end
	elseif type(model) == "number" then
		return string.format("0x%x", model)
	end
	return nil
end

function FN.load_storage()
	local saved_owned = vise.storage.get("owned_phones")
	if type(saved_owned) == "table" then
		for k, v in pairs(saved_owned) do
			if v == true and type(k) == "string" then ST.owned[k] = true end
		end
	end
	ST.owned.stock = true
	local eq = vise.storage.get("equipped_phone")
	if type(eq) == "string" and ST.owned[eq] then ST.equipped_id = eq else ST.equipped_id = "stock" end
	local ec = vise.storage.get("equipped_ip7p_case")
	if type(ec) == "string" and PhoneCatalog.find_case ~= nil then
		ST.equipped_case_id = PhoneCatalog.find_case(ec).id
	else
		ST.equipped_case_id = "none"
	end
	for i, c in ipairs(PhoneCatalog.ip7p_cases or {}) do
		if c.id == ST.equipped_case_id then ST.case_sel = i; break end
	end
	for i, p in ipairs(PhoneCatalog.phones) do
		if p.id == ST.equipped_id then ST.sel = i; break end
	end
	local cs = vise.storage.get("custom_shops")
	if type(cs) == "table" then ST.custom_shops = cs end
	local ov = vise.storage.get("shop_overrides")
	if type(ov) == "table" then ST.shop_overrides = ov end
	local sb = vise.storage.get("show_map_blips")
	if type(sb) == "boolean" then ST.show_map_blips = sb else ST.show_map_blips = (CFG.show_map_blips ~= false) end
end

function FN.save_storage()
	pcall(vise.storage.set, "owned_phones", ST.owned)
	pcall(vise.storage.set, "equipped_phone", ST.equipped_id)
	pcall(vise.storage.set, "equipped_ip7p_case", ST.equipped_case_id)
	pcall(vise.storage.set, "custom_shops", ST.custom_shops)
	pcall(vise.storage.set, "shop_overrides", ST.shop_overrides)
	pcall(vise.storage.set, "show_map_blips", ST.show_map_blips)
end

function FN.rebuild_shops()
	ST.all_shops = {}
	for _, s in ipairs(PhoneCatalog.shops) do
		local ov = ST.shop_overrides[s.id]
		if type(ov) == "table" and type(ov.x) == "number" and type(ov.y) == "number" and type(ov.z) == "number" then
			local copy = {}
			for k, v in pairs(s) do copy[k] = v end
			copy.x, copy.y, copy.z = ov.x, ov.y, ov.z
			table.insert(ST.all_shops, copy)
		else
			table.insert(ST.all_shops, s)
		end
	end
	for _, s in ipairs(ST.custom_shops) do
		if type(s) == "table" and type(s.x) == "number" and type(s.y) == "number" and type(s.z) == "number" then
			table.insert(ST.all_shops, {
				id = "custom_" .. tostring(s.name),
				name = s.name or "Vice Mobile",
				kind = "custom", x = s.x, y = s.y, z = s.z,
			})
		end
	end
	ST.blips_ready = false
end

function FN.clear_map_blips(remove_assets)
	if ST.tracker ~= nil then
		pcall(function() ST.tracker:cleanup() end)
		ST.tracker = nil
	end
	local native_ok = vise.native.available()
	local map_api = (GameUI ~= nil and type(GameUI.map) == "table") and GameUI.map or nil
	for _, id in ipairs(ST.map_blip_ids) do
		local removed = false
		if map_api ~= nil and type(map_api.remove_blip) == "function" then
			local ok_r, res_r = pcall(map_api.remove_blip, id)
			removed = (ok_r and res_r == true)
		end
		if not removed and native_ok and type(id) == "number" and id ~= 0 then
			local b = buffer.create(4)
			buffer.writei32(b, 0, id)
			pcall(vise.native.call, "MAP::REMOVE_BLIP", "buf->", b)
		end
	end
	ST.map_blip_ids = {}
	ST.map_blip_meta = {}
	ST.map_blips_lang = nil
	if remove_assets then
		if map_api ~= nil and native_ok then
			if type(map_api.remove_style) == "function" then
				for _, sname in ipairs({ "phone_shop_pin_v8", "phone_shop_pin_v7", "phone_shop_pin_v6", "phone_shop_pin_v5", "phone_shop_pin_v4", "phone_shop_pin_v3", "phone_shop_pin_v2", "phone_shop_pin_v1" }) do
					pcall(map_api.remove_style, sname)
				end
			end
			if type(map_api.remove_row) == "function" then
				for _, rname in ipairs({ "phone_shop_row_v3", "phone_shop_row_v2", "phone_shop_row_v1" }) do
					pcall(map_api.remove_row, rname)
				end
			end
			if type(map_api.remove_sprite) == "function" then
				for _, spname in ipairs({ "phone_shop_ico_v8", "phone_shop_ico_v7", "phone_shop_ico_v6", "phone_shop_ico_v5", "phone_shop_ico_v4", "phone_shop_ico_v3", "phone_shop_ico_v2", "phone_shop_ico_v1" }) do
					pcall(map_api.remove_sprite, spname)
				end
			end
		end
		ST.map_style = nil
		ST.map_row = nil
		ST.map_sprite = nil
		ST.map_style_tried = false
		ST.blips_ready = false
	end
end

function FN.ensure_blips()
	if not ST.show_map_blips then
		if #ST.map_blip_ids > 0 or ST.map_style ~= nil then
			FN.clear_map_blips(true)
		end
		ST.blips_ready = true
		return
	end
	if ST.blips_ready and ST.map_blips_lang == ST.lang then return end
	if not vise.native.available() then return end
	if GameUI == nil or type(GameUI.map) ~= "table" then
		ST.blips_ready = true
		return
	end
	FN.clear_map_blips(false)

	if not ST.map_style_tried then
		ST.map_style_tried = true
		local caps = GameUI.capabilities
		if type(caps) == "table" then
			FN.log(string.format("map caps: styles=%s sprites=%s rows=%s",
				tostring(caps.map_styles), tostring(caps.map_sprites), tostring(caps.map_rows)))
		end
		local ok_sp, sprite, serr = pcall(GameUI.map.sprite, "phone_shop_ico_v8", { image = "phone_shop_icon_glyph.png" })
		if ok_sp and sprite ~= nil then
			ST.map_sprite = sprite
			-- Keep the left-rail filter icon monochrome white like every native rail icon
			local row_id = nil
			if type(GameUI.map.row) == "function" then
				local ok_rw, rid, rerr = pcall(GameUI.map.row, "phone_shop_row_v3", {
					label = FN.tr("row_title"),
					image = "phone_shop_icon_glyph.png",
					glyph = true,
				})
				if ok_rw and type(rid) == "number" and rid ~= 0 then
					row_id = rid
					ST.map_row = rid
				else
					FN.log("map row skipped: " .. tostring(rerr or rid))
				end
			end
			-- parent = 0xF722E126 (blip_style_store_electronics): REAL store blip behavior!
			-- Hides when zoomed far out on the pause map (unlike WAYPOINT/character pins),
			-- shows when zoomed in (and under its own filter row when map.row succeeded).
			local style_opts = {
				parent = 0xF722E126,
				sprite = sprite,
				sprite_color = 0x181A20,
				frame_color  = 0xF2BEB8,
				scale = 1.0,
			}
			if row_id ~= nil then style_opts.category = row_id end
			local ok_st, style, terr = pcall(GameUI.map.style, "phone_shop_pin_v8", style_opts)
			if ok_st and style ~= nil then
				ST.map_style = style
				FN.log(string.format("map style ready: 0x%08X sprite=0x%08X row=%s (parent=STORE_ELECTRONICS 0xF722E126 v8)",
					style, sprite, row_id and string.format("0x%08X", row_id) or "none"))
			else
				FN.log("map style failed: " .. tostring(terr or style))
			end
		else
			FN.log("map sprite failed: " .. tostring(serr or sprite))
		end
	end

	if ST.map_style == nil then
		ST.blips_ready = true
		return
	end

	local SHORT_RANGE_MOD    = 0x52521B55 -- blip_modifier_short_range
	local NOT_IN_WORLD_MOD   = 0x60E6E8EE -- hides floating 3D world edge marker
	local PAUSE_MAP_ONLY_MOD = 0xB170E8AF -- blip_modifier_pause_map_only (toggled by distance!)
	local blip_txt = FN.tr("title")
	local created = 0
	local sr_ok_cnt = 0
	local nw_ok_cnt = 0
	local pm_ok_cnt = 0
	local first_err = nil
	local sample_log = nil
	for _, s in ipairs(ST.all_shops) do
		-- Exact purchase spot coordinates (same s.x, s.y, s.z as the [R] storefront prompt).
		-- Use each shop's own name so the pause-map filter list shows distinct store names!
		local at = { x = s.x, y = s.y, z = s.z }
		local shop_label = (type(s.name) == "string" and s.name ~= "") and s.name or blip_txt
		local ok_b, id, berr = pcall(GameUI.map.blip, at, { style = ST.map_style, text = shop_label })
		if ok_b and id ~= nil then
			local ok_sr, sr_res = pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, SHORT_RANGE_MOD)
			local ok_nw, nw_res = pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, NOT_IN_WORLD_MOD)
			local ok_pm, pm_res = pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, PAUSE_MAP_ONLY_MOD)
			if ok_sr and sr_res == true then sr_ok_cnt = sr_ok_cnt + 1 end
			if ok_nw and nw_res == true then nw_ok_cnt = nw_ok_cnt + 1 end
			if ok_pm and pm_res == true then pm_ok_cnt = pm_ok_cnt + 1 end
			table.insert(ST.map_blip_ids, id)
			table.insert(ST.map_blip_meta, { id = id, x = s.x, y = s.y, z = s.z, far_hidden = true, world_hidden = true })
			created = created + 1
			if sample_log == nil or s.id == "electric_boulevard" then
				local ok_e, ex = pcall(vise.native.call, "MAP::DOES_BLIP_EXIST", "i32->b", id)
				local ok_c, bx, by, bz = pcall(vise.native.call, "MAP::GET_BLIP_COORDS", "i32->v3", id)
				sample_log = string.format("%s id=%d exists=%s sr=%s nw=%s pm=%s coords=(%.1f, %.1f, %.1f)",
					tostring(s.id), id, tostring(ok_e and ex),
					tostring(ok_sr and sr_res), tostring(ok_nw and nw_res), tostring(ok_pm and pm_res),
					(ok_c and bx) or 0, (ok_c and by) or 0, (ok_c and bz) or 0)
			end
		elseif first_err == nil then
			first_err = tostring(ok_b and berr or id)
		end
	end
	ST.map_blips_lang = ST.lang
	ST.blips_ready = true
	ST.check_t = 9.0
	FN.log(string.format("placed %d pink smartphone map blip(s) (sr=%d/%d nw=%d/%d pm=%d/%d lang=%s text='%s') %s%s",
		created, sr_ok_cnt, created, nw_ok_cnt, created, pm_ok_cnt, created, ST.lang, blip_txt, sample_log or "none",
		first_err and (" err=" .. first_err) or ""))
end

function FN.update_blip_ranges(px, py, pz)
	local PAUSE_MAP_ONLY_MOD = 0xB170E8AF -- hides from minimap when far
	local NOT_IN_WORLD_MOD   = 0x60E6E8EE -- hides floating 3D marker until right at the shop
	for _, m in ipairs(ST.map_blip_meta) do
		local dx, dy, dz = px - m.x, py - m.y, pz - m.z
		local d = math.sqrt(dx * dx + dy * dy + dz * dz)
		-- Minimap visibility: show <= 45 m, hide >= 55 m (pause map always visible!)
		if m.far_hidden and d <= 45.0 then
			pcall(vise.native.call, "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", m.id, PAUSE_MAP_ONLY_MOD)
			m.far_hidden = false
		elseif (not m.far_hidden) and d >= 55.0 then
			pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", m.id, PAUSE_MAP_ONLY_MOD)
			m.far_hidden = true
		end
		-- 3D world marker: show only right at/inside the shop (<= 10 m), hide >= 12 m
		if m.world_hidden and d <= 10.0 then
			pcall(vise.native.call, "MAP::BLIP_REMOVE_MODIFIER", "i32,u32->b", m.id, NOT_IN_WORLD_MOD)
			m.world_hidden = false
		elseif (not m.world_hidden) and d >= 12.0 then
			pcall(vise.native.call, "MAP::BLIP_ADD_MODIFIER", "i32,u32->b", m.id, NOT_IN_WORLD_MOD)
			m.world_hidden = true
		end
	end
end

function FN.refresh_model_status()
	if not vise.native.available() then return end
	for _, p in ipairs(PhoneCatalog.phones) do
		if p.model == nil then
			ST.model_hashes[p.id] = FN.resolve_model_hash64(PhoneCatalog.stock_phone_hash)
			ST.model_valid[p.id] = true
		else
			local h = FN.resolve_model_hash64(p.model)
			ST.model_hashes[p.id] = h
			if h ~= nil then
				local ok, v = pcall(vise.native.call, "STREAMING::IS_MODEL_VALID", "u64->b", h)
				ST.model_valid[p.id] = (ok and v == true)
			else
				ST.model_valid[p.id] = false
			end
		end
	end
end

function FN.read_pathset(hash)
	local ok, bal = pcall(vise.native.call, "VISE::_ADD_CASH", "u32,i64->i64", hash, 0)
	if ok and type(bal) == "number" and bal >= 0 then return math.floor(bal) end
	return nil
end

function FN.get_cash(ped)
	local w, b = FN.read_pathset(WALLET_HASH), FN.read_pathset(BANK_HASH)
	if w ~= nil or b ~= nil then return (w or 0) + (b or 0) end
	if ped == nil then return nil end
	local ok, money = pcall(vise.native.call, "PED::GET_PED_MONEY", "h->i32", ped)
	if ok and type(money) == "number" then return math.floor(money) end
	return nil
end

function FN.spend_cash(ped, before, price)
	price = math.floor(price or 0)
	if price <= 0 then return true, before end
	local w = FN.read_pathset(WALLET_HASH)
	if w ~= nil and w >= price then
		local ok_w, after = pcall(vise.native.call, "VISE::_ADD_CASH", "u32,i64->i64", WALLET_HASH, -price)
		if ok_w and type(after) == "number" and after >= 0 then
			local taken = w - math.floor(after)
			if taken >= price then return true, (FN.get_cash(ped) or math.max(0, before - price)) end
			if taken > 0 then pcall(vise.native.call, "VISE::_ADD_CASH", "u32,i64->i64", WALLET_HASH, taken) end
		end
	end
	local ok_tx, took = pcall(vise.native.call, "VISE::_BANK_DEBIT", "i64->i64", price)
	if ok_tx and type(took) == "number" and took >= price then
		return true, (FN.get_cash(ped) or math.max(0, before - price))
	end
	if not ok_tx then
		local b = FN.read_pathset(BANK_HASH)
		if b ~= nil and b >= price then
			local ok_b, after = pcall(vise.native.call, "VISE::_ADD_CASH", "u32,i64->i64", BANK_HASH, -price)
			if ok_b and type(after) == "number" and after >= 0 and (b - math.floor(after)) >= price then
				return true, (FN.get_cash(ped) or math.max(0, before - price))
			end
		end
	end
	return false, before
end

function FN.sync_label_profile(phone_cfg)
	if phone_cfg == nil then return end
	local prof = phone_cfg.label_profile or "stock"
	if ST.applied_label_profile == prof then return end
	ST.applied_label_profile = prof
	local cnt = PhoneCatalog.apply_label_profile(prof)
	FN.log(string.format("label profile -> '%s' (%d labels) for '%s'", prof, cnt, phone_cfg.id))
end

-- ---------- Bulletproof Trash Drain for Gameplay Hand Entities ----------
function FN.banish_and_delete(h)
	if h == nil or not vise.native.handle_valid(h) then return true end
	if not FN.exists(h) then return true end
	pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, 0, false)
	pcall(vise.native.call, "ENTITY::DETACH_ENTITY", "h,b,b->", h, false, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, 0.0, 0.0, -500.0, false, false, false, 0.0)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
	local b1 = buffer.fromstring(h)
	pcall(vise.native.call, "ENTITY::DELETE_ENTITY", "buf->", b1)
	local b2 = buffer.fromstring(h)
	pcall(vise.native.call, "OBJECT::DELETE_OBJECT", "buf->", b2)
	return not FN.exists(h)
end

function FN.queue_delete_ent(h)
	if h == nil then return end
	if not FN.banish_and_delete(h) then
		table.insert(ST.trash_ents, { h = h, tries = 1 })
	end
end

function FN.queue_trash_req()
	if ST.spawn_req ~= nil and ST.spawn_req > 0 then
		table.insert(ST.pending_trash_reqs, { req = ST.spawn_req, age = 0.0 })
	end
	ST.spawn_req = 0; ST.spawn_hash = nil; ST.spawn_phone_id = nil
end

function FN.drain_trash(dt)
	for i = #ST.pending_trash_reqs, 1, -1 do
		local it = ST.pending_trash_reqs[i]
		it.age = it.age + dt
		local ok_r, state, obj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", it.req)
		if not ok_r then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			table.remove(ST.pending_trash_reqs, i)
		elseif state == 2 then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			if obj ~= nil then FN.queue_delete_ent(obj) end
			table.remove(ST.pending_trash_reqs, i)
		elseif state ~= 1 or it.age > 3.0 then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			table.remove(ST.pending_trash_reqs, i)
		end
	end
	for i = #ST.trash_ents, 1, -1 do
		local it = ST.trash_ents[i]
		it.tries = it.tries + 1
		if FN.banish_and_delete(it.h) or it.tries >= 12 then
			table.remove(ST.trash_ents, i)
		end
	end
end

-- ---------- Native [R] Circular Hold-to-Fill Prompt ----------
function FN.remove_hold_prompt()
	local id = ST.hold_prompt_id
	ST.hold_prompt_id = 0; ST.hold_prompt_shop = nil; ST.hold_prompt_was = false
	if id ~= nil and id ~= 0 then
		local ok, valid = pcall(vise.native.call, "PLAYER::IS_PLAYER_CONTROL_ON", "i32->b", id)
		if ok and valid == true then
			pcall(vise.native.call, "PLAYER::_UNREGISTER_STANDALONE_INTERACTION", "i32->", id)
		end
	end
end

function FN.ensure_hold_prompt(shop)
	if shop == nil or (shop.x == 0 and shop.y == 0 and shop.z == 0) then
		FN.remove_hold_prompt(); return
	end
	if ST.hold_prompt_id ~= 0 and ST.hold_prompt_shop == shop.id and ST.hold_prompt_lang == ST.lang then
		local ok, valid = pcall(vise.native.call, "PLAYER::IS_PLAYER_CONTROL_ON", "i32->b", ST.hold_prompt_id)
		if ok and valid == true then return end
		ST.hold_prompt_id = 0; ST.hold_prompt_shop = nil
	end
	FN.remove_hold_prompt()

	local txt = FN.tr("prompt")
	local ok, id = pcall(vise.native.call, "PLAYER::_REGISTER_STANDALONE_INTERACTION",
		"i32,v3,h,v3,b,b,i32,b->i32",
		CFG.HOLD_PROMPT_DEF, shop.x, shop.y, shop.z + 0.12, CFG.NO_ENTITY,
		0.0, 0.0, 0.0, false, false, 0, false)
	if ok and type(id) == "number" and id ~= 0 then
		local b = buffer.create(#txt + 1)
		buffer.writestring(b, 0, txt)
		pcall(vise.native.call, "VISE::_SET_INTERACTION_PROMPT_TEXT", "i32,buf->", id, b)
		if pcall(vise.native.call, "PLAYER::_GRANT_INTERACTION", "i32->", id) then
			ST.hold_prompt_id = id; ST.hold_prompt_shop = shop.id; ST.hold_prompt_lang = ST.lang; ST.hold_prompt_was = false
			FN.log(string.format("native [R] prompt ready id=%d lang=%s txt='%s' at '%s' (%.2f, %.2f, %.2f)", id, ST.lang, txt, shop.name, shop.x, shop.y, shop.z))
		else
			pcall(vise.native.call, "PLAYER::_UNREGISTER_STANDALONE_INTERACTION", "i32->", id)
		end
	end
end

function FN.poll_hold_prompt()
	local id = ST.hold_prompt_id
	if id == nil or id == 0 then return false end
	local ok, completed = pcall(vise.native.call, "PLAYER::_GET_HAS_INTERACTION_BEEN_COMPLETED", "i32->b", id)
	local now = (ok and completed == true)
	local fire = now and not ST.hold_prompt_was
	ST.hold_prompt_was = now
	return fire
end

-- ---------- Isolated First-Person Simulation Camera ----------
function FN.is_phone_active(ped)
	local ok, act = pcall(vise.native.call, "MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE", "h->b", ped)
	return ok and act == true
end

function FN.start_sim_camera(ped)
	FN.stop_sim_camera()
	local ok_p, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
	if not ok_p or type(px) ~= "number" then return end

	-- Use player's current camera/facing yaw so view opens naturally inside the shop
	local yaw = 0.0
	local ok_r, _prx, _pry, prz = pcall(vise.native.call, "CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", 2)
	if ok_r and type(prz) == "number" then
		yaw = prz
	else
		local ok_h, hdg = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEADING", "h->f32", ped)
		if ok_h and type(hdg) == "number" then yaw = hdg end
	end

	-- Position camera at eye level + 0.42m forward (clean first-person view, zero head/backpack clipping!)
	local pitch = math.rad(-4.0)
	local fx = -math.sin(yaw)
	local fy =  math.cos(yaw)
	local cx = px + fx * 0.42
	local cy = py + fy * 0.42
	local cz = pz + 0.62

	ST.cam_basis = { x = cx, y = cy, z = cz, pitch = pitch, yaw = yaw }
	ST.cam_diag_logged = false
	ST.cam_age_t = 0.0
	ST.sim_cam_live = false
	ST.sim_cam_was_live = false

	local cam_hash = ViseHelpers.CAMERA_HASHES.DEFAULT_ANIMATED_CAMERA
	if type(vise.joaat) == "function" then
		local ok_j, jh = pcall(vise.joaat, "DEFAULT_SCRIPTED_CAMERA")
		if ok_j and type(jh) == "number" and jh ~= 0 then cam_hash = jh end
	end

	local cam = ViseHelpers.create_camera(cam_hash, true)
	if cam == nil or cam == 0 then
		cam = ViseHelpers.create_camera(ViseHelpers.CAMERA_HASHES.DEFAULT_ANIMATED_CAMERA, true)
	end
	if cam ~= nil and cam ~= 0 then
		ViseHelpers.set_cam_coord(cam, cx, cy, cz, true)
		ViseHelpers.set_cam_rot(cam, pitch, 0.0, yaw, 2, true)
		ViseHelpers.set_cam_fov(cam, 42.0)
		pcall(vise.native.call, "CAMERA::SET_CAM_NEAR_CLIP", "i32,f32->", cam, 0.05)
		pcall(vise.native.call, "CAMERA::SET_CAM_ACTIVE", "i32,b->", cam, true)
		local ok_rn = ViseHelpers.render_script_cams(true, false, 0, true, false, 0)
		ST.cam_handle = cam
		FN.log(string.format("sim camera created id=%d hash=0x%08X render_ok=%s pos=(%.2f, %.2f, %.2f) yaw=%.1fdeg",
			cam, cam_hash, tostring(ok_rn), cx, cy, cz, math.deg(yaw)))
	else
		FN.log("sim camera fallback: using live gameplay cam basis")
	end
end

function FN.stop_sim_camera()
	if ST.cam_handle ~= nil and ST.cam_handle ~= 0 then
		ViseHelpers.render_script_cams(false, false, 0, true, false, 0)
		ViseHelpers.destroy_cam(ST.cam_handle, false)
		ST.cam_handle = nil
	end
	ST.cam_basis = nil
	ST.sim_cam_live = false
	ST.sim_cam_was_live = false
	ST.cam_diag_logged = false
	ST.cam_age_t = 0.0
end

function FN.get_player_index()
	local ok_pid, pid = pcall(vise.native.call, "PLAYER::PLAYER_ID", "->i32")
	if ok_pid and type(pid) == "number" and pid >= 0 and pid < 64 then
		return pid
	end
	return 0
end

function FN.resolve_case_preview(case_cfg)
	if case_cfg == nil or case_cfg.model == nil then return nil, false end
	local cname = case_cfg.model
	local ch = ST.case_hashes[cname]
	if ch == nil then
		ch = FN.resolve_model_hash64(cname)
		ST.case_hashes[cname] = ch
	end
	if ch == nil then return nil, false end
	if ST.case_valid[cname] ~= true then
		local ok_v, v = pcall(vise.native.call, "STREAMING::IS_MODEL_VALID", "u64->b", ch)
		ST.case_valid[cname] = (ok_v and v == true)
	end
	return ch, (ST.case_valid[cname] == true)
end

function FN.case_tr(key)
	local l = ST.lang or "en"
	if l == "uk" then
		if key == "tab_phones" then return "СМАРТФОНИ" end
		if key == "tab_cases"  then return "ЧОХЛИ" end
		if key == "no_case"    then return "Без чохла" end
		if key == "cases_sub"  then return "Силіконові · iPhone 7 Plus" end
		if key == "case_eq"    then return "ЧОХОЛ: %s" end
		if key == "case_none"  then return "БЕЗ ЧОХЛА" end
	elseif l == "ru" then
		if key == "tab_phones" then return "СМАРТФОНЫ" end
		if key == "tab_cases"  then return "ЧЕХЛЫ" end
		if key == "no_case"    then return "Без чехла" end
		if key == "cases_sub"  then return "Силиконовые · iPhone 7 Plus" end
		if key == "case_eq"    then return "ЧЕХОЛ: %s" end
		if key == "case_none"  then return "БЕЗ ЧЕХЛА" end
	end
	if key == "tab_phones" then return "PHONES" end
	if key == "tab_cases"  then return "CASES" end
	if key == "no_case"    then return "No Case" end
	if key == "cases_sub"  then return "Silicone · iPhone 7 Plus" end
	if key == "case_eq"    then return "CASE: %s" end
	if key == "case_none"  then return "NO CASE" end
	return key
end

function FN.apply_preview_target()
	if ST.shop_tab == "cases" then
		-- Always showcase Silver iPhone 7 Plus + selected silicone case in 3D!
		local ip = PhoneCatalog.find_phone("stock")
		local h = ST.model_hashes[ip.id]
		if h == nil then
			h = FN.resolve_model_hash64(ip.model or PhoneCatalog.stock_phone_hash)
			ST.model_hashes[ip.id] = h
		end
		local valid = (ip.model == nil) or (ST.model_valid[ip.id] == true)
		PhonePreview.set_target(ip, h, valid)
		local cc = (PhoneCatalog.ip7p_cases or {})[ST.case_sel]
		local ch, cval = FN.resolve_case_preview(cc)
		PhonePreview.set_case(ch, cval)
		FN.log(string.format("sim case preview -> '%s' (valid=%s)", cc and cc.id or "none", tostring(cval)))
		return
	end
	local p = PhoneCatalog.phones[ST.sel]
	if p == nil then PhonePreview.stop(); return end
	local h = ST.model_hashes[p.id]
	if h == nil then
		h = FN.resolve_model_hash64(p.model or PhoneCatalog.stock_phone_hash)
		ST.model_hashes[p.id] = h
	end
	local valid = (p.model == nil) or (ST.model_valid[p.id] == true)
	PhonePreview.set_target(p, h, valid)
	-- Show equipped silicone case only when previewing iPhone 7 Plus ("stock")!
	if p.id == "stock" and ST.equipped_case_id ~= nil and ST.equipped_case_id ~= "none" then
		local cc = PhoneCatalog.find_case(ST.equipped_case_id)
		local ch, cval = FN.resolve_case_preview(cc)
		PhonePreview.set_case(ch, cval)
	else
		PhonePreview.set_case(nil, false)
	end
	FN.log(string.format("sim target -> '%s' (valid=%s hash=%s)", p.id, tostring(valid), tostring(h)))
end

function FN.set_player_locked(ped, locked)
	if locked then
		if ped ~= nil and vise.native.handle_valid(ped) then
			local ok_p, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
			local ok_h, hdg = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEADING", "h->f32", ped)
			if ok_p and type(px) == "number" then
				ST.saved_ped_pos = { x = px, y = py, z = pz, h = (ok_h and type(hdg) == "number") and hdg or 0.0 }
			end
			pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", ped, false, false, false)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, false)
			if ST.saved_ped_pos ~= nil then
				-- Park ped +4.5m above the counter while camera stays inside the shop:
				-- guarantees ZERO C++ UI_PROMPTs ([F] НАУШНИКИ), zero shadows & zero hair clipping!
				pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->",
					ped, ST.saved_ped_pos.x, ST.saved_ped_pos.y, ST.saved_ped_pos.z + 4.5,
					false, false, false, 0.0)
			end
			ST.locked_ped = ped
		end
		local p_idx = FN.get_player_index()
		ST.locked_pid = p_idx
		local ok_ctl = pcall(vise.native.call, "PLAYER::SET_PLAYER_CONTROL", "i32,b,i32->", p_idx, false, 0)
		ST.player_locked = true
		FN.log(string.format("player isolated for sim: freeze+hide+park(+4.5m) pid=%d set_ctrl=%s", p_idx, tostring(ok_ctl)))
	else
		if not ST.player_locked and ST.locked_ped == nil and ST.saved_ped_pos == nil then return end
		local target_ped = ped or ST.locked_ped
		if target_ped ~= nil and vise.native.handle_valid(target_ped) then
			if ST.saved_ped_pos ~= nil then
				pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->",
					target_ped, ST.saved_ped_pos.x, ST.saved_ped_pos.y, ST.saved_ped_pos.z + 0.05,
					false, false, false, 0.0)
				pcall(vise.native.call, "ENTITY::SET_ENTITY_HEADING", "h,f32->", target_ped, ST.saved_ped_pos.h)
			end
			pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", target_ped, true, true, true)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", target_ped, true)
			pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", target_ped, false)
		end
		ST.saved_ped_pos = nil
		ST.locked_ped = nil
		local p_idx = ST.locked_pid or FN.get_player_index()
		pcall(vise.native.call, "PLAYER::SET_PLAYER_CONTROL", "i32,b,i32->", p_idx, true, 0)
		ST.player_locked = false
		FN.log(string.format("player restored after sim (pid=%d)", p_idx))
	end
end

function FN.enter_simulation(ped)
	ST.mode = "phones"
	ST.sim_grace_t = 0.30
	ST.last_dev = "kb"
	ST.cash = FN.get_cash(ped)
	FN.refresh_model_status()
	FN.settle_native_actions()

	-- Ensure the player's REAL usable phone stays CLOSED (zero stock UI leaks!)
	if FN.is_phone_active(ped) then
		ST.phone_close_pulse = 0.14
	end
	FN.cleanup_custom_phone()

	-- Start highlighting the currently equipped smartphone
	for i, p in ipairs(PhoneCatalog.phones) do
		if p.id == ST.equipped_id then ST.sel = i; break end
	end

	-- Create camera at real player eye level FIRST, then isolate ped from [F] prompts!
	FN.start_sim_camera(ped)
	FN.set_player_locked(ped, true)
	FN.apply_preview_target()
	FN.log(string.format("ENTER simulation at '%s' sel=%d (%s)", ST.near_shop and ST.near_shop.name or "?", ST.sel, PhoneCatalog.phones[ST.sel].id))
end

function FN.exit_simulation()
	if ST.mode == "closed" then return end
	FN.log("EXIT simulation -> purging preview, unlocking player & restoring camera")
	ST.mode = "closed"
	ST.hold_prompt_retry = 0.7
	PhonePreview.force_purge_now()
	FN.stop_sim_camera()
	FN.set_player_locked(nil, false)
	-- Restore app labels to equipped phone
	FN.sync_label_profile(PhoneCatalog.find_phone(ST.equipped_id))
end

function FN.suppress_controls()
	for _, h in ipairs(CFG.BLOCK_HASHES) do
		pcall(vise.native.call, "PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, true)
		pcall(vise.native.call, "PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 2, h, true)
	end
end

-- ---------- Gameplay Hand Swapper (ONLY when ST.mode == "closed") ----------
function FN.restore_stock_visibility()
	if ST.hidden_stock ~= nil and FN.exists(ST.hidden_stock) then
		pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.hidden_stock, true)
	end
	ST.hidden_stock = nil
end

function FN.cleanup_custom_case(keep_model_loaded)
	if ST.case_spawn_req > 0 then
		table.insert(ST.pending_trash_reqs, { req = ST.case_spawn_req, age = 0.0 })
		ST.case_spawn_req = 0; ST.case_spawn_model = nil
	end
	if ST.case_ent ~= nil then
		local old_c = ST.case_ent
		ST.case_ent = nil; ST.case_model = nil; ST.case_stock_ent = nil
		FN.queue_delete_ent(old_c)
	end
	if not keep_model_loaded and ST.case_loaded_hash ~= nil then
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", ST.case_loaded_hash)
		ST.case_loaded_hash = nil
	end
end

function FN.cleanup_custom_phone(keep_model_loaded)
	FN.cleanup_custom_case(keep_model_loaded)
	FN.queue_trash_req()
	if ST.custom_ent ~= nil then
		local old = ST.custom_ent
		ST.custom_ent = nil; ST.custom_phone_id = nil; ST.custom_stock_ent = nil
		FN.queue_delete_ent(old)
	end
	if not keep_model_loaded and ST.loaded_hash ~= nil then
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", ST.loaded_hash)
		ST.loaded_hash = nil
	end
	FN.restore_stock_visibility()
end

function FN.find_hand_phone(ped)
	local okm64, pm64 = pcall(vise.native.call, "MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u64", ped)
	local okm32, pm32 = pcall(vise.native.call, "MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u32", ped)
	local pm64_s = (okm64 and pm64 ~= nil) and string.lower(tostring(pm64)) or ""
	local pm32_n = (okm32 and type(pm32) == "number") and pm32 or nil
	local stock_s = string.lower(PhoneCatalog.stock_phone_hash)
	local scr_s = "0x27ff07a669b198f4" -- prop_am_smartphone_01a -- vise-validate: model-hash
	for _, nat in ipairs({
		"ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND",
		"ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND",
	}) do
		local ok, h = pcall(vise.native.call, nat, "h->h", ped)
		if ok and FN.exists(h) then
			local ok2, em = pcall(vise.native.call, "ENTITY::GET_ENTITY_MODEL", "h->u64", h)
			local em_s = (ok2 and em ~= nil) and string.lower(tostring(em)) or ""
			local ok3, em32 = pcall(vise.native.call, "ENTITY::GET_ENTITY_MODEL", "h->u32", h)
			if em_s == stock_s or em_s == scr_s
				or (pm64_s ~= "" and em_s == pm64_s)
				or (pm32_n ~= nil and ok3 and type(em32) == "number" and em32 == pm32_n) then
				return h, em_s
			end
		end
	end
	return nil, ""
end

-- Syncs the 15 soft-touch silicone cases exclusively on iPhone 7 Plus ("stock" phone slot).
-- Uses the player's selection from the Vice Mobile [R] -> Cases 3D menu (ST.equipped_case_id),
-- completely independent of the phone body entity so switching cases never hides the phone!
-- All cases are disabled for every other phone model (S23 Ultra, Pixel 8 Pro, HTC One M7).
function FN.update_ip7p_case(ped, hand_ent, _hand_model_s, cfg)
	if cfg == nil or cfg.id ~= "stock" or hand_ent == nil then
		if ST.case_ent ~= nil or ST.case_spawn_req > 0 then FN.cleanup_custom_case(cfg ~= nil and cfg.id == "stock") end
		return
	end
	local c_id = ST.equipped_case_id or "none"
	if c_id == "none" then
		if ST.case_ent ~= nil or ST.case_spawn_req > 0 then FN.cleanup_custom_case(false) end
		return
	end
	local c_cfg = PhoneCatalog.find_case(c_id)
	if c_cfg == nil or c_cfg.model == nil then
		if ST.case_ent ~= nil or ST.case_spawn_req > 0 then FN.cleanup_custom_case() end
		return
	end
	local c_name = c_cfg.model
	if ST.last_case_probe ~= c_name then
		ST.last_case_probe = c_name
		FN.log(string.format("ip7p case active -> %s (%s)", c_cfg.name, c_name))
	end

	local h = ST.case_hashes[c_name]
	if h == nil then h = FN.resolve_model_hash64(c_name); ST.case_hashes[c_name] = h end
	if h == nil then return end

	if ST.case_valid[c_name] ~= true then
		local ok_v, v = pcall(vise.native.call, "STREAMING::IS_MODEL_VALID", "u64->b", h)
		ST.case_valid[c_name] = (ok_v and v == true)
		if not ST.case_valid[c_name] then
			if not ST.case_warned[c_name] then
				ST.case_warned[c_name] = true
				FN.log("case model not found: " .. tostring(c_name))
			end
			if ST.case_ent ~= nil or ST.case_spawn_req > 0 then FN.cleanup_custom_case() end
			return
		end
	end

	if ST.case_ent ~= nil then
		if ST.case_model == c_name and ST.case_stock_ent == hand_ent and FN.exists(ST.case_ent) then
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.case_ent, true)
			return
		end
		FN.cleanup_custom_case()
	end

	local ok_ld, loaded = pcall(vise.native.call, "STREAMING::HAS_MODEL_LOADED", "u64->b", h)
	if not (ok_ld and loaded == true) then
		pcall(vise.native.call, "STREAMING::REQUEST_MODEL", "u64->", h)
		return
	end
	ST.case_loaded_hash = h

	if ST.case_spawn_req > 0 then
		if ST.case_spawn_model ~= c_name then
			table.insert(ST.pending_trash_reqs, { req = ST.case_spawn_req, age = 0.0 })
			ST.case_spawn_req = 0; ST.case_spawn_model = nil
			return
		end
		local ok_r, state, obj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", ST.case_spawn_req)
		if not ok_r then
			table.insert(ST.pending_trash_reqs, { req = ST.case_spawn_req, age = 0.0 })
			ST.case_spawn_req = 0; ST.case_spawn_model = nil
			return
		end
		if state == 1 then return
		elseif state == 2 and FN.exists(obj) then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.case_spawn_req)
			ST.case_spawn_req = 0; ST.case_spawn_model = nil
			local off = cfg.offset or { 0.0, 0.0, 0.0 }
			local rot = cfg.rot or { 0.0, 0.0, 180.0 }
			pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", obj, false, false, false)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", obj, ped, true)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", ped, obj, true)
			pcall(vise.native.call, "ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->",
				obj, hand_ent, -1, off[1], off[2], off[3],
				math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]),
				false, false, false, false, 2)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", obj, true)
			ST.case_ent = obj; ST.case_model = c_name; ST.case_stock_ent = hand_ent
		else
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.case_spawn_req)
			ST.case_spawn_req = 0; ST.case_spawn_model = nil
		end
		return
	end

	local ok_c, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
	if not ok_c or type(px) ~= "number" then return end
	local ok_q, req = pcall(vise.native.call, "VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", h, px, py, pz + 0.5, false)
	if ok_q and type(req) == "number" and req > 0 then
		ST.case_spawn_req = req; ST.case_spawn_model = c_name
	end
end

function FN.update_gameplay_hand_phone(ped)
	local cfg = PhoneCatalog.find_phone(ST.equipped_id)
	local hand_ent, hand_model_s = FN.find_hand_phone(ped)
	ST.stock_ent = hand_ent
	FN.update_ip7p_case(ped, hand_ent, hand_model_s, cfg)

	if cfg == nil or cfg.model == nil then
		if ST.custom_ent ~= nil or ST.hidden_stock ~= nil or ST.spawn_req > 0 then
			FN.cleanup_custom_phone()
		end
		return
	end

	local h = ST.model_hashes[cfg.id]
	if h == nil then h = FN.resolve_model_hash64(cfg.model); ST.model_hashes[cfg.id] = h end
	if h == nil then return end

	if ST.model_valid[cfg.id] ~= true then
		local ok, v = pcall(vise.native.call, "STREAMING::IS_MODEL_VALID", "u64->b", h)
		ST.model_valid[cfg.id] = (ok and v == true)
		if not ST.model_valid[cfg.id] then
			if not ST.warned_missing[cfg.id] then
				ST.warned_missing[cfg.id] = true
				FN.log(string.format("model not found for '%s' (%s)", cfg.name, tostring(cfg.model)))
			end
			if ST.custom_ent ~= nil or ST.hidden_stock ~= nil then FN.cleanup_custom_phone() end
			return
		end
	end

	if hand_ent == nil then
		-- Keep the equipped phone model pinned in streaming memory so drawing it is instant (zero bare-screen flash!).
		if ST.custom_ent ~= nil or ST.hidden_stock ~= nil or ST.spawn_req > 0 then FN.cleanup_custom_phone(true) end
		pcall(vise.native.call, "STREAMING::REQUEST_MODEL", "u64->", h)
		return
	end

	local hide_stock = (cfg.keep_stock_screen ~= true)
	if cfg.split_deck == true and S23Deck ~= nil and type(S23Deck.hides_stock_screen) == "function" and S23Deck.hides_stock_screen() then
		hide_stock = true
	end

	if ST.custom_ent ~= nil then
		if ST.custom_phone_id == cfg.id and ST.custom_stock_ent == hand_ent and FN.exists(ST.custom_ent) then
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.custom_ent, true)
			if hide_stock then
				if ST.hidden_stock ~= hand_ent then
					pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", hand_ent, false)
					ST.hidden_stock = hand_ent
				end
			elseif ST.hidden_stock ~= nil then
				FN.restore_stock_visibility()
			end
			return
		end
		FN.cleanup_custom_phone()
	end

	local ok_ld, loaded = pcall(vise.native.call, "STREAMING::HAS_MODEL_LOADED", "u64->b", h)
	if not (ok_ld and loaded == true) then
		pcall(vise.native.call, "STREAMING::REQUEST_MODEL", "u64->", h)
		return
	end
	ST.loaded_hash = h

	if ST.spawn_req > 0 then
		if ST.spawn_phone_id ~= cfg.id then FN.queue_trash_req(); return end
		local ok_r, state, obj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", ST.spawn_req)
		if not ok_r then FN.queue_trash_req(); return end
		if state == 1 then return
		elseif state == 2 and FN.exists(obj) then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.spawn_req)
			ST.spawn_req = 0; ST.spawn_hash = nil; ST.spawn_phone_id = nil
			local off = cfg.offset or { 0.0, 0.0, 0.0 }
			local rot = cfg.rot or { 0.0, 0.0, 180.0 }
			pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", obj, false, false, false)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", obj, ped, true)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", ped, obj, true)
			pcall(vise.native.call, "ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->",
				obj, hand_ent, -1, off[1], off[2], off[3],
				math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]),
				false, false, false, false, 2)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", obj, true)
			if hide_stock then
				pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", hand_ent, false)
				ST.hidden_stock = hand_ent
			else
				pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", hand_ent, true)
				ST.hidden_stock = nil
			end
			ST.custom_ent = obj; ST.custom_phone_id = cfg.id; ST.custom_stock_ent = hand_ent
		else
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.spawn_req)
			ST.spawn_req = 0; ST.spawn_hash = nil; ST.spawn_phone_id = nil
		end
		return
	end

	local ok_c, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
	if not ok_c or type(px) ~= "number" then return end
	local ok_q, req = pcall(vise.native.call, "VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", h, px, py, pz + 0.5, false)
	if ok_q and type(req) == "number" and req > 0 then
		ST.spawn_req = req; ST.spawn_hash = h; ST.spawn_phone_id = cfg.id
	end
end

function FN.handle_confirm(ped)
	local p = PhoneCatalog.phones[ST.sel]
	if p == nil then return end
	if ST.owned[p.id] then
		ST.equipped_id = p.id
		FN.save_storage()
		FN.sync_label_profile(p)
		if p.model ~= nil and ST.model_valid[p.id] == false then
			FN.toast(string.format(FN.tr("toast_slot"), p.name), COL.cyan, 2600)
		else
			FN.toast(string.format(FN.tr("toast_equipped"), string.upper(p.name)), COL.green, 2200)
		end
		return
	end
	local cash = FN.get_cash(ped)
	if cash == nil then FN.toast(FN.tr("toast_nobal"), COL.red, 2600); return end
	if cash < p.price then FN.toast(string.format(FN.tr("toast_nomoney"), p.price), COL.red, 2600); return end
	local ok_spend, new_bal = FN.spend_cash(ped, cash, p.price)
	if not ok_spend then FN.toast(FN.tr("toast_payerr"), COL.red, 2600); return end
	ST.cash = new_bal; ST.owned[p.id] = true; ST.equipped_id = p.id
	FN.save_storage()
	FN.sync_label_profile(p)
	FN.toast(string.format(FN.tr("toast_bought"), string.upper(p.name), p.price), COL.green, 2800)
end

-- ---------- Storefront Drawing Helpers ----------
function FN.rect(x, y, w, h, c, r)
	vise.ui.draw_rect(x, y, w, h, c[1], c[2], c[3], c[4], r or 0)
end

function FN.text(x, y, txt, c, f)
	local s = COL.shadow
	vise.ui.draw_text(x + 1.4, y + 1.8, txt, s[1], s[2], s[3], s[4], f)
	vise.ui.draw_text(x, y, txt, c[1], c[2], c[3], c[4], f)
end

function FN.ctext(cx, cy, txt, c, f)
	local w, h = vise.ui.measure_text(txt, f)
	if w == 0 and f ~= nil then f = nil; w, h = vise.ui.measure_text(txt) end
	FN.text(cx - w * 0.5, cy - h * 0.5, txt, c, f)
end

function FN.draw_prompt_r(rx, cy, label, key_txt)
	local kw, kh = vise.ui.measure_text(key_txt, FONT.small)
	local bw = math.max(26, kw + 14)
	local bh = 24
	local bx = rx - bw
	FN.rect(bx, cy - bh * 0.5, bw, bh, COL.key_bg, 4)
	vise.ui.draw_text(bx + (bw - kw) * 0.5, cy - kh * 0.5, key_txt, COL.key_ink[1], COL.key_ink[2], COL.key_ink[3], COL.key_ink[4], FONT.small)
	local lw, lh = vise.ui.measure_text(label, FONT.small)
	FN.text(bx - lw - 8, cy - lh * 0.5, label, COL.white, FONT.small)
	return bx - lw - 28
end

function FN.draw_check(cx, cy, c)
	FN.rect(cx - 6, cy + 0, 5, 3, c, 1)
	FN.rect(cx - 3, cy + 2, 4, 3, c, 1)
	FN.rect(cx - 1, cy + 0, 4, 3, c, 1)
	FN.rect(cx + 2, cy - 3, 4, 3, c, 1)
	FN.rect(cx + 4, cy - 6, 4, 3, c, 1)
end

function FN.draw_key_cell(x, cy, key_txt, label)
	local kw, kh = vise.ui.measure_text(key_txt, FONT.small)
	local bw = math.max(24, kw + 10)
	local bh = 20
	FN.rect(x, cy - bh * 0.5, bw, bh, COL.key_bg, 4)
	vise.ui.draw_text(x + (bw - kw) * 0.5, cy - kh * 0.5, key_txt, COL.key_ink[1], COL.key_ink[2], COL.key_ink[3], COL.key_ink[4], FONT.small)
	local _lw, lh = vise.ui.measure_text(label, FONT.small)
	FN.text(x + bw + 7, cy - lh * 0.5, label, COL.dim, FONT.small)
end

function FN.trunc(s, max_len)
	if type(s) ~= "string" then return "" end
	if #s <= max_len then return s end
	return string.sub(s, 1, max_len - 1) .. "…"
end

function FN.fmt_price(n)
	local s = tostring(math.floor(math.max(0, n or 0)))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	if out:sub(1, 1) == " " then out = out:sub(2) end
	return out .. " $"
end

FN.load_storage()
FN.rebuild_shops()

vise.on_tick(function(dt)
	local sdt = (type(dt) == "number" and dt > 0.001 and dt < 0.25) and dt or 0.016
	ST.pulse_t = ST.pulse_t + sdt
	if not vise.native.available() then return end

	-- Always drain retiring preview & hand-swap entities every tick (ZERO floating ghosts!)
	FN.drain_trash(sdt)
	PhonePreview.drain_trash(sdt)

	FN.sync_language()
	FN.ensure_blips()
	if ST.tracker ~= nil then pcall(function() ST.tracker:tick() end) end

	local ped = FN.val("PLAYER::PLAYER_PED_ID", "->h")
	if not vise.native.handle_valid(ped) then return end

	if not ST.labels_boot_applied then
		ST.labels_boot_wait = ST.labels_boot_wait - sdt
		if ST.labels_boot_wait <= 0.0 then
			ST.labels_boot_applied = true
			FN.sync_label_profile(PhoneCatalog.find_phone(ST.equipped_id))
		end
	end

	-- One-shot close pulse if the player entered simulation while holding the real phone
	if ST.phone_close_pulse > 0.0 then
		ST.phone_close_pulse = ST.phone_close_pulse - sdt
		pcall(vise.native.call, "PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, CFG.PHONE_CTRL_HASH, 1.0)
	end

	-- Modder hotkeys
	local shift_d = FN.key_down(CFG.VK_SHIFT) or FN.key_down(0xA0) or FN.key_down(0xA1)
	if FN.key_pressed(CFG.VK_I) and shift_d then
		local ok, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
		if ok and type(px) == "number" then
			local idx = #ST.custom_shops + 1
			local s = { name = string.format("Vice Mobile #%d", idx), x = px, y = py, z = pz }
			table.insert(ST.custom_shops, s)
			FN.save_storage(); FN.rebuild_shops()
			FN.toast(string.format(FN.tr("toast_pin"), px, py, pz), COL.green, 3200)
			FN.log(string.format('custom shop added: { name = "%s", x = %.3f, y = %.3f, z = %.3f }', s.name, px, py, pz))
		end
	end
	if FN.key_pressed(CFG.VK_M) and shift_d then
		local h = FN.find_hand_phone(ped)
		local okp, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
		local pstr = okp and string.format("(%.2f, %.2f, %.2f)", px, py, pz) or "(?)"
		local msg = string.format("pos=%s hand=%s eq=%s mode=%s shop=%s(%.1fm)",
			pstr, tostring(h ~= nil), ST.equipped_id, ST.mode,
			ST.near_shop and ST.near_shop.name or "none", ST.near_dist)
		FN.log("PROBE: " .. msg); FN.toast(msg, COL.cyan, 4800)
	end

	-- Proximity, cash & model validity check
	ST.check_t = ST.check_t + sdt
	if ST.check_t >= 0.25 then
		ST.check_t = 0.0
		FN.sync_language()
		ST.cash = FN.get_cash(ped)
		FN.refresh_model_status()
		if ST.mode == "closed" then
			local ok, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
			ST.near_shop = nil; ST.near_dist = 9999.0
			if ok and type(px) == "number" then
				FN.update_blip_ranges(px, py, pz)
				for _, s in ipairs(ST.all_shops) do
					local dx, dy, dz = px - s.x, py - s.y, pz - s.z
					local d = math.sqrt(dx * dx + dy * dy + dz * dz)
					if d < ST.near_dist then
						ST.near_dist = d
						if d <= CFG.interact_radius then ST.near_shop = s end
					end
				end
			end
			local cur_sid = ST.near_shop and ST.near_shop.id or nil
			if cur_sid ~= nil and cur_sid ~= ST.prev_near_shop_id then
				FN.toast(FN.tr("shop_hint"), COL.cyan, 3600)
			end
			ST.prev_near_shop_id = cur_sid
		end
	end

	local ok_gc, gcam_rendering = pcall(vise.native.call, "CAMERA::IS_GAMEPLAY_CAM_RENDERING", "->b")
	local in_native_cam = (ok_gc and gcam_rendering == false)

	if ST.mode == "closed" then
		local duck_on_now = (ViseDuck ~= nil and type(ViseDuck.is_active) == "function" and ViseDuck.is_active() == true)
		-- Pure native [R] circular hold-to-fill prompt (0x0CEBE815) at all shops!
		if ST.near_shop ~= nil and not in_native_cam and not duck_on_now then
			ST.hold_prompt_retry = ST.hold_prompt_retry - sdt
			if ST.hold_prompt_id == 0 and ST.hold_prompt_retry <= 0.0 then
				ST.hold_prompt_retry = 0.5
				FN.ensure_hold_prompt(ST.near_shop)
			elseif ST.hold_prompt_id ~= 0 and (ST.hold_prompt_shop ~= ST.near_shop.id or ST.hold_prompt_lang ~= ST.lang) then
				FN.ensure_hold_prompt(ST.near_shop)
			end
			if FN.poll_hold_prompt() then
				FN.remove_hold_prompt()
				FN.enter_simulation(ped)
			end
		else
			if ST.hold_prompt_id ~= 0 then FN.remove_hold_prompt() end
		end

		local ok_cc, cc_act = pcall(vise.native.call, "MOBILE::_IS_CELL_CAM_ACTIVE_FOR_PED", "h->b", ped)
		local ok_ps, p_st = pcall(vise.native.call, "MOBILE::_GET_MOBILE_PHONE_STATE_FOR_PED", "h->i32", ped)
		-- Only hide the custom phone in TRUE camera mode (state 13 / _IS_CELL_CAM_ACTIVE / scripted cam).
		-- Avoid tearing down the body on transient draw/stow states (5 / -1), which caused floating-screen flashes!
		local raw_cam_active = (ok_cc and cc_act == true)
			or in_native_cam
			or (ok_ps and type(p_st) == "number" and p_st == 13)
		if raw_cam_active then
			ST.cam_hide_t = ST.cam_hide_t + sdt
		else
			ST.cam_hide_t = 0.0
		end
		local in_cell_cam = raw_cam_active and (in_native_cam or (ok_ps and p_st == 13) or ST.cam_hide_t >= 0.12)
		if in_cell_cam then
			-- Hide custom phone body & detach dual-RT companion screens cleanly while phone camera / native cam is active!
			if ST.custom_ent ~= nil or ST.hidden_stock ~= nil or ST.spawn_req > 0 then
				FN.cleanup_custom_phone(true)
			end
			if S23Deck ~= nil then
				pcall(S23Deck.update, ped, nil, false, ST.cash, sdt, nil, nil, "oneui7")
			end
		else
			-- Normal gameplay in-hand smartphone, companion bottom dock & Vise Duck mini-game
			FN.update_gameplay_hand_phone(ped)
			local eq_cfg = PhoneCatalog.find_phone(ST.equipped_id)
			local deck_on = (eq_cfg ~= nil and eq_cfg.split_deck == true)
			local deck_style = (eq_cfg ~= nil and eq_cfg.deck_style) or "oneui7"
			local shared_pics = (S23Deck ~= nil and type(S23Deck.get_shared_pics) == "function") and S23Deck.get_shared_pics() or nil
			if ViseDuck ~= nil then
				local ok_vd, err_vd = pcall(ViseDuck.update, ped, ST.stock_ent, nil, deck_on, ST.lang, sdt, shared_pics)
				if not ok_vd then FN.log("vise_duck error: " .. tostring(err_vd)) end
			end
			local duck_info = (ViseDuck ~= nil and type(ViseDuck.get_deck_info) == "function") and ViseDuck.get_deck_info() or nil
			local duck_cb = (ViseDuck ~= nil and type(ViseDuck.draw_to_current_rt) == "function") and ViseDuck.draw_to_current_rt or nil
			if S23Deck ~= nil then
				local ok_dk, err_dk = pcall(S23Deck.update, ped, ST.stock_ent, deck_on, ST.cash, sdt, FN.read_pathset(BANK_HASH), FN.read_pathset(WALLET_HASH), deck_style, duck_info, duck_cb)
				if not ok_dk then FN.log("s23_deck error: " .. tostring(err_dk)) end
			end
		end

	elseif ST.mode == "phones" then
		-- ISOLATED 3D STOREFRONT SIMULATION (real usable phone & ALL world prompts locked!)
		FN.suppress_controls()
		pcall(vise.native.call, "HUD::_DISABLE_PENDING_ITEMS_THIS_FRAME", "->")
		if ST.sim_grace_t > 0.0 then ST.sim_grace_t = ST.sim_grace_t - sdt end

		-- Pause companion bottom dock cleanly during simulation
		if S23Deck ~= nil then
			pcall(S23Deck.update, ped, nil, false, ST.cash, sdt, nil, nil, "oneui7")
		end

		-- Accurate KB/mouse vs controller detection (IS_USING_KEYBOARD_AND_MOUSE is a stub returning 0 in 1.0.2.1!)
		local nUp     = FN.native_action_pressed("up", sdt, true)
		local nDown   = FN.native_action_pressed("down", sdt, true)
		local nLeft   = FN.native_action_pressed("left", sdt, true)
		local nRight  = FN.native_action_pressed("right", sdt, true)
		local nAccept = FN.native_action_pressed("accept", sdt, false)
		local nBack   = FN.native_action_pressed("back", sdt, false)
		local nAlt    = FN.native_action_pressed("alt", sdt, false)
		local hTabL   = FN.native_action_held("tab_left")
		local hTabR   = FN.native_action_held("tab_right")

		-- W / S (and arrows / D-PAD) select items; Q / E switch PHONES <-> CASES (iPhone 7 Plus)!
		local kQ     = FN.key_pressed(CFG.VK_Q)
		local kE     = FN.key_pressed(CFG.VK_E)
		local kW     = FN.key_pressed(CFG.VK_W)
		local kS     = FN.key_pressed(CFG.VK_S)
		local kUp    = FN.key_pressed(CFG.VK_UP)
		local kDown  = FN.key_pressed(CFG.VK_DOWN)
		local kLeft  = FN.key_pressed(CFG.VK_LEFT)
		local kRight = FN.key_pressed(CFG.VK_RIGHT)
		local kSpin  = FN.key_pressed(CFG.VK_T)
		local kOk    = FN.key_pressed(CFG.VK_ENTER) or FN.key_pressed(CFG.VK_SPACE)
		local kEsc   = FN.key_pressed(CFG.VK_ESC) or FN.key_pressed(CFG.VK_BACK)
		if kQ or kE or kW or kS or kUp or kDown or kLeft or kRight or kSpin or kOk or kEsc then
			ST.last_dev = "kb"
		elseif vise.input ~= nil and type(vise.input.pad_just_pressed) == "function" then
			for _, pb in ipairs({ "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT", "A", "B", "LB", "RB" }) do
				local ok_pb, pdown = pcall(vise.input.pad_just_pressed, pb)
				if ok_pb and pdown == true then ST.last_dev = "pad"; break end
			end
		end

		if (nBack or kEsc) and ST.sim_grace_t <= 0.0 then
			FN.exit_simulation()
			return
		elseif kQ or kE then
			ST.shop_tab = (ST.shop_tab == "phones") and "cases" or "phones"
			if ST.shop_tab == "cases" then
				for i, c in ipairs(PhoneCatalog.ip7p_cases or {}) do
					if c.id == ST.equipped_case_id then ST.case_sel = i; break end
				end
				ST.case_scroll = math.max(1, math.min(ST.case_sel - 2, math.max(1, #(PhoneCatalog.ip7p_cases or {}) - 6)))
			end
			FN.apply_preview_target()
		elseif kW or kUp or kLeft or nUp or nLeft then
			if ST.shop_tab == "cases" then
				local cnt = #(PhoneCatalog.ip7p_cases or {})
				if cnt > 0 then
					ST.case_sel = ST.case_sel - 1
					if ST.case_sel < 1 then ST.case_sel = cnt end
					if ST.case_sel < ST.case_scroll then ST.case_scroll = ST.case_sel end
					if ST.case_sel > ST.case_scroll + 6 then ST.case_scroll = math.max(1, ST.case_sel - 6) end
					FN.apply_preview_target()
				end
			else
				ST.sel = ST.sel - 1
				if ST.sel < 1 then ST.sel = #PhoneCatalog.phones end
				FN.apply_preview_target()
			end
		elseif kS or kDown or kRight or nDown or nRight then
			if ST.shop_tab == "cases" then
				local cnt = #(PhoneCatalog.ip7p_cases or {})
				if cnt > 0 then
					ST.case_sel = ST.case_sel + 1
					if ST.case_sel > cnt then ST.case_sel = 1 end
					if ST.case_sel < ST.case_scroll then ST.case_scroll = ST.case_sel end
					if ST.case_sel > ST.case_scroll + 6 then ST.case_scroll = math.max(1, ST.case_sel - 6) end
					FN.apply_preview_target()
				end
			else
				ST.sel = ST.sel + 1
				if ST.sel > #PhoneCatalog.phones then ST.sel = 1 end
				FN.apply_preview_target()
			end
		elseif kSpin then
			local auto_on = PhonePreview.toggle_auto()
			FN.toast(FN.tr(auto_on and "toast_auto_on" or "toast_auto_off"), COL.cyan, 1400)
		elseif (nAccept or kOk) and ST.sim_grace_t <= 0.0 then
			if ST.shop_tab == "cases" then
				local cc = (PhoneCatalog.ip7p_cases or {})[ST.case_sel]
				if cc ~= nil then
					ST.equipped_case_id = cc.id
					ST.equipped_id = "stock" -- equipping a silicone case activates iPhone 7 Plus!
					FN.save_storage()
					FN.sync_label_profile(PhoneCatalog.find_phone("stock"))
					local c_disp = (cc.id == "none") and FN.case_tr("case_none") or string.format(FN.case_tr("case_eq"), string.upper(cc.name))
					FN.toast(c_disp, COL.green, 2000)
				end
			else
				FN.handle_confirm(ped)
			end
		end

		-- Mouse rotates & tilts the 3D phone directly! (3x smoother sensitivity; A/D & LB/RB remain fallback)
		local mdx, mdy = FN.read_mouse_delta()
		local yaw_delta = mdx * 0.22
		local pitch_delta = -mdy * 0.15

		local rot_dir = 0.0
		if FN.key_down(CFG.VK_D) or hTabR then rot_dir = rot_dir + 1.0 end
		if FN.key_down(CFG.VK_A) or hTabL then rot_dir = rot_dir - 1.0 end

		-- Verify whether our scripted first-person camera actually took over;
		-- if NOT, place the 3D phone directly in front of the live rendering camera so it is ALWAYS visible!
		ST.cam_age_t = ST.cam_age_t + sdt
		local sim_cam_ok = false
		if ST.cam_handle ~= nil and ST.cam_handle ~= 0 then
			local ok_ir, ir = pcall(vise.native.call, "CAMERA::IS_CAM_RENDERING", "i32->b", ST.cam_handle)
			sim_cam_ok = (ok_ir and ir == true)
			if not ST.cam_diag_logged and ST.cam_age_t >= 0.15 then
				ST.cam_diag_logged = true
				local ok_ia, ia = pcall(vise.native.call, "CAMERA::IS_CAM_ACTIVE", "i32->b", ST.cam_handle)
				local ok_gp, gp = pcall(vise.native.call, "CAMERA::IS_GAMEPLAY_CAM_RENDERING", "->b")
				FN.log(string.format("sim cam check: id=%d active=%s(ok=%s) rendering=%s(ok=%s) gameplay=%s(ok=%s)",
					ST.cam_handle, tostring(ia), tostring(ok_ia), tostring(ir), tostring(ok_ir), tostring(gp), tostring(ok_gp)))
			end
		end
		ST.sim_cam_live = sim_cam_ok
		if sim_cam_ok then
			ST.sim_cam_was_live = true
		elseif ST.sim_cam_was_live and ST.sim_grace_t <= 0.0 then
			-- Fail-safe: if a native store/cutscene ever steals the camera, exit cleanly (no double UI!)
			FN.log("sim camera preempted by native view -> auto-closing storefront")
			FN.exit_simulation()
			return
		end

		PhonePreview.update(ped, sdt, {
			yaw_delta = yaw_delta,
			pitch_delta = pitch_delta,
			rot_dir = rot_dir,
			cam_basis = sim_cam_ok and ST.cam_basis or nil,
		})
	end
end)

vise.ui.on_hud(function()
	local vw, vh = vise.ui.viewport_size()
	if not vw or not vh or vw < 640 or vh < 480 then return end
	local now = FN.now_ms()

	if ST.toast ~= "" and now < ST.toast_until then
		local tw = math.min(vw * 0.48, 460)
		local tx, ty = (vw - tw) * 0.5, 38
		FN.rect(tx, ty, tw, 38, COL.pill_bg, 6)
		FN.ctext(vw * 0.5, ty + 19, ST.toast, ST.toast_col, FONT.body)
	end

	if ST.mode ~= "phones" then return end

	local shop_up = string.upper((ST.near_shop and ST.near_shop.name) or "ELECTRONICS STORE")
	local sp = PhoneCatalog.phones[ST.sel]
	if sp == nil then return end
	local owned = (ST.owned[sp.id] == true)
	local equipped = (ST.equipped_id == sp.id)
	local ready = (sp.model == nil) or (ST.model_valid[sp.id] == true)
	local pinfo = PhonePreview.info()
	local accent = sp.accent or COL.border_on
	local pad = (ST.last_dev == "pad")

	-- Subtle left-top angle pill over open showcase area (keeps phone 100% unobstructed!)
	local is_front_view = (pinfo.side == "ЕКРАН" or pinfo.side == "SCREEN")
	local side_lbl = is_front_view and FN.tr("side_screen") or FN.tr("side_back")
	local angle_txt = string.format("%s  ·  %d°%s", side_lbl, pinfo.yaw or 0, pinfo.auto_spin and ("  ·  " .. FN.tr("auto_tag")) or "")
	local aw = vise.ui.measure_text(angle_txt, FONT.small)
	FN.rect(34, 34, aw + 26, 28, COL.pill_bg, 6)
	FN.text(47, 40, angle_txt, COL.white, FONT.small)

	-- ===== SLEEK VERTICAL RIGHT-SIDE STOREFRONT PANEL =====
	local pw = math.min(392, math.max(336, math.floor(vw * 0.215)))
	local px = vw - pw - 28
	local py = 104
	local inner_x = px + 18
	local inner_w = pw - 36

	local row_h = 62
	local row_gap = 7
	local in_cases = (ST.shop_tab == "cases")
	local cases_list = PhoneCatalog.ip7p_cases or {}
	local vis_rows = in_cases and math.min(7, #cases_list) or #PhoneCatalog.phones
	local list_h = vis_rows * (row_h + row_gap) - row_gap
	local tab_h = 34
	local header_h = 64 + tab_h + 8
	local specs_h = in_cases and 34 or 108
	local btn_h = 40
	local foot_h = 74
	local ph = header_h + list_h + 18 + specs_h + 12 + btn_h + 18 + foot_h + 16
	if py + ph > vh - 24 then py = math.max(16, vh - ph - 24) end

	-- Outer glass card + subtle 1px border + accent top strip
	FN.rect(px - 1, py - 1, pw + 2, ph + 2, { 1.0, 1.0, 1.0, 0.16 }, 13)
	FN.rect(px, py, pw, ph, { 0.055, 0.062, 0.082, 0.86 }, 12)
	FN.rect(px + 12, py, pw - 24, 3, { accent[1], accent[2], accent[3], 0.92 }, 2)

	-- Header: Shop name + Localized title
	FN.text(inner_x, py + 15, shop_up, COL.muted, FONT.small)
	local hdr_title = in_cases and FN.case_tr("tab_cases") or FN.tr("title")
	FN.text(inner_x, py + 33, hdr_title, COL.white, FONT.title)

	-- Tab switcher: [Q] PHONES | CASES [E]
	local tab_y = py + 62
	local tab_w = math.floor((inner_w - 8) * 0.5)
	for ti, tb in ipairs({
		{ id = "phones", label = FN.case_tr("tab_phones") },
		{ id = "cases",  label = FN.case_tr("tab_cases") },
	}) do
		local tx = inner_x + (ti - 1) * (tab_w + 8)
		local active_tb = (ST.shop_tab == tb.id)
		FN.rect(tx, tab_y, tab_w, 28, active_tb and { 0.95, 0.96, 0.98, 0.95 } or { 1.0, 1.0, 1.0, 0.07 }, 6)
		local tcol = active_tb and COL.key_ink or COL.muted
		local tlw, tlh = vise.ui.measure_text(tb.label, FONT.small)
		vise.ui.draw_text(tx + (tab_w - tlw) * 0.5, tab_y + (28 - tlh) * 0.5, tb.label, tcol[1], tcol[2], tcol[3], tcol[4], FONT.small)
	end

	-- Thin divider below tabs
	local cur_y = py + header_h - 4
	FN.rect(inner_x, cur_y, inner_w, 1, { 1.0, 1.0, 1.0, 0.12 }, 0)
	cur_y = cur_y + 10

	if in_cases then
		-- Scrollable 16-entry silicone case list (00. No Case + 15 silicone designs!)
		local start_i = math.max(1, math.min(ST.case_scroll or 1, math.max(1, #cases_list - vis_rows + 1)))
		for slot = 1, vis_rows do
			local i = start_i + slot - 1
			local c = cases_list[i]
			if c == nil then break end
			local ry = cur_y + (slot - 1) * (row_h + row_gap)
			local is_sel = (i == ST.case_sel)
			local is_eq  = (ST.equipped_case_id == c.id)
			local swc    = c.swatch or { 0.45, 0.48, 0.54 }
			if is_sel then
				FN.rect(inner_x - 1, ry - 1, inner_w + 2, row_h + 2, { swc[1], swc[2], swc[3], 0.95 }, 9)
				FN.rect(inner_x, ry, inner_w, row_h, { 0.13, 0.15, 0.20, 0.94 }, 8)
			else
				FN.rect(inner_x, ry, inner_w, row_h, { 1.0, 1.0, 1.0, 0.045 }, 8)
			end
			local sw = 44
			local sx, sy = inner_x + 9, ry + (row_h - sw) * 0.5
			FN.rect(sx - 1, sy - 1, sw + 2, sw + 2, is_sel and COL.border_on or COL.border_of, 7)
			FN.rect(sx, sy, sw, sw, { swc[1], swc[2], swc[3], 1.0 }, 6)
			FN.rect(sx, sy, sw, sw * 0.42, { 1.0, 1.0, 1.0, 0.16 }, 4)
			if is_eq then
				FN.rect(sx + sw - 16, sy + sw - 16, 15, 15, { 0.96, 0.97, 0.99, 0.96 }, 3)
				FN.draw_check(sx + sw - 8, sy + sw - 8, COL.key_ink)
			end
			local tx = sx + sw + 11
			local cname = (c.id == "none") and FN.case_tr("no_case") or c.name
			FN.text(tx, ry + 13, FN.trunc(cname, 20), COL.white, FONT.body)
			local csub = (c.id == "none") and "iPhone 7 Plus" or string.format("#%02d · Silicone", i - 1)
			FN.text(tx, ry + 34, csub, COL.muted, FONT.small)
			local tag_txt = is_eq and FN.tr("active_upper") or string.format("%d/%d", i, #cases_list)
			local tag_col = is_eq and COL.green or COL.muted
			local tw = vise.ui.measure_text(tag_txt, FONT.small)
			FN.text(inner_x + inner_w - tw - 11, ry + 23, tag_txt, tag_col, FONT.small)
		end

		cur_y = cur_y + list_h + 12
		FN.rect(inner_x, cur_y, inner_w, 1, { 1.0, 1.0, 1.0, 0.12 }, 0)
		cur_y = cur_y + 10
		FN.text(inner_x, cur_y, FN.case_tr("cases_sub"), COL.muted, FONT.small)
		cur_y = cur_y + 24

		local sel_c = cases_list[ST.case_sel]
		local is_eq_c = (sel_c ~= nil and ST.equipped_case_id == sel_c.id)
		local btn_bg = is_eq_c and { 0.16, 0.42, 0.28, 0.90 } or { 0.14, 0.36, 0.46, 0.92 }
		local btn_ink = is_eq_c and COL.green or COL.cyan
		local btn_txt = is_eq_c and FN.tr("active_upper") or string.format("[%s]  %s", pad and "A" or "ENTER", FN.tr("equip"))
		FN.rect(inner_x, cur_y, inner_w, btn_h, btn_bg, 8)
		local btw, bth = vise.ui.measure_text(btn_txt, FONT.body)
		vise.ui.draw_text(inner_x + (inner_w - btw) * 0.5, cur_y + (btn_h - bth) * 0.5,
			btn_txt, btn_ink[1], btn_ink[2], btn_ink[3], btn_ink[4], FONT.body)

		cur_y = cur_y + btn_h + 14
		FN.rect(inner_x, cur_y, inner_w, 1, { 1.0, 1.0, 1.0, 0.12 }, 0)
		cur_y = cur_y + 18
		local col2_x = inner_x + math.floor(inner_w * 0.52)
		FN.draw_key_cell(inner_x, cur_y,      "Q/E",                      FN.case_tr("tab_phones"))
		FN.draw_key_cell(col2_x,  cur_y,      pad and "LB/RB" or "MOUSE", FN.tr("spin"))
		FN.draw_key_cell(inner_x, cur_y + 28, "T",                        FN.tr("auto_btn"))
		FN.draw_key_cell(col2_x,  cur_y + 28, pad and "B" or "ESC",       FN.tr("exit"))
		return
	end

	-- Vertical phone cards list
	for i, p in ipairs(PhoneCatalog.phones) do
		local ry = cur_y + (i - 1) * (row_h + row_gap)
		local is_sel = (i == ST.sel)
		local is_eq  = (ST.equipped_id == p.id)
		local is_own = (ST.owned[p.id] == true)
		local is_ok  = (p.model == nil) or (ST.model_valid[p.id] == true)
		local swc    = p.swatch or { 0.35, 0.38, 0.44 }
		local pac    = p.accent or COL.border_on

		if is_sel then
			FN.rect(inner_x - 1, ry - 1, inner_w + 2, row_h + 2, { pac[1], pac[2], pac[3], 0.95 }, 9)
			FN.rect(inner_x, ry, inner_w, row_h, { 0.13, 0.15, 0.20, 0.94 }, 8)
		else
			FN.rect(inner_x, ry, inner_w, row_h, { 1.0, 1.0, 1.0, 0.045 }, 8)
		end

		-- Square swatch tile on the left of each row
		local sw = 44
		local sx, sy = inner_x + 9, ry + (row_h - sw) * 0.5
		FN.rect(sx - 1, sy - 1, sw + 2, sw + 2, is_sel and COL.border_on or COL.border_of, 7)
		FN.rect(sx, sy, sw, sw, { swc[1], swc[2], swc[3], is_ok and 1.0 or 0.38 }, 6)
		FN.rect(sx, sy, sw, sw * 0.44, { 1.0, 1.0, 1.0, 0.14 }, 4)
		if is_eq then
			FN.rect(sx + sw - 16, sy + sw - 16, 15, 15, { 0.96, 0.97, 0.99, 0.96 }, 3)
			FN.draw_check(sx + sw - 8, sy + sw - 8, COL.key_ink)
		end

		-- Name & finish/UI
		local tx = sx + sw + 11
		FN.text(tx, ry + 13, FN.trunc(p.name, 20), is_ok and COL.white or COL.muted, FONT.body)
		local sub_txt = PhoneCatalog.profile_display(p.label_profile) .. " · " .. (p.brand or "")
		FN.text(tx, ry + 34, FN.trunc(sub_txt, 22), COL.muted, FONT.small)

		-- Right-aligned status / price pill
		local tag_txt, tag_col
		if is_eq then tag_txt, tag_col = FN.tr("active_upper"), COL.green
		elseif is_own then tag_txt, tag_col = FN.tr("owned_upper"), COL.cyan
		elseif not is_ok then tag_txt, tag_col = FN.tr("no_model_short"), { 0.98, 0.76, 0.42, 0.98 }
		else tag_txt, tag_col = (p.price == 0) and "0 $" or FN.fmt_price(p.price), COL.white end
		local tw = vise.ui.measure_text(tag_txt, FONT.small)
		FN.text(inner_x + inner_w - tw - 11, ry + 23, tag_txt, tag_col, FONT.small)
	end

	-- Selected phone specs block
	cur_y = cur_y + list_h + 12
	FN.rect(inner_x, cur_y, inner_w, 1, { 1.0, 1.0, 1.0, 0.12 }, 0)
	cur_y = cur_y + 10

	local scr_s, body_s, cam_s = PhoneShopI18n.phone_specs(ST.lang, sp)
	local srows = {
		{ FN.tr("spec_screen"), scr_s },
		{ FN.tr("spec_body"),   body_s },
		{ FN.tr("spec_os"),     PhoneCatalog.profile_display(sp.label_profile) },
		{ FN.tr("spec_cam"),    cam_s },
	}
	for ri, sr in ipairs(srows) do
		local sy = cur_y + (ri - 1) * 19
		FN.text(inner_x, sy, sr[1], COL.muted, FONT.small)
		local val_s = FN.trunc(sr[2], 24)
		local vw_s = vise.ui.measure_text(val_s, FONT.small)
		FN.text(inner_x + inner_w - vw_s, sy, val_s, COL.white, FONT.small)
	end

	-- Balance & ownership status line
	cur_y = cur_y + 84
	local own_txt, own_col
	if equipped then own_txt, own_col = FN.tr("active"), COL.green
	elseif owned then own_txt, own_col = FN.tr("owned"), COL.cyan
	elseif not ready then own_txt, own_col = FN.tr("no_model"), { 0.98, 0.76, 0.42, 0.98 }
	else own_txt, own_col = FN.tr("not_owned"), COL.dim end
	FN.text(inner_x, cur_y, own_txt, own_col, FONT.small)
	if ST.cash ~= nil then
		local bal_txt = FN.tr("balance") .. ": " .. FN.fmt_price(ST.cash)
		local bw_s = vise.ui.measure_text(bal_txt, FONT.small)
		FN.text(inner_x + inner_w - bw_s, cur_y, bal_txt, COL.green, FONT.small)
	end

	-- Full-width primary action button
	cur_y = cur_y + 24
	local btn_bg, btn_ink, btn_txt
	if equipped then
		btn_bg = { 0.16, 0.42, 0.28, 0.90 }
		btn_ink = COL.green
		btn_txt = FN.tr("active_upper")
	elseif owned then
		btn_bg = { 0.14, 0.36, 0.46, 0.92 }
		btn_ink = COL.cyan
		btn_txt = string.format("[%s]  %s", pad and "A" or "ENTER", FN.tr("equip"))
	elseif not ready then
		btn_bg = { 0.30, 0.20, 0.14, 0.80 }
		btn_ink = { 0.98, 0.76, 0.42, 0.98 }
		btn_txt = FN.tr("no_model")
	else
		btn_bg = { 0.95, 0.96, 0.98, 0.96 }
		btn_ink = COL.key_ink
		btn_txt = string.format("[%s]  %s  ·  %s", pad and "A" or "ENTER", FN.tr("buy"), FN.fmt_price(sp.price))
	end
	FN.rect(inner_x, cur_y, inner_w, btn_h, btn_bg, 8)
	local btw, bth = vise.ui.measure_text(btn_txt, FONT.body)
	vise.ui.draw_text(inner_x + (inner_w - btw) * 0.5, cur_y + (btn_h - bth) * 0.5,
		btn_txt, btn_ink[1], btn_ink[2], btn_ink[3], btn_ink[4], FONT.body)

	-- Compact 2-column controls footer inside the panel
	cur_y = cur_y + btn_h + 14
	FN.rect(inner_x, cur_y, inner_w, 1, { 1.0, 1.0, 1.0, 0.12 }, 0)
	cur_y = cur_y + 18
	local col2_x = inner_x + math.floor(inner_w * 0.52)
	FN.draw_key_cell(inner_x, cur_y,      "Q/E",                      FN.case_tr("tab_cases"))
	FN.draw_key_cell(col2_x,  cur_y,      pad and "LB/RB" or "MOUSE", FN.tr("spin"))
	FN.draw_key_cell(inner_x, cur_y + 28, "T",                        FN.tr("auto_btn"))
	FN.draw_key_cell(col2_x,  cur_y + 28, pad and "B" or "ESC",       FN.tr("exit"))
end)

vise.on_unload(function(reason)
	if reason ~= "shutdown" then
		FN.remove_hold_prompt()
		FN.clear_map_blips(true)
	else
		ST.map_blip_ids = {}
		ST.map_blip_meta = {}
		ST.map_blips_lang = nil
		ST.map_style = nil
		ST.map_row = nil
		ST.map_sprite = nil
		ST.map_style_tried = false
		ST.blips_ready = false
	end
	FN.set_player_locked(nil, false)
	FN.stop_sim_camera()
	PhonePreview.force_purge_now()
	if ViseDuck ~= nil then pcall(ViseDuck.cleanup) end
	if S23Deck ~= nil then pcall(S23Deck.cleanup) end
	FN.cleanup_custom_phone()
end)

if vise.input ~= nil then
	local keys = {}
	for k, v in pairs(vise.input) do table.insert(keys, tostring(k) .. ":" .. type(v)) end
	table.sort(keys)
	FN.log("vise.input API: " .. table.concat(keys, ", "))
end
FN.log(string.format("Loaded isolated 3D storefront simulation | [R] hold in %d shops | [W/S] select | Mouse spin | font=%s",
	#ST.all_shops, FONT_LOG))
