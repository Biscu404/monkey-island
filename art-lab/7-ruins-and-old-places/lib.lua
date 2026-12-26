-- Tiny 3D-to-pixel renderer for the old places (camera and light as tools/plane_art.lua).
-- aseprite -b --script-param asset=camp --script lib.lua   (run from this folder)
local pc = app.pixelColor
local CY, CZ = 0.72, 0.69
local LX, LY, LZ = -0.55, 0.12, 0.82
local W, H, OX, OY
local col, dep, flg

local function hex(h) return pc.rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end
local function ramp(s) local r = {} for h in s:gmatch("%x+") do r[#r+1] = hex(h) end return r end
R = {
	cream = ramp"302628 75736f a29c8c c9c0a6 f4eeda",
	canvas= ramp"453120 75736f 9a8d6c c7ae7c d9c48f",
	rust  = ramp"3a2028 5c2f22 803f22 a2592a c45a2a",
	red   = ramp"3a2028 5e2a2a 873a30 a95238 d26f50",
	wood  = ramp"2e1f16 453120 5d3f29 8a623c b48854",
	drift = ramp"302628 5d3f29 75736f a29c8c c9c0a6",
	dwood = ramp"171319 2e1f16 453120 5d3f29 8a623c",
	cut   = ramp"453120 8a623c b48854 e6cc90 e6cc90",
	sand  = ramp"735738 9a8d6c ae9468 c7ae7c d9c48f",
	leaf  = ramp"203426 2a4232 3c5634 526a3e 6c7e4a 8c9a58",
	bleaf = ramp"121f1f 1f4542 2a574e 37685a 487a66 5c8c72",
	plant = ramp"1f4228 2f5f2c 4a7f32 709552 8aab60",
	dry   = ramp"453120 5d3f29 8a623c b48854 cebd92",
	stone = ramp"292824 46453e 68665c 8a8676 a4a090",
	wet   = ramp"171319 292824 343a48 46453e 6a7589",
	coral = ramp"5d3f29 9a8d6c a29c8c c9c0a6 f4eeda",
	steel = ramp"171319 343a48 45697a 6a7589 9ba7b6",
	army  = ramp"203426 2a4232 3c5634 526a3e 6c7e4a",
	glass = ramp"171319 2b4452 45697a 9ba7b6 a8ccc8",
	sea   = ramp"0e3242 224860 3f8088 64a79f 8bc3b0",
	foam  = ramp"64a79f 8bc3b0 dbf0e6 edf7ed edf7ed",
	soot  = ramp"171319 1e181e 302628 46453e 68665c",
	skin  = ramp"3e2c1d 5d3f29 8c664e aa8062 aa8062",
	earth = ramp"453120 5d5232 6f6238 857346 9a8d6c",
	pale  = ramp"46453e 68665c 8a8676 a4a090 c9c0a6",
	fire  = ramp"ac473c e87828 eb9638 ffd56c ffd56c",
}
local INK = hex"1e181e"

local function hash(x, y, z)
	local n = (x * 374761393 + y * 668265263 + z * 1274126177) & 0x7fffffff
	n = ((n ~ (n >> 13)) * 1103515245) & 0x7fffffff
	return (n % 10007) / 10007
end
function noise(x, y, z, s)
	x, y, z = x / s, y / s, z / s
	local ix, iy, iz = math.floor(x), math.floor(y), math.floor(z)
	local fx, fy, fz = x - ix, y - iy, z - iz
	local function l(a, b, t) return a + (b - a) * t end
	local function h(a, b, c) return hash(ix + a, iy + b, iz + c) end
	return l(l(l(h(0,0,0), h(1,0,0), fx), l(h(0,1,0), h(1,1,0), fx), fy),
	         l(l(h(0,0,1), h(1,0,1), fx), l(h(0,1,1), h(1,1,1), fx), fy), fz)
end
local seed = 1
function rnd(a, b) seed = (seed * 1103515245 + 12345) & 0x7fffffff; local v = ((seed >> 7) % 10000) / 10000
	if a then return a + (b - a) * v end return v end
function srnd(s) seed = s * 7919 + 13 end

local function V(x, y, z) return {x=x, y=y, z=z} end
local function add(a, b) return V(a.x+b.x, a.y+b.y, a.z+b.z) end
local function sub(a, b) return V(a.x-b.x, a.y-b.y, a.z-b.z) end
local function mul(a, s) return V(a.x*s, a.y*s, a.z*s) end
local function cross(a, b) return V(a.y*b.z-a.z*b.y, a.z*b.x-a.x*b.z, a.x*b.y-a.y*b.x) end
local function len(a) return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z) end
local function norm(a) local l = len(a); if l == 0 then return V(0,0,1) end return mul(a, 1/l) end
local function mix(a, b, t) return add(a, mul(sub(b, a), t)) end
local function P(t) return V(t[1], t[2], t[3]) end

local function proj(p) return math.floor(OX + p.x + 0.5), math.floor(OY + p.y * CY - p.z * CZ + 0.5), p.y * CZ + p.z * CY end
local function put(ix, iy, d, r, lv, f)
	if ix < 0 or ix >= W or iy < 0 or iy >= H then return end
	local k = iy * W + ix
	if dep[k] and dep[k] >= d then return end
	lv = math.max(1, math.min(#r, lv))
	dep[k], col[k], flg[k] = d, {r, lv}, f or 1
end
local function light(n)
	if n.y * CZ + n.z * CY < -0.05 then n = mul(n, -1) end
	n = norm(n)
	local i = n.x*LX + n.y*LY + n.z*LZ
	return 1 + (i > 0.94 and 4 or i > 0.6 and 3 or i > 0.27 and 2 or i > -0.15 and 1 or 0), n
end
-- a material is fn(p, n, lv, u, v) -> ramp, lv  (nil ramp = hole)
local YA
function yaw(a) if not a or a == 0 then YA = nil else YA = {math.cos(math.rad(a)), math.sin(math.rad(a))} end end
local function turn(p) return V(p.x * YA[1] - p.y * YA[2], p.x * YA[2] + p.y * YA[1], p.z) end
local function surf(p, n, u, v, mat, f, extra)
	if YA then p, n = turn(p), turn(n) end
	if p.z < -0.3 then return end
	local lv, nn = light(n)
	local r, l = mat(p, nn, lv + (extra or 0), u, v)
	if not r then return end
	local ix, iy, d = proj(p)
	put(ix, iy, d, r, l, f)
end

---------------------------------------------------------------- materials
function plain(r, shift) return function(p, n, lv) return R[r], lv + (shift or 0) end end
function wood(r, moss) return function(p, n, lv, u, v)
	local g = noise(u * 0.12, v * 0.9, 3.3, 1)
	if g > 0.68 then lv = lv - 1 elseif g < 0.2 then lv = lv + (lv < 4 and 1 or 0) end
	if moss and n.z > 0.45 and noise(p.x, p.y, p.z, 6) > 1 - moss then
		return R.plant, lv - 1 + (noise(p.x, p.y, p.z, 2) > 0.6 and 1 or 0) end
	return R[r], lv end end
function stone(r, moss) return function(p, n, lv, u, v)
	local m = noise(p.x + 50, p.y, p.z, 7)
	if m > 0.66 then lv = lv - 1 elseif m < 0.28 and lv < 4 then lv = lv + 1 end
	if noise(p.x * 1.7, p.y * 1.7, p.z * 0.5, 3) > 0.78 then lv = lv - 1 end
	if moss and (n.z > 0.35 or p.z < 7) and noise(p.x, p.y, p.z, 9) * 0.7 + noise(p.x, p.y, p.z, 3) * 0.3 > 1 - moss then
		return R.plant, lv - 1 + (noise(p.x, p.y, p.z, 2) > 0.62 and 1 or 0) end
	return R[r or "stone"], lv end end
function cloth(r, torn, seed_) local s = seed_ or 0; return function(p, n, lv, u, v)
	if torn and noise(u + s, v * 0.5, s, 6) * 0.75 + noise(u * 2 + s, v, s, 3) * 0.25 < torn then return nil end
	local f = math.sin(u * 0.33 + noise(u, v, s, 9) * 4)
	if f > 0.75 then lv = lv + 1 elseif f < -0.6 then lv = lv - 1 end
	if lv > 4 then lv = 4 end
	if noise(u + 30, v, s, 8) > 0.72 then lv = lv - 1 end
	return R[r or "canvas"], lv end end
function rusty(r, amount) return function(p, n, lv, u, v)
	local nz = noise(p.x, p.y, p.z, 8) * 0.7 + noise(p.x, p.y, p.z, 3) * 0.3 + math.max(0, 8 - p.z) * 0.02
	if nz > 1 - (amount or 0.4) then return R.rust, lv + (noise(p.x, p.y, p.z, 2) > 0.6 and 1 or 0) end
	return R[r], lv end end

---------------------------------------------------------------- shapes
-- four corners going round: a b (top) then c d; u runs a->b, v runs a->d
function quad(a, b, c, d, mat, o)
	o = o or {}
	a, b, c, d = P(a), P(b), P(c), P(d)
	local lu = math.max(len(sub(b, a)), len(sub(c, d)), 1)
	local lv_ = math.max(len(sub(d, a)), len(sub(c, b)), 1)
	local n = cross(sub(c, a), sub(d, b))
	for i = 0, math.ceil(lu * 2.6) do
		local s = i / math.ceil(lu * 2.6)
		local top, bot = mix(a, b, s), mix(d, c, s)
		for j = 0, math.ceil(lv_ * 2.6) do
			local t = j / math.ceil(lv_ * 2.6)
			local p = mix(top, bot, t)
			if o.sag then p.z = p.z - o.sag * math.sin(math.pi * s) * math.sin(math.pi * t * 0.9 + 0.1) end
			local e = 0
			if o.bevel and t * lv_ < 1.1 then e = 1 end
			surf(p, n, s * lu, t * lv_, mat, o.f, e)
		end
	end
end
function tri(a, b, c, mat, o) quad(a, b, c, c, mat, o) end

-- a block; (x,y) centre of its foot, jit = how broken the corners are
function box(x, y, z, w, d, h, yaw, mat, jit, o)
	o = o or {}
	local a = math.rad(yaw or 0); local ca, sa = math.cos(a), math.sin(a)
	local function C(sx, sy, sz)
		local j = jit or 0
		local px, py = sx * w / 2 + rnd(-j, j), sy * d / 2 + rnd(-j, j)
		local tl = o.tilt or 0
		local pz = z + sz * h + rnd(-j, j)
		return { x + px * ca - py * sa + tl * sz * h, y + px * sa + py * ca, pz }
	end
	local A, B, Cc, D = C(-1,-1,1), C(1,-1,1), C(1,1,1), C(-1,1,1)
	local E, F, G, Hh = C(-1,-1,0), C(1,-1,0), C(1,1,0), C(-1,1,0)
	local top = o.top or mat
	quad(A, B, Cc, D, top, {bevel = false})
	quad(D, Cc, G, Hh, mat, {bevel = true})
	quad(A, D, Hh, E, mat, {bevel = true})
	quad(Cc, B, F, G, mat, {bevel = true})
	quad(B, A, E, F, mat)
end

-- a log or pole from a to b
function cyl(a, b, r1, r2, mat, o)
	o = o or {}
	a, b = P(a), P(b)
	local ax = norm(sub(b, a)); local L = len(sub(b, a))
	local s1 = norm(cross(ax, math.abs(ax.z) > 0.9 and V(1,0,0) or V(0,0,1)))
	local s2 = cross(ax, s1)
	local nt = math.ceil(math.max(r1, r2) * 2 * math.pi * 2.4) + 8
	for i = 0, math.ceil(L * 2.4) do
		local t = i / math.ceil(L * 2.4)
		local c = mix(a, b, t)
		if o.bend then c = add(c, mul(P(o.bend), math.sin(math.pi * t))) end
		local r = r1 + (r2 - r1) * t
		for k = 0, nt - 1 do
			local th = k / nt * 2 * math.pi
			local n = add(mul(s1, math.cos(th)), mul(s2, math.sin(th)))
			local rr = r * (1 + (o.rough or 0.08) * (noise(th * 3, t * L * 0.15, r1, 1) - 0.5) * 2)
			local jag = 0
			if o.broken and t > 0.98 then jag = noise(th * 4, 2, r1, 1) * o.broken end
			local p = add(c, mul(n, rr))
			surf(add(p, mul(ax, jag)), n, t * L, th * r, mat, o.f)
			if o.broken and i == math.ceil(L * 2.4) then
				for q = 0, jag * 2 do surf(add(p, mul(ax, q / 2)), n, t * L, th * r, mat, o.f) end
			end
		end
	end
	local function cap(c, r, n, m)
		for i = 0, math.ceil(r * 3) do
			local q = r * i / math.ceil(r * 3)
			for k = 0, nt - 1 do
				local th = k / nt * 2 * math.pi
				local p = add(c, add(mul(s1, q * math.cos(th)), mul(s2, q * math.sin(th))))
				surf(p, n, q, th, function(pp, nn, lv, u)
					if m then return m(pp, nn, lv, u, th) end
					if u > r - 1 then return R.wood, lv - 1 end
					if math.floor(u) % 3 == 2 then return R.cut, lv - 2 end
					return R.cut, lv - 1 end)
			end
		end
	end
	if not o.open then
		if (ax.y * CZ + ax.z * CY) > 0.05 then cap(b, r2, ax, o.cap) elseif -(ax.y * CZ + ax.z * CY) > 0.05 then cap(a, r1, mul(ax, -1), o.cap) end
	end
end
function plank(a, b, wdt, mat, th)
	a, b = P(a), P(b)
	local d = norm(sub(b, a))
	local s = norm(cross(d, math.abs(d.z) > 0.9 and V(0,1,0) or V(0,0,1)))
	if wdt < 0 then s = V(0, 0, 1); wdt = -wdt end
	local h = mul(s, wdt / 2)
	local function t(p) return {p.x, p.y, p.z} end
	quad(t(add(a, h)), t(add(b, h)), t(sub(b, h)), t(sub(a, h)), mat, {bevel = true})
	local dz = V(0, 0, -(th or 1.6))
	quad(t(sub(a, h)), t(sub(b, h)), t(add(sub(b, h), dz)), t(add(sub(a, h), dz)), mat)
end

-- faceted rock: flat planes cut from a ball
function rock(x, y, z, rx, ry, rz, mat, sd, facets, o)
	o = o or {}
	srnd(sd or 1)
	local pl = { {V(rnd(-.2,.2), rnd(-.2,.2), 1), rnd(.72,.9)} }
	for i = 1, facets or 16 do
		pl[#pl+1] = { V(rnd(-1,1), rnd(-1,1), rnd(-.5,1)), rnd(0.74, 1.0) }
	end
	for _, q in ipairs(pl) do q[1] = norm(q[1]) end
	local steps = math.ceil(math.max(rx, ry, rz) * 3.6)
	for i = 0, steps do
		local ph = -math.pi/2 + math.pi * i / steps
		local ring = math.ceil(steps * 2 * math.max(0.15, math.cos(ph)))
		for k = 0, ring - 1 do
			local th = 2 * math.pi * k / ring
			local d = V(math.cos(ph) * math.cos(th), math.cos(ph) * math.sin(th), math.sin(ph))
			local best, bn = 1.15, d
			for _, q in ipairs(pl) do
				local dt = d.x*q[1].x + d.y*q[1].y + d.z*q[1].z
				if dt > 0.05 and q[2] / dt < best then best, bn = q[2] / dt, q[1] end
			end
			local p = V(x + d.x * best * rx, y + d.y * best * ry, z + d.z * best * rz)
			surf(p, V(bn.x / rx, bn.y / ry, bn.z / rz), p.x, p.z, mat, o.f)
		end
	end
end

-- leaf clumps over an ellipsoid (no ink around them)
function leaves(x, y, z, rx, ry, rz, count, r, size)
	size = size or 4
	local rp = R[r or "plant"]
	local puffs = math.max(6, math.floor((rx * rz + rx * ry) / (size * size) * 2.2))
	for i = 1, puffs do
		local u, th = rnd(-0.55, 1), rnd(0, 2 * math.pi)
		local s = math.sqrt(math.max(0, 1 - u * u))
		local d = V(s * math.cos(th), math.abs(s * math.sin(th)) * (rnd() < 0.8 and 1 or -1), u)
		local q = rnd(0.62, 0.95)
		local p = V(x + d.x * rx * q, y + d.y * ry * q, z + d.z * rz * q)
		if p.z >= 0 then
			local i0 = d.x * LX + d.z * LZ
			local base = (i0 > 0.55 and 4 or i0 > 0.1 and 3 or i0 > -0.35 and 2 or 1) + (#rp > 5 and 1 or 0)
			local ix, iy, dp = proj(p)
			local pr = size * rnd(0.8, 1.35)
			for dy = -math.ceil(pr), math.ceil(pr) do
				for dx = -math.ceil(pr * 1.3), math.ceil(pr * 1.3) do
					local e = (dx / (pr * 1.3))^2 + (dy / pr)^2 + (noise(ix + dx, iy + dy, i, 2) - 0.5) * 1.1
					if e < 1 then
						local t = dx * 0.5 + dy
						local lv = base + (t < -pr * 0.45 and 1 or t > pr * 0.4 and -1 or 0)
						if noise(ix + dx, iy + dy, i + 9, 1) > 0.82 then lv = lv + 1 end
						put(ix + dx, iy + dy, dp + (1 - e) * 1.5, rp, lv, 2)
					end
				end
			end
		end
	end
end
-- one arching fern / palm frond
function frond(base, ang, length, rise, r, wide)
	local b = P(base); local a = math.rad(ang); local rp = R[r or "plant"]
	local n = math.ceil(length * 2)
	for i = 0, n do
		local t = i / n
		local p = V(b.x + math.cos(a) * length * t, b.y + math.sin(a) * length * t, b.z + rise * 4 * t * (1 - t * 0.8))
		local ix, iy, d = proj(p)
		put(ix, iy, d + 0.3, rp, 3, 2)
		if i % 3 == 0 then
			local w = (wide or 4) * math.sin(math.pi * math.min(1, t * 0.85 + 0.12))
			for _, side in ipairs{-1, 1} do
				local lv = (math.sin(a) * side > 0 or math.cos(a) * side > 0.3) and 2 or 4
				for k = 1, w do
					local q = V(p.x - math.sin(a) * side * k + math.cos(a) * k * 0.6, p.y + math.cos(a) * side * k + math.sin(a) * k * 0.6, p.z - k * 0.35)
					local jx, jy, jd = proj(q)
					put(jx, jy, jd, rp, lv, 2); put(jx + 1, jy, jd, rp, lv - (k > 1 and 1 or 0), 2)
				end
			end
		end
	end
end
function fern(x, y, z, size, r, count)
	for i = 1, count or 7 do
		frond({x, y, z}, i * 360 / (count or 7) + rnd(-25, 25), size * rnd(0.7, 1.15), size * rnd(0.3, 0.65), r, math.max(2, size * 0.22))
	end
end
-- grass tuft: the overgrowth at the foot of things
function tuft(x, y, h, r, z)
	local rp = R[r or "plant"]
	local ix, iy, d = proj(V(x, y, z or 0))
	for b = -3, 3 do
		if rnd() < 0.8 then
			local hh = math.max(2, math.floor(h * rnd(0.5, 1.1)))
			local lean = rnd(-0.5, 0.5) + b * 0.12
			for k = 0, hh do
				put(ix + b + math.floor(lean * k + 0.5), iy - k, d + 0.5, rp, k < hh * 0.35 and 2 or k < hh * 0.75 and 3 or 4, 2)
			end
		end
	end
end
function tufts(list, h, r) for _, t in ipairs(list) do tuft(t[1], t[2], h or 6, r) end end
-- hanging or climbing vine along points
function vine(pts, r, density)
	for i = 1, #pts - 1 do
		local a, b = P(pts[i]), P(pts[i+1])
		local n = math.ceil(len(sub(b, a)) * 1.5)
		for k = 0, n do
			local p = mix(a, b, k / n)
			local ix, iy, d = proj(p)
			put(ix, iy, d + 2, R[r or "plant"], 2, 2)
			if rnd() < (density or 0.4) then
				local s = rnd() < 0.5 and -1 or 1
				local lv = rnd() < 0.5 and 3 or 4
				put(ix + s, iy, d + 2.5, R[r or "plant"], lv, 2); put(ix + 2 * s, iy, d + 2.5, R[r or "plant"], lv, 2)
				put(ix + s, iy + 1, d + 2.4, R[r or "plant"], lv - 1, 2); put(ix + s, iy - 1, d + 2.6, R[r or "plant"], lv + 1, 2)
			end
		end
	end
end
-- rope, stick, wire
function line(a, b, r, lv, sag, wdt, bias)
	a, b = P(a), P(b)
	local n = math.ceil(len(sub(b, a)) * 2) + 1
	for k = 0, n do
		local t = k / n
		local p = mix(a, b, t)
		p.z = p.z - (sag or 0) * math.sin(math.pi * t)
		local ix, iy, d = proj(p)
		put(ix, iy, d + (bias or 0), R[r], lv, 1)
		if (wdt or 1) > 1 then put(ix + 1, iy, d + (bias or 0), R[r], lv - 1, 1) end
	end
end
-- flat patch on the ground (ash, water, worn earth, sand drift)
function flat(x, y, rx, ry, r, lv, o)
	o = o or {}
	for i = -rx * 1.3, rx * 1.3, 0.6 do
		for j = -ry * 1.3, ry * 1.3, 0.6 do
			local q = (i / rx)^2 + (j / ry)^2 + (noise(x + i, y + j, 0, 5) - 0.5) * (o.rough or 0.8)
			if q < 1 then
				local l = lv
				if o.rim and q > 0.72 then l = lv + (j < 0 and -1 or 1) end
				if noise(x + i * 2, y + j * 3, 1, 2.5) > (o.speck or 0.75) then l = l + 1 end
				if o.thin and q > 0.55 and (math.floor(i) + math.floor(j)) % 2 == 0 then goto skip end
				local ix, iy, d = proj(V(x + i, y + j, o.z or 0))
				put(ix, iy, d, R[r], l, 3)
				::skip::
			end
		end
	end
end
-- stamp single pixels on a surface: list of {dx,dy} at a 3D point
function stamp(at, pix, r, lv)
	local ix, iy, d = proj(P(at))
	for _, q in ipairs(pix) do put(ix + q[1], iy + q[2], d + 3, R[r], lv, 1) end
end
function tally(at, rows, per, r)
	for j = 0, rows - 1 do
		for i = 0, per - 1 do
			local x, y = i * 2 + i // 4, j * 5 + (i % 3 == 0 and 1 or 0)
			stamp(at, {{x, y}, {x, y + 1}, {x, y + 2}}, r or "cut", 3)
			if i % 4 == 3 then stamp(at, {{x-5, y+2}, {x-4, y+1}, {x-3, y+1}, {x-2, y+1}, {x-1, y}}, r or "cut", 3) end
		end
	end
end

---------------------------------------------------------------- small props
function crate(x, y, s, yaw, broken)
	box(x, y, 0, s, s * 0.8, s * 0.7, yaw, wood("wood"), 0.6)
	line({x - s/2, y + s*0.4 + 0.5, s*0.6}, {x + s/2, y + s*0.4 + 0.5, 1}, "dwood", 3, 0, 1, 2)
	if broken then tuft(x + s/2, y + s/2, 5) end
end
function barrel(x, y, z, r, h, lying)
	local a, b = {x, y, z}, {x, y, z + h}
	if lying then a, b = {x - h/2, y, z + r}, {x + h/2, y + lying, z + r} end
	cyl(a, b, r * 0.88, r * 0.88, function(p, n, lv, u, v)
		if math.abs(u - h * 0.22) < 1 or math.abs(u - h * 0.8) < 1 then return R.rust, lv - 1 end
		if math.floor(v) % 4 == 0 then lv = lv - 1 end
		return R.wood, lv end, {bend = {0, 0, 0}, rough = 0.03})
end
function firering(x, y, r, green)
	flat(x, y, r, r * 0.8, "soot", 3, {speck = 0.7})
	for i = 0, 8 do
		local a = i / 9 * 6.283
		rock(x + math.cos(a) * r, y + math.sin(a) * r * 0.8, 1, rnd(2.2, 3.2), rnd(2.2, 3), rnd(2, 3), stone("stone"), 40 + i, 8)
	end
	line({x - 4, y - 1, 1}, {x + 5, y + 2, 2}, "soot", 4, 0, 2, 1)
	line({x + 3, y - 3, 1}, {x - 2, y + 3, 2}, "soot", 3, 0, 2, 1)
	if green then fern(x, y, 0, r * 1.3, "plant", 6) end
end

---------------------------------------------------------------- finish
local function finish(path)
	-- darken what sits behind something much nearer
	local dark = {}
	for k, c in pairs(col) do
		if flg[k] == 1 then
			local x = k % W
			for _, o in ipairs{-1, 1, -W, W} do
				local q = k + o
				if dep[q] and flg[q] ~= 3 and dep[q] > dep[k] + 5 then dark[k] = true break end
			end
		end
	end
	for k in pairs(dark) do col[k] = {col[k][1], math.max(1, col[k][2] - 2)} end
	local img = Image(W, H, ColorMode.RGB)
	for k, c in pairs(col) do img:drawPixel(k % W, k // W, c[1][c[2]]) end
	for y = 1, H - 2 do
		for x = 1, W - 2 do
			local k = y * W + x
			if not col[k] then
				local ink = false
				for _, o in ipairs{-1, 1, -W, W} do
					local q = k + o
					if col[q] and flg[q] == 1 and not (o == W and col[q][2] >= 4) then ink = true end
				end
				if ink then img:drawPixel(x, y, INK) end
			end
		end
	end
	local x0, x1, y0, y1 = W, 0, H, 0
	for y = 0, H - 1 do for x = 0, W - 1 do
		if pc.rgbaA(img:getPixel(x, y)) > 0 then x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y) end
	end end
	local half = math.max(OX - x0, x1 - OX) + 1
	local out = Image(half * 2, y1 - y0 + 3, ColorMode.RGB)
	out:drawImage(img, Point(half - OX, 1 - y0))
	local s = Sprite(out.width, out.height, ColorMode.RGB)
	s.cels[1].image = out
	s:saveAs(path .. ".aseprite")
	s:saveCopyAs(path .. ".png")
	s:close()
end

local asset = app.params.asset
local S = dofile(asset .. ".lua")
local only = app.params.only
for i, f in ipairs(S.d) do
	if not only or only:find(tostring(i)) then
		W, H = S.w or 320, S.h or 300
		OX, OY = W // 2, H - (S.foot or 70)
		col, dep, flg = {}, {}, {}
		yaw(0)
		srnd(i * 31 + 7)
		f()
		finish(asset .. "_" .. i)
	end
end
