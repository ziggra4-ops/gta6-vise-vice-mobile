--!nonstrict
-- VICE MOBILE — Modular Multi-Phone Catalog, Store Directory & Live App-Label Profiles
-- Central registry for adding new smartphones in ONE table entry without editing shop/preview logic.
--
-- To add a new phone:
--   1. Put <model>.zdr + <model>.ztyp in mods/stream/addon/
--      and its PBR textures in mods/textures/phone_shop/*.dgtex (unique keys per phone!).
--   2. Add one entry to Catalog.phones below.
--   3. Done — it immediately appears in the "Телефони" tab with live 3D preview & purchase flow!

local Catalog = {}

-- Stock GTA VI 1.0.2.1 smartphone model hashes
Catalog.stock_phone_hash = "0xf16c7bad368c5ade" -- prop_am_smartphone_01a_case_01a -- vise-validate: model-hash
Catalog.stock_bare_phone_hash = "0x27ff07a669b198f4" -- prop_am_smartphone_01a -- vise-validate: model-hash

-- 15 soft-touch silicone cases exclusively for iPhone 7 Plus ("stock" slot).
-- Selectable directly inside the Vice Mobile [R] 3D preview menu (with live 3D spin!).
-- All cases are disabled for every other phone model (S23 Ultra, Pixel 8 Pro, HTC One M7).
Catalog.ip7p_cases = {
	{ id = "none",         name = "No Case",         model = nil,            swatch = { 0.82, 0.84, 0.86 } },
	{ id = "ip7p_case_01", name = "Midnight Black",  model = "ip7p_case_01", swatch = { 0.14, 0.15, 0.18 } },
	{ id = "ip7p_case_02", name = "Chalk White",     model = "ip7p_case_02", swatch = { 0.91, 0.90, 0.88 } },
	{ id = "ip7p_case_03", name = "Product RED",     model = "ip7p_case_03", swatch = { 0.78, 0.16, 0.19 } },
	{ id = "ip7p_case_04", name = "Ocean Blue",      model = "ip7p_case_04", swatch = { 0.13, 0.32, 0.50 } },
	{ id = "ip7p_case_05", name = "Sage Green",      model = "ip7p_case_05", swatch = { 0.42, 0.54, 0.45 } },
	{ id = "ip7p_case_06", name = "Flamingo Pink",   model = "ip7p_case_06", swatch = { 0.89, 0.45, 0.60 } },
	{ id = "ip7p_case_07", name = "Sunshine Yellow", model = "ip7p_case_07", swatch = { 0.93, 0.76, 0.24 } },
	{ id = "ip7p_case_08", name = "Vice Sunset",     model = "ip7p_case_08", swatch = { 0.82, 0.28, 0.52 } },
	{ id = "ip7p_case_09", name = "Cyber Waves",     model = "ip7p_case_09", swatch = { 0.46, 0.28, 0.92 } },
	{ id = "ip7p_case_10", name = "Liquid Marble",   model = "ip7p_case_10", swatch = { 0.82, 0.80, 0.74 } },
	{ id = "ip7p_case_11", name = "Pastel Aurora",   model = "ip7p_case_11", swatch = { 0.68, 0.72, 0.88 } },
	{ id = "ip7p_case_12", name = "Retro Memphis",   model = "ip7p_case_12", swatch = { 0.18, 0.28, 0.46 } },
	{ id = "ip7p_case_13", name = "Electric Acid",   model = "ip7p_case_13", swatch = { 0.64, 0.92, 0.22 } },
	{ id = "ip7p_case_14", name = "Terracotta Boho", model = "ip7p_case_14", swatch = { 0.78, 0.42, 0.30 } },
	{ id = "ip7p_case_15", name = "Ocean Ripples",   model = "ip7p_case_15", swatch = { 0.14, 0.62, 0.68 } },
}

function Catalog.find_case(id)
	for _, c in ipairs(Catalog.ip7p_cases) do
		if c.id == id then return c end
	end
	return Catalog.ip7p_cases[1]
end

-- Shop categories (TAB / [ ] to switch inside any electronics / phone shop)
Catalog.categories = {
	{ id = "phones",     label = "ТЕЛЕФОНИ" },
	{ id = "headphones", label = "НАВУШНИКИ" },
}

-- Verified GTA VI 1.0.2.1 Electronics / Phone / Audio / Pawn shop coordinates
-- Sourced directly from verified in-game clerk locations in plugins/WorldOutfits_places.txt.
-- Any custom shops placed by the player via Shift+I are merged in from vise.storage.
Catalog.shops = {
	{
		id = "cell_phone_zone",
		name = "Cell Phone Zone",
		subtitle = "Електроніка · Телефони та навушники",
		kind = "electronics",
		x = -734.932, y = 893.527, z = 3.569,
	},
	{
		id = "easy_electronics",
		name = "Easy Electronics",
		subtitle = "Електроніка · Преміум смартфони та аудіо",
		kind = "electronics",
		x = 1835.702, y = 1204.904, z = 4.564,
	},
	{
		id = "electric_boulevard",
		name = "Electric Boulevard",
		subtitle = "Електроніка · Флагмани та аксесуари",
		kind = "electronics",
		x = -383.680, y = 1560.870, z = 3.050,
	},
	{
		id = "gadget_jims",
		name = "Gadget Jim's Electronics",
		subtitle = "Гурт електроніки · Телефони та аудіо",
		kind = "electronics",
		x = -2841.561, y = 769.442, z = 3.787,
	},
	{
		id = "vice_city_pawn",
		name = "Vice City Pawn",
		subtitle = "Ломбард · Вживані смартфони та техніка",
		kind = "pawn",
		x = -663.218, y = 1170.384, z = 3.961,
	},
	{
		id = "pawn_stash",
		name = "Pawn Stash",
		subtitle = "Ломбард · Електроніка та аксесуари",
		kind = "pawn",
		x = -621.949, y = 1661.556, z = 3.191,
	},
	{
		id = "bayfront_tech",
		name = "Bayfront Tech",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = -772.952, y = -279.769, z = 3.059,
	},
	{
		id = "downtown_mobile",
		name = "Downtown Mobile",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = -857.589, y = 102.103, z = 2.942,
	},
	{
		id = "metro_wireless",
		name = "Metro Wireless",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = -1244.219, y = 286.250, z = 0.936,
	},
	{
		id = "ocean_drive_tech",
		name = "Ocean Drive Tech",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = 1774.550, y = 905.892, z = 4.155,
	},
	{
		id = "palm_coast_mobile",
		name = "Palm Coast Mobile",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = 1572.726, y = 522.460, z = 3.452,
	},
	{
		id = "northside_electronics",
		name = "Northside Electronics",
		subtitle = "Електроніка · Смартфони та аксесуари",
		kind = "electronics",
		x = -1314.016, y = 2904.194, z = 11.363,
	},
}

-- Smartphone catalog.
-- Fields per entry:
--   id:                unique key stored in vise.storage (owned_phones / equipped_phone)
--   name:              display name in shop
--   brand:             short brand tag shown above name
--   desc:              short description
--   price:             cost in $ (0 = free / default)
--   model:             nil (stock phone) or addon .zdr/.zft name / "0x..." 64-bit hash
--   preview_model:     optional separate model name for 3D shop preview (defaults to model)
--   mode:              "attach" (recommended for custom .zdr/.zft) or "native"
--   keep_stock_screen: true keeps the live interactive GTA VI phone screen visible on top
--   split_deck:        true enables the One UI 7 dual-RT bottom dock (s23_deck.luau)
--   deck_style:        "oneui7" | "none" (future: "ios", "pixel", ...)
--   label_profile:     "oneui" | "stock" | "ios" (live hot-swapped via VISE::_SET_TEXT_LABEL)
--   offset:            { x, y, z } attachment offset in meters
--   rot:               { rx, ry, rz } attachment rotation in degrees
--   accent:            { r, g, b, a } 0..1 highlight color for this phone's card
--   specs:             { screen, body, os, camera, note }
--   preview:           { dist, yaw_deg, pitch_deg, right_off, up_off, back_yaw_deg, front_yaw_deg }
Catalog.phones = {
	{
		id = "stock",
		brand = "APPLE",
		name = "iPhone 7 Plus",
		finish = "SILVER",
		swatch = { 0.82, 0.84, 0.86 },
		desc = "Silver Aluminum + біла рамка + Dual 12MP + Touch ID.",
		price = 0,
		model = "iphone_7_plus",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = false,
		deck_style = "none",
		label_profile = "ios",
		offset = { -0.0004, -0.0035, 0.0085 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.84, 0.86, 0.90, 0.96 },
		specs = {
			screen = "5.5\" Retina HD + біла рамка",
			body = "Silver Aluminum · Touch ID",
			os = "iOS Style (Apple Pay, iMessage)",
			camera = "Dual 12MP Wide + Telephoto",
			note = "Базовий смартфон замість стокового корпусу. Залишає живий стандартний екран.",
		},
		preview = {
			dist = 0.37,
			yaw_deg = 152.0,
			pitch_deg = 4.0,
			right_off = -0.056,
			up_off = 0.002,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
	{
		id = "s23_ultra",
		brand = "SAMSUNG",
		name = "Galaxy S23 Ultra",
		finish = "BURGUNDY TITANIUM",
		swatch = { 0.46, 0.14, 0.22 },
		desc = "Burgundy Titanium 19.0:9 + Infinity-O + One UI 7 док.",
		price = 1199,
		model = "s23_ultra",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = true,
		deck_style = "oneui7",
		label_profile = "oneui",
		offset = { -0.0004, -0.0055, 0.0000 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.78, 0.28, 0.42, 0.96 },
		specs = {
			screen = "6.8\" 19.0:9 Dynamic AMOLED + скло",
			body = "Burgundy Armor Aluminum · S-Pen",
			os = "One UI 7 (погода, банк, пульс, нав-бар)",
			camera = "5 тильних модулів + 3D селфі Infinity-O",
			note = "Alt+W перемикає продовження шпалер нижнього екрана.",
		},
		preview = {
			dist = 0.38,
			yaw_deg = 152.0,   -- start on rear 3/4 view to showcase the 5 cameras & Burgundy body
			pitch_deg = 8.0,
			right_off = 0.15,
			up_off = -0.01,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
	{
		id = "pixel_8_pro",
		brand = "GOOGLE",
		name = "Pixel 8 Pro",
		finish = "OBSIDIAN BLACK",
		swatch = { 0.13, 0.14, 0.17 },
		desc = "Obsidian Black + полірований візор + Material You док.",
		price = 999,
		model = "pixel_8_pro",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = true,
		deck_style = "pixel",
		label_profile = "pixel",
		offset = { -0.0004, -0.0055, 0.0000 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.48, 0.72, 0.98, 0.96 },
		specs = {
			screen = "6.7\" Super Actua OLED + Victus 2",
			body = "Obsidian matte скло + глянцевий візор",
			os = "Pixel UI (Material You · жест-бар)",
			camera = "50MP + 48MP UW + 5x Periscope + ІЧ термометр",
			note = "Alt+W перемикає продовження шпалер нижнього екрана.",
		},
		preview = {
			dist = 0.38,
			yaw_deg = 152.0,   -- start on rear 3/4 view to showcase visor, 3 lenses, flash & temp sensor
			pitch_deg = 8.0,
			right_off = 0.15,
			up_off = -0.01,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
	{
		id = "htc_m7",
		brand = "HTC",
		name = "HTC One M7",
		finish = "SILVER",
		swatch = { 0.78, 0.80, 0.82 },
		desc = "Silver Aluminum + BoomSound + Beats Audio + UltraPixel.",
		price = 599,
		model = "htc_m7",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = false,
		deck_style = "none",
		label_profile = "oneui",
		offset = { -0.0004, -0.0064, 0.0145 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.82, 0.24, 0.24, 0.96 },
		specs = {
			screen = "4.7\" Super LCD3 + BoomSound",
			body = "Silver Aluminum · White Polycarbonate",
			os = "Android Style (HTC Sense)",
			camera = "UltraPixel 4MP + LED Flash",
			note = "Класичний алюмінієвий флагман із прозорим сапфіровим склом камери.",
		},
		preview = {
			dist = 0.37,
			yaw_deg = 152.0,
			pitch_deg = 6.0,
			right_off = -0.04,
			up_off = 0.0,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
	{
		id = "iphone_18_pro",
		brand = "IFRUIT / APPLE",
		name = "iPhone 18 Pro (Slot)",
		finish = "DESERT TITANIUM (SLOT)",
		swatch = { 0.72, 0.56, 0.32 },
		desc = "Готовий слот під 3D-модель (mods/stream/addon/).",
		price = 1499,
		model = "prop_phone_custom_02",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = false,
		deck_style = "none",
		label_profile = "ios",
		offset = { 0.0, 0.0, 0.0 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.92, 0.72, 0.36, 0.96 },
		specs = {
			screen = "6.3\" ProMotion OLED (шаблон)",
			body = "Покладіть .zdr/.ztyp в addon/",
			os = "iOS профіль підписів додатків",
			camera = "Очікує 3D-модель",
			note = "Для активації додайте модель prop_phone_custom_02 або змініть model у phone_catalog.luau.",
		},
		preview = {
			dist = 0.38,
			yaw_deg = 152.0,
			pitch_deg = 8.0,
			right_off = 0.15,
			up_off = -0.01,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
	{
		id = "galaxy_flip",
		brand = "SAMSUNG",
		name = "Galaxy Z Flip (Slot)",
		finish = "LAVENDER (SLOT)",
		swatch = { 0.42, 0.32, 0.72 },
		desc = "Готовий слот під 3D-модель (mods/stream/addon/).",
		price = 999,
		model = "prop_phone_custom_03",
		mode = "attach",
		keep_stock_screen = true,
		split_deck = false,
		deck_style = "none",
		label_profile = "oneui",
		offset = { 0.0, 0.0, 0.0 },
		rot = { 0.0, 0.0, 180.0 },
		accent = { 0.56, 0.44, 0.96, 0.96 },
		specs = {
			screen = "6.7\" Foldable AMOLED (шаблон)",
			body = "Покладіть .zdr/.ztyp в addon/",
			os = "One UI профіль підписів додатків",
			camera = "Очікує 3D-модель",
			note = "Для активації додайте модель prop_phone_custom_03 або змініть model у phone_catalog.luau.",
		},
		preview = {
			dist = 0.38,
			yaw_deg = 152.0,
			pitch_deg = 8.0,
			right_off = 0.15,
			up_off = -0.01,
			front_yaw_deg = 0.0,
			back_yaw_deg = 180.0,
		},
	},
}

-- Verified GTA VI 1.0.2.1 phone app text label hashes (hot-swappable LIVE via VISE::_SET_TEXT_LABEL)
-- Sourced directly from scripts/lib/real_apps_vi_config.luau.
local APP_HASHES = {
	uber = {
		{ h = 0x2AA4BEB8, kind = "name" },
		{ h = 0x603D2DCF, kind = "name" },
		{ h = 0x78BD0218, kind = "name" },
	},
	wallet = {
		{ h = 0x507D7316, kind = "name" },
		{ h = 0x657D1C6D, kind = "name" },
		{ h = 0x7FF52330, kind = "name" },
		{ h = 0xCD5A5627, kind = "name" },
		{ h = 0xE7149948, kind = "name" },
	},
	messages = {
		{ h = 0x0B981EB8, kind = "name" },
		{ h = 0x0BDCC349, kind = "name" },
		{ h = 0x0D291C77, kind = "name" },
		{ h = 0x2017EB6A, kind = "name" },
		{ h = 0x26AEB1E5, kind = "name" },
		{ h = 0x32ED6F78, kind = "name" },
		{ h = 0x34C28D7E, kind = "name" },
		{ h = 0x4F3FF967, kind = "name" },
		{ h = 0x50174756, kind = "name" },
		{ h = 0x85991D64, kind = "name" },
		{ h = 0x9694A80E, kind = "name" },
		{ h = 0xAFB350CD, kind = "name" },
		{ h = 0xB5CAA4DE, kind = "name" },
		{ h = 0xE56D0467, kind = "name" },
	},
	instagram = {
		{ h = 0x05D93905, kind = "name" },
		{ h = 0x34B5A344, kind = "name" },
	},
	ai = {
		{ h = 0x037D2F90, kind = "name" },
		{ h = 0x4B0C05D9, kind = "name" },
		{ h = 0x58AE89A5, kind = "name" },
		{ h = 0xBC92A1E4, kind = "name" },
	},
	news = {
		{ h = 0x50F26D82, kind = "name" },
		{ h = 0x5E481FAC, kind = "name" },
		{ h = 0x40E10ECE, kind = "name" },
	},
	gallery = {
		{ h = 0x68F8F1BC, kind = "name" },
		{ h = 0x82EE0DB3, kind = "name" },
		{ h = 0xF60827C7, kind = "name" },
	},
	utility = {
		{ h = 0x691E6786, kind = "name" },
		{ h = 0x90E1654F, kind = "name" },
	},
	coinbase = {
		{ h = 0xD53BBA1A, kind = "name" },
		{ h = 0x916E99DF, kind = "name" },
	},
	zillow = {
		{ h = 0x03455954, kind = "name" },
		{ h = 0xBDE010D8, kind = "name" },
		{ h = 0xD6A63FC6, kind = "name" },
	},
}

Catalog.label_profiles = {
	oneui = {
		display = "One UI 7",
		uber      = "Uber",
		wallet    = "Samsung Wallet",
		messages  = "Messages",
		instagram = "Instagram",
		ai        = "Galaxy AI",
		news      = "Samsung News",
		gallery   = "Gallery",
		utility   = "SmartThings",
		coinbase  = "Coinbase",
		zillow    = "Zillow",
	},
	pixel = {
		display = "Pixel UI",
		uber      = "Uber",
		wallet    = "Google Wallet",
		messages  = "Messages",
		instagram = "Instagram",
		ai        = "Gemini",
		news      = "Google News",
		gallery   = "Photos",
		utility   = "Find My",
		coinbase  = "Coinbase",
		zillow    = "Zillow",
	},
	ios = {
		display = "iOS Style",
		uber      = "Uber",
		wallet    = "Apple Pay",
		messages  = "iMessage",
		instagram = "Instagram",
		ai        = "ChatGPT",
		news      = "Apple News",
		gallery   = "Photos",
		utility   = "AAA Roadside",
		coinbase  = "Coinbase",
		zillow    = "Zillow",
	},
	stock = {
		display = "ViceOS (Stock)",
		uber      = "RydeMe",
		wallet    = "BuckMe",
		messages  = "WhatUp",
		instagram = "Snapmatic",
		ai        = "WAiNK",
		news      = "Weazel News",
		gallery   = "Gallery",
		utility   = "Scooter Bros",
		coinbase  = "DacityCoin",
		zillow    = "Vice City Real Estate",
	},
}

function Catalog.find_phone(id)
	for _, p in ipairs(Catalog.phones) do
		if p.id == id then return p end
	end
	return Catalog.phones[1]
end

function Catalog.profile_display(profile_id)
	local p = Catalog.label_profiles[profile_id or "stock"]
	return (p and p.display) or "Custom"
end

-- Live-swaps GTA VI phone app text labels via VISE::_SET_TEXT_LABEL.
-- Returns count of successfully updated labels.
function Catalog.apply_label_profile(profile_id)
	if not vise.native or not vise.native.available() then return 0 end
	local prof = Catalog.label_profiles[profile_id or "stock"]
	if prof == nil then return 0 end

	local applied = 0
	for app_key, items in pairs(APP_HASHES) do
		local txt = prof[app_key]
		if type(txt) == "string" and #txt > 0 then
			for _, it in ipairs(items) do
				local ok, res = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", it.h, txt)
				if ok and res == true then
					applied = applied + 1
				end
			end
		end
	end
	return applied
end

return Catalog
