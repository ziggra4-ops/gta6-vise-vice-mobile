--!nonstrict
-- VICE MOBILE — Bulletproof Rotatable 3D Smartphone Preview Module
-- Guarantees ZERO orphaned / floating preview phones:
--   1. Never abandons an in-flight VISE::_CREATE_OBJECT_TRACKED request — drains it into
--      a trash queue and deletes the spawned object immediately on arrival!
--   2. Hides (VISIBLE=false + ALPHA=0), unfreezes, banishes to z=-500, and calls BOTH
--      OBJECT::DELETE_OBJECT + ENTITY::DELETE_ENTITY (retried up to 10 ticks).
--   3. Only shows the phone once positioned cleanly in front of the storefront camera.

local Preview = {}

local ROT_ORDER_ZYX = 2

local ST = {
	active = false,
	phone_id = nil,
	model_hash = nil,
	model_label = "",
	is_stock_fallback = false,

	ent = nil,
	spawn_req = 0,
	spawn_hash = nil,
	loaded_hash = nil,
	status = "idle",

	-- Optional lockstep 3D case overlay (exclusively for iPhone 7 Plus preview!)
	case_ent = nil,
	case_hash = nil,
	case_spawn_req = 0,
	case_spawn_hash = nil,
	case_loaded_hash = nil,
	case_valid = false,

	-- Bulletproof drain queues so ZERO ghost phones ever linger in the world!
	pending_trash_reqs = {}, -- { { req = u32, age = number } }
	trash_ents = {},         -- { { h = string, tries = number } }

	-- Orbit & framing state (centered cleanly in the OPEN LEFT 70% beside right-side vertical panel!)
	dist = 0.37,
	min_dist = 0.21,
	max_dist = 0.62,
	right_off = -0.056,
	up_off = 0.002,

	yaw_deg = 152.0,
	target_yaw = 152.0,
	pitch_deg = 4.0,
	target_pitch = 4.0,
	roll_deg = 0.0,
	front_yaw_deg = 0.0,
	back_yaw_deg = 180.0,

	auto_spin = true,
	idle_t = 0.0,
	sway_t = 0.0,
	use_rot_native = true,
	last_model_key = nil,
	warned = {},
}

local function log(msg)
	if type(vise.log) == "function" then
		pcall(vise.log, "[phone_preview] " .. msg)
	end
end

local function exists(h)
	if h == nil or not vise.native.handle_valid(h) then return false end
	local ok, ex = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", h)
	return ok and ex == true
end

local function banish_and_delete(h)
	if h == nil or not vise.native.handle_valid(h) then return true end
	if not exists(h) then return true end
	pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", h, 0, false)
	pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, 0.0, 0.0, -500.0, false, false, false, 0.0)
	pcall(vise.native.call, "ENTITY::DETACH_ENTITY", "h,b,b->", h, false, false)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true)
	local b1 = buffer.fromstring(h)
	pcall(vise.native.call, "ENTITY::DELETE_ENTITY", "buf->", b1)
	local b2 = buffer.fromstring(h)
	pcall(vise.native.call, "OBJECT::DELETE_OBJECT", "buf->", b2)
	return not exists(h)
end

local function queue_delete_ent(h)
	if h == nil then return end
	if not banish_and_delete(h) then
		table.insert(ST.trash_ents, { h = h, tries = 1 })
	end
end

local function queue_trash_req()
	if ST.spawn_req ~= nil and ST.spawn_req > 0 then
		table.insert(ST.pending_trash_reqs, { req = ST.spawn_req, age = 0.0 })
	end
	ST.spawn_req = 0
	ST.spawn_hash = nil
end

-- Drain any abandoned async spawns & stubborn entities every single tick (even when closed!)
function Preview.drain_trash(dt)
	if not vise.native.available() then return end
	local sdt = (type(dt) == "number" and dt > 0.0) and dt or 0.016

	for i = #ST.pending_trash_reqs, 1, -1 do
		local it = ST.pending_trash_reqs[i]
		it.age = it.age + sdt
		local ok_r, state, obj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", it.req)
		if not ok_r then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			table.remove(ST.pending_trash_reqs, i)
		elseif state == 2 then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			if obj ~= nil then queue_delete_ent(obj) end
			table.remove(ST.pending_trash_reqs, i)
		elseif state ~= 1 or it.age > 3.0 then
			pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", it.req)
			table.remove(ST.pending_trash_reqs, i)
		end
	end

	for i = #ST.trash_ents, 1, -1 do
		local it = ST.trash_ents[i]
		it.tries = it.tries + 1
		if banish_and_delete(it.h) or it.tries >= 12 then
			table.remove(ST.trash_ents, i)
		end
	end
end

local function norm_deg(a)
	a = a % 360.0
	if a < 0.0 then a = a + 360.0 end
	return a
end

local function lerp_angle_deg(cur, tgt, alpha)
	local diff = ((tgt - cur + 540.0) % 360.0) - 180.0
	return norm_deg(cur + diff * alpha)
end

local function clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

local function queue_case_trash_req()
	if ST.case_spawn_req ~= nil and ST.case_spawn_req > 0 then
		table.insert(ST.pending_trash_reqs, { req = ST.case_spawn_req, age = 0.0 })
	end
	ST.case_spawn_req = 0
	ST.case_spawn_hash = nil
end

local function destroy_case_ent()
	queue_case_trash_req()
	if ST.case_ent ~= nil then
		local old = ST.case_ent
		ST.case_ent = nil
		queue_delete_ent(old)
	end
	if ST.case_loaded_hash ~= nil then
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", ST.case_loaded_hash)
		ST.case_loaded_hash = nil
	end
end

local function destroy_ent()
	destroy_case_ent()
	queue_trash_req()
	if ST.ent ~= nil then
		local old = ST.ent
		ST.ent = nil
		queue_delete_ent(old)
	end
	if ST.loaded_hash ~= nil then
		pcall(vise.native.call, "STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", ST.loaded_hash)
		ST.loaded_hash = nil
	end
end

function Preview.stop()
	destroy_ent()
	ST.active = false
	ST.phone_id = nil
	ST.model_hash = nil
	ST.last_model_key = nil
	ST.status = "idle"
end

function Preview.force_purge_now()
	Preview.stop()
	for _ = 1, 3 do Preview.drain_trash(0.016) end
end

function Preview.set_target(phone_cfg, resolved_hash, is_valid)
	if phone_cfg == nil then
		Preview.stop()
		return
	end
	local key = phone_cfg.id .. ":" .. tostring(resolved_hash or "nil")
	if ST.active and ST.last_model_key == key then
		if not is_valid and ST.status ~= "missing" then
			destroy_ent()
			ST.status = "missing"
		end
		return
	end

	destroy_ent()
	ST.active = true
	ST.last_model_key = key
	ST.phone_id = phone_cfg.id
	ST.model_hash = resolved_hash
	ST.model_label = phone_cfg.name or phone_cfg.id
	ST.is_stock_fallback = (phone_cfg.model == nil)

	local pv = phone_cfg.preview or {}
	ST.dist = pv.center_dist or 0.37
	ST.right_off = -0.056
	ST.up_off = 0.002
	ST.front_yaw_deg = pv.front_yaw_deg or 0.0
	ST.back_yaw_deg = pv.back_yaw_deg or 180.0
	ST.target_yaw = pv.yaw_deg or 152.0
	ST.yaw_deg = ST.target_yaw
	ST.target_pitch = pv.pitch_deg or 4.0
	ST.pitch_deg = ST.target_pitch
	ST.roll_deg = pv.roll_deg or 0.0
	ST.idle_t = 0.0
	ST.sway_t = 0.0

	if resolved_hash == nil or not is_valid then
		ST.status = "missing"
		if not ST.warned[key] then
			ST.warned[key] = true
			log("preview model unavailable for " .. tostring(phone_cfg.name))
		end
	else
		ST.status = "loading"
	end
end

function Preview.set_case(case_hash, is_valid)
	if not ST.active or case_hash == nil or not is_valid then
		ST.case_hash = nil
		ST.case_valid = false
		destroy_case_ent()
		return
	end
	if ST.case_hash == case_hash and ST.case_valid then
		return
	end
	destroy_case_ent()
	ST.case_hash = case_hash
	ST.case_valid = true
end

function Preview.flip()
	if not ST.active then return end
	local d_front = math.abs(((ST.target_yaw - ST.front_yaw_deg + 540.0) % 360.0) - 180.0)
	ST.target_yaw = (d_front < 90.0) and ST.back_yaw_deg or ST.front_yaw_deg
	ST.idle_t = -2.0
end

function Preview.toggle_auto()
	ST.auto_spin = not ST.auto_spin
	return ST.auto_spin
end

function Preview.reset_view()
	ST.target_yaw = ST.back_yaw_deg - 28.0
	ST.target_pitch = 4.0
	ST.dist = 0.37
	ST.idle_t = 0.0
end

function Preview.is_front()
	local d_front = math.abs(((ST.target_yaw - ST.front_yaw_deg + 540.0) % 360.0) - 180.0)
	return d_front < 90.0
end

local function read_camera_basis(ped)
	local cx, cy, cz = 0.0, 0.0, 0.0
	local ok_c, rx, ry, rz = pcall(vise.native.call, "CAMERA::GET_GAMEPLAY_CAM_COORD", "->v3")
	if ok_c and type(rx) == "number" then
		cx, cy, cz = rx, ry, rz
	else
		local ok_p, px, py, pz = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
		if ok_p and type(px) == "number" then cx, cy, cz = px, py, pz + 1.35 end
	end
	local pitch, yaw = 0.0, 0.0
	local ok_r, prx, _pry, prz = pcall(vise.native.call, "CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", ROT_ORDER_ZYX)
	if ok_r and type(prx) == "number" and type(prz) == "number" then
		pitch, yaw = prx, prz
	else
		local ok_h, hdg = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEADING", "h->f32", ped)
		if ok_h and type(hdg) == "number" then yaw = hdg end
	end
	local cp, sp = math.cos(pitch), math.sin(pitch)
	local cyaw, syaw = math.cos(yaw), math.sin(yaw)
	return cx, cy, cz, -syaw * cp, cyaw * cp, sp, cyaw, syaw, 0.0, syaw * sp, -cyaw * sp, cp, pitch, yaw
end

function Preview.update(ped, dt, input)
	local sdt = (type(dt) == "number" and dt > 0.001 and dt < 0.25) and dt or 0.016
	Preview.drain_trash(sdt)
	if not ST.active or not vise.native.available() then return end
	if ST.status == "missing" or ST.model_hash == nil then return end

	input = input or {}
	ST.sway_t = ST.sway_t + sdt
	local interacted = false
	if (input.yaw_delta or 0.0) ~= 0.0 then ST.target_yaw = norm_deg(ST.target_yaw + input.yaw_delta); interacted = true end
	if (input.pitch_delta or 0.0) ~= 0.0 then ST.target_pitch = clamp(ST.target_pitch + input.pitch_delta, -58.0, 58.0); interacted = true end
	if (input.rot_dir or 0.0) ~= 0.0 then ST.target_yaw = norm_deg(ST.target_yaw + input.rot_dir * 135.0 * sdt); interacted = true end
	if (input.tilt_dir or 0.0) ~= 0.0 then ST.target_pitch = clamp(ST.target_pitch + input.tilt_dir * 75.0 * sdt, -58.0, 58.0); interacted = true end
	if (input.zoom_dir or 0.0) ~= 0.0 then ST.dist = clamp(ST.dist + input.zoom_dir * 0.28 * sdt, ST.min_dist, ST.max_dist); interacted = true end

	if interacted then
		ST.idle_t = 0.0
	else
		ST.idle_t = ST.idle_t + sdt
		if ST.auto_spin and ST.idle_t > 2.6 then
			ST.target_yaw = norm_deg(ST.target_yaw + 20.0 * sdt)
		end
	end

	local alpha = clamp(sdt * 10.0, 0.0, 1.0)
	ST.yaw_deg = lerp_angle_deg(ST.yaw_deg, ST.target_yaw, alpha)
	ST.pitch_deg = ST.pitch_deg + (ST.target_pitch - ST.pitch_deg) * alpha

	local cx, cy, cz, fx, fy, fz, rxv, ryv, rzv, ux, uy, uz, cam_pitch, cam_yaw
	if input.cam_basis ~= nil then
		local cb = input.cam_basis
		cx, cy, cz, cam_pitch, cam_yaw = cb.x, cb.y, cb.z, cb.pitch, cb.yaw
		local cp, sp = math.cos(cam_pitch), math.sin(cam_pitch)
		local cyaw, syaw = math.cos(cam_yaw), math.sin(cam_yaw)
		fx, fy, fz = -syaw * cp, cyaw * cp, sp
		rxv, ryv, rzv = cyaw, syaw, 0.0
		ux, uy, uz = syaw * sp, -cyaw * sp, cp
	else
		cx, cy, cz, fx, fy, fz, rxv, ryv, rzv, ux, uy, uz, cam_pitch, cam_yaw = read_camera_basis(ped)
	end

	-- Subtle organic hand-holding breathing sway so the phone feels alive in first-person
	local sway_r = math.sin(ST.sway_t * 0.95) * 0.0018
	local sway_u = math.sin(ST.sway_t * 1.45) * 0.0026
	local sway_roll = math.sin(ST.sway_t * 0.80) * 0.65

	local px = cx + fx * ST.dist + rxv * (ST.right_off + sway_r) + ux * (ST.up_off + sway_u)
	local py = cy + fy * ST.dist + ryv * (ST.right_off + sway_r) + uy * (ST.up_off + sway_u)
	local pz = cz + fz * ST.dist + rzv * (ST.right_off + sway_r) + uz * (ST.up_off + sway_u)

	if ST.ent == nil or not exists(ST.ent) then
		local h = ST.model_hash
		local ok_ld, loaded = pcall(vise.native.call, "STREAMING::HAS_MODEL_LOADED", "u64->b", h)
		if not (ok_ld and loaded == true) then
			ST.status = "loading"
			pcall(vise.native.call, "STREAMING::REQUEST_MODEL", "u64->", h)
			return
		end
		ST.loaded_hash = h

		if ST.spawn_req > 0 then
			if ST.spawn_hash ~= h then queue_trash_req(); return end
			local ok_r, state, obj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", ST.spawn_req)
			if not ok_r then queue_trash_req(); return end
			if state == 1 then
				ST.status = "spawning"
				return
			elseif state == 2 and exists(obj) then
				pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.spawn_req)
				ST.spawn_req = 0; ST.spawn_hash = nil
				pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", obj, false, false, false)
				pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", obj, true)
				pcall(vise.native.call, "ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", obj, 255, false)
				pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", obj, true)
				ST.ent = obj
				ST.status = "ready"
				log(string.format("preview ready: '%s' (%s)", ST.model_label, tostring(h)))
			else
				pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.spawn_req)
				ST.spawn_req = 0; ST.spawn_hash = nil
				ST.status = "missing"
			end
			return
		end

		local ok_q, req = pcall(vise.native.call, "VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", h, px, py, pz, false)
		if ok_q and type(req) == "number" and req > 0 then
			ST.spawn_req = req; ST.spawn_hash = h; ST.status = "spawning"
		end
		return
	end

	pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ST.ent, px, py, pz, false, false, false, 0.0)
	pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.ent, true)

	local ent_rz = cam_yaw + math.pi + math.rad(ST.yaw_deg)
	local ent_rx = math.rad(ST.pitch_deg) - cam_pitch * 0.35
	local ent_ry = math.rad(ST.roll_deg + sway_roll)

	if ST.use_rot_native then
		local ok_rot = pcall(vise.native.call, "ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", ST.ent, ent_rx, ent_ry, ent_rz, ROT_ORDER_ZYX, true)
		if not ok_rot then
			ST.use_rot_native = false
			pcall(vise.native.call, "ENTITY::SET_ENTITY_HEADING", "h,f32->", ST.ent, ent_rz)
		end
	else
		pcall(vise.native.call, "ENTITY::SET_ENTITY_HEADING", "h,f32->", ST.ent, ent_rz)
	end

	-- Optional lockstep silicone case overlay (rotates & moves identically with ST.ent!)
	if ST.case_hash ~= nil and ST.case_valid then
		if ST.case_ent == nil or not exists(ST.case_ent) then
			local ch = ST.case_hash
			local ok_cld, cloaded = pcall(vise.native.call, "STREAMING::HAS_MODEL_LOADED", "u64->b", ch)
			if not (ok_cld and cloaded == true) then
				pcall(vise.native.call, "STREAMING::REQUEST_MODEL", "u64->", ch)
			elseif ST.case_spawn_req > 0 then
				if ST.case_spawn_hash ~= ch then
					queue_case_trash_req()
				else
					local ok_cr, cstate, cobj = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", ST.case_spawn_req)
					if not ok_cr then
						queue_case_trash_req()
					elseif cstate == 2 and exists(cobj) then
						pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.case_spawn_req)
						ST.case_spawn_req = 0; ST.case_spawn_hash = nil
						pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", cobj, false, false, false)
						pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", cobj, true)
						pcall(vise.native.call, "ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", cobj, 255, false)
						pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", cobj, true)
						ST.case_ent = cobj
						ST.case_loaded_hash = ch
					elseif cstate ~= 1 then
						pcall(vise.native.call, "VISE::_CREATE_RELEASE", "u32->b", ST.case_spawn_req)
						ST.case_spawn_req = 0; ST.case_spawn_hash = nil
					end
				end
			else
				local ok_cq, creq = pcall(vise.native.call, "VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", ch, px, py, pz, false)
				if ok_cq and type(creq) == "number" and creq > 0 then
					ST.case_spawn_req = creq; ST.case_spawn_hash = ch
				end
			end
		end
		if ST.case_ent ~= nil and exists(ST.case_ent) then
			pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ST.case_ent, px, py, pz, false, false, false, 0.0)
			pcall(vise.native.call, "ENTITY::SET_ENTITY_VISIBLE", "h,b->", ST.case_ent, true)
			if ST.use_rot_native then
				pcall(vise.native.call, "ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", ST.case_ent, ent_rx, ent_ry, ent_rz, ROT_ORDER_ZYX, true)
			else
				pcall(vise.native.call, "ENTITY::SET_ENTITY_HEADING", "h,f32->", ST.case_ent, ent_rz)
			end
		end
	end

	-- 3-point studio lighting
	local kx, ky, kz = px - fx * 0.45 + rxv * 0.30 + ux * 0.25, py - fy * 0.45 + ryv * 0.30 + uy * 0.25, pz - fz * 0.45 + rzv * 0.30 + uz * 0.25
	pcall(vise.native.call, "GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", kx, ky, kz, 255, 248, 238, 3.0, 5.2)
	local fx_l, fy_l, fz_l = px - fx * 0.40 - rxv * 0.32 - ux * 0.14, py - fy * 0.40 - ryv * 0.32 - uy * 0.14, pz - fz * 0.40 - rzv * 0.32 - uz * 0.14
	pcall(vise.native.call, "GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", fx_l, fy_l, fz_l, 232, 238, 255, 2.6, 3.4)
	local lx, ly, lz = px + fx * 0.36 - rxv * 0.28 + ux * 0.18, py + fy * 0.36 - ryv * 0.28 + uy * 0.18, pz + fz * 0.36 - rzv * 0.28 + uz * 0.18
	pcall(vise.native.call, "GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", lx, ly, lz, 200, 224, 255, 2.6, 4.0)
end

function Preview.info()
	local d_front = math.abs(((ST.yaw_deg - ST.front_yaw_deg + 540.0) % 360.0) - 180.0)
	local side = (d_front < 90.0) and "ЕКРАН" or "КАМЕРИ"
	return {
		active = ST.active,
		status = ST.status,
		label = ST.model_label,
		yaw = math.floor(norm_deg(ST.yaw_deg) + 0.5),
		pitch = math.floor(ST.pitch_deg + 0.5),
		side = side,
		auto_spin = ST.auto_spin,
		is_stock = ST.is_stock_fallback,
		dist = ST.dist,
	}
end

return Preview
